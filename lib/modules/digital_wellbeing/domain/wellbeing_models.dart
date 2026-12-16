import '../../../core/database/app_database.dart';
import '../platform/digital_wellbeing_platform.dart';

/// Origem de um registro de pausa consciente.
enum PauseTriggerKind {
  scheduled('scheduled', 'Lembrete'),
  manual('manual', 'Manual'),
  appOverlay('app_overlay', 'Monitoramento de app');

  final String dbValue;
  final String label;

  const PauseTriggerKind(this.dbValue, this.label);

  static PauseTriggerKind fromDb(String raw) {
    return values.firstWhere(
      (e) => e.dbValue == raw,
      orElse: () => PauseTriggerKind.manual,
    );
  }
}

/// Desfecho de uma pausa consciente (sem julgamento ou punição).
enum PauseOutcome {
  completed('completed', 'Concluída'),
  extended('extended', 'Estendida +10 min'),
  skipped('skipped', 'Pulada');

  final String dbValue;
  final String label;

  const PauseOutcome(this.dbValue, this.label);

  static PauseOutcome fromDb(String raw) {
    return values.firstWhere(
      (e) => e.dbValue == raw,
      orElse: () => PauseOutcome.completed,
    );
  }
}

/// Presets rápidos do Nível 1 (Pausas Conscientes).
class WellbeingPreset {
  final String id;
  final String label;
  final String description;
  final int pauseIntervalMin;
  final int pauseDurationSec;

  const WellbeingPreset({
    required this.id,
    required this.label,
    required this.description,
    required this.pauseIntervalMin,
    required this.pauseDurationSec,
  });

  static const List<WellbeingPreset> all = [
    WellbeingPreset(
      id: 'focus_50',
      label: '50 / 5 min',
      description: 'Pausa de 5 min a cada 50 min de tela',
      pauseIntervalMin: 50,
      pauseDurationSec: 300,
    ),
    WellbeingPreset(
      id: 'rule_20_20_20',
      label: 'Regra 20-20-20',
      description: 'Olhe para longe por 20 s a cada 20 min',
      pauseIntervalMin: 20,
      pauseDurationSec: 20,
    ),
    WellbeingPreset(
      id: 'gentle_90',
      label: '90 / 5 min',
      description: 'Ritmo leve: pausa de 5 min a cada 90 min',
      pauseIntervalMin: 90,
      pauseDurationSec: 300,
    ),
  ];
}

/// Snapshot consolidado do dia para a tela Hoje e tela principal do módulo.
class WellbeingDaySnapshot {
  final WellbeingSetting settings;
  final List<WellbeingMonitoredApp> monitoredApps;
  final List<WellbeingPauseLog> dayLogs;

  const WellbeingDaySnapshot({
    required this.settings,
    required this.monitoredApps,
    required this.dayLogs,
  });

  int get completedCount =>
      dayLogs.where((l) => l.outcome == PauseOutcome.completed.dbValue).length;

  int get extendedCount =>
      dayLogs.where((l) => l.outcome == PauseOutcome.extended.dbValue).length;

  int get totalCompletedPauseSec => dayLogs
      .where((l) => l.outcome == PauseOutcome.completed.dbValue)
      .fold(0, (acc, l) => acc + l.durationSec);

  List<WellbeingMonitoredApp> get activeMonitoredApps =>
      monitoredApps.where((a) => a.active).toList(growable: false);
}

/// Slot calculado para notificação contextual de pausa ou modo noite.
class WellbeingNotificationSlot {
  final String occurrenceKey;
  final DateTime scheduledAt;
  final String title;
  final String body;
  final bool isNightMode;

  const WellbeingNotificationSlot({
    required this.occurrenceKey,
    required this.scheduledAt,
    required this.title,
    required this.body,
    this.isNightMode = false,
  });
}

/// Motor puro de cálculo de pausas conscientes e política do escudo Android.
abstract final class WellbeingReminderCalculator {
  static const int _dayStartMin = 8 * 60; // 08:00
  static const int _defaultDayEndMin = 22 * 60; // 22:00
  static const int _maxSlotsPerWindow = 24;

  /// Gera slots contextuais de pausa consciente e Modo Noite em `[from, to]`.
  static List<WellbeingNotificationSlot> generateUpcomingSlots({
    required WellbeingSetting settings,
    required DateTime from,
    required DateTime to,
  }) {
    if (!settings.remindersEnabled || !to.isAfter(from)) {
      return const [];
    }

    final intervalMin = settings.pauseIntervalMin.clamp(15, 240);
    final nightStart = settings.nightModeStartMin.clamp(0, 23 * 60 + 59);
    final dayEndMin = settings.nightModeEnabled
        ? nightStart
        : _defaultDayEndMin;

    final slots = <WellbeingNotificationSlot>[];
    final startDay = DateTime(from.year, from.month, from.day);
    final endDay = DateTime(to.year, to.month, to.day);
    final durationLabel = formatDuration(settings.pauseDurationSec);

    for (
      var cursor = startDay;
      !cursor.isAfter(endDay) && slots.length < _maxSlotsPerWindow;
      cursor = cursor.add(const Duration(days: 1))
    ) {
      // 1) Lembrete gentil do Modo Noite (ex.: 22:00) garantido antes da cota
      if (settings.nightModeEnabled && slots.length < _maxSlotsPerWindow) {
        final nightDt = DateTime(
          cursor.year,
          cursor.month,
          cursor.day,
          nightStart ~/ 60,
          nightStart % 60,
        );
        if (nightDt.isAfter(from) && !nightDt.isAfter(to)) {
          slots.add(
            WellbeingNotificationSlot(
              occurrenceKey:
                  'wellbeing:night:${_dateStamp(cursor)}T${_hhmm(nightStart)}',
              scheduledAt: nightDt,
              title: 'Modo Noite · hora de desacelerar',
              body:
                  'Se puder, afaste um pouco as telas para preparar um descanso mais tranquilo.',
              isNightMode: true,
            ),
          );
        }
      }

      // 2) Blocos periódicos de pausa consciente na janela diurna
      if (dayEndMin > _dayStartMin) {
        for (
          var min = _dayStartMin + intervalMin;
          min < dayEndMin && slots.length < _maxSlotsPerWindow;
          min += intervalMin
        ) {
          final dt = DateTime(
            cursor.year,
            cursor.month,
            cursor.day,
            min ~/ 60,
            min % 60,
          );
          if (!dt.isAfter(from) || dt.isAfter(to)) continue;
          slots.add(
            WellbeingNotificationSlot(
              occurrenceKey:
                  'wellbeing:pause:${_dateStamp(cursor)}T${_hhmm(min)}',
              scheduledAt: dt,
              title: 'Pausa consciente ($durationLabel)',
              body:
                  'Que tal descansar os olhos, respirar fundo ou beber um gole de água?',
            ),
          );
        }
      }
    }

    slots.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return slots;
  }

  /// Monta a política enviada ao `PauseShieldService` nativo no Android.
  static PauseShieldPolicy buildShieldPolicy({
    required WellbeingSetting settings,
    required List<WellbeingMonitoredApp> apps,
    required bool moduleEnabled,
  }) {
    final activeRules = [
      for (final app in apps)
        if (app.active)
          MonitoredAppRule(
            packageName: app.packageName,
            appLabel: app.appLabel,
            dailyLimitMin: app.dailyLimitMin,
            sessionLimitMin: app.sessionLimitMin,
          ),
    ];
    return PauseShieldPolicy(
      enabled:
          moduleEnabled &&
          settings.androidMonitorEnabled &&
          activeRules.isNotEmpty,
      pauseDurationSec: settings.pauseDurationSec,
      rules: activeRules,
    );
  }

  static String formatDuration(int totalSeconds) {
    if (totalSeconds < 60) {
      return '$totalSeconds s';
    }
    final min = totalSeconds ~/ 60;
    final sec = totalSeconds % 60;
    if (sec == 0) {
      return '$min min';
    }
    return '$min min $sec s';
  }

  static String formatMinutesOfDay(int minutes) {
    final normalized = ((minutes % 1440) + 1440) % 1440;
    final h = (normalized ~/ 60).toString().padLeft(2, '0');
    final m = (normalized % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _dateStamp(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String _hhmm(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
