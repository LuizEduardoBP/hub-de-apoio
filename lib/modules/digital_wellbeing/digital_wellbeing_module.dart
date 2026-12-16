import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/modules/app_module.dart';
import '../../core/notifications/notification_channels.dart';
import '../../core/providers/core_providers.dart';
import 'data/wellbeing_dao.dart';
import 'domain/wellbeing_models.dart';
import 'platform/digital_wellbeing_platform.dart';
import 'presentation/wellbeing_home_screen.dart';
import 'presentation/wellbeing_pause_screen.dart';
import 'presentation/wellbeing_today_card.dart';
import 'digital_wellbeing_providers.dart';

/// Implementação plugável do Módulo **Saúde Digital / Pausa de Tela** (Fase 3).
class DigitalWellbeingModule implements AppModule {
  final DigitalWellbeingPlatform? platform;

  const DigitalWellbeingModule({this.platform});

  static const String moduleId = 'digital_wellbeing';

  @override
  String get id => moduleId;

  @override
  String get name => 'Saúde Digital';

  @override
  String get shortDescription =>
      'Pausas conscientes de tela, modo noite e monitoramento gentil de apps no seu ritmo.';

  @override
  IconData get icon => Icons.self_improvement_rounded;

  @override
  Color get accentColor => const Color(0xFF7B6EA6);

  @override
  ModuleCategory get category => ModuleCategory.wellbeing;

  @override
  bool get defaultEnabled => false;

  @override
  int get defaultSortOrder => 40;

  @override
  List<RouteBase> buildRoutes() {
    return [
      GoRoute(
        path: '/m/digital_wellbeing',
        builder: (context, state) => const WellbeingHomeScreen(),
      ),
      GoRoute(
        path: '/m/digital_wellbeing/pause',
        builder: (context, state) {
          final sourcePkg = state.uri.queryParameters['source'];
          final durationParam = int.tryParse(
            state.uri.queryParameters['durationSec'] ?? '',
          );
          return WellbeingPauseScreen(
            sourcePackage: sourcePkg,
            initialDurationSec: durationParam,
          );
        },
      ),
    ];
  }

  @override
  Widget? buildTodaySummaryCard(BuildContext context, WidgetRef ref) {
    return const WellbeingTodayCard();
  }

  @override
  Stream<List<TimelineItem>> watchTodayItems(Ref ref, DateTime day) {
    final dao = WellbeingDao(ref.watch(appDatabaseProvider));
    return dao.watchDaySnapshot(day).map((snapshot) {
      final completed = snapshot.completedCount;
      final lastCompleted = snapshot.dayLogs
          .where((l) => l.outcome == PauseOutcome.completed.dbValue)
          .firstOrNull;
      final durationLabel = WellbeingReminderCalculator.formatDuration(
        snapshot.settings.pauseDurationSec,
      );

      final TimelineItemStatus status;
      if (completed > 0 && lastCompleted != null) {
        status = TimelineDone(
          DateTime.fromMillisecondsSinceEpoch(
            lastCompleted.loggedAt,
            isUtc: true,
          ).toLocal(),
        );
      } else {
        status = const TimelinePending();
      }

      final subtitle = completed == 0
          ? 'Ritmo: pausa de $durationLabel a cada ${snapshot.settings.pauseIntervalMin} min'
          : '$completed ${completed == 1 ? 'pausa feita' : 'pausas feitas'} hoje · '
                '${WellbeingReminderCalculator.formatDuration(snapshot.totalCompletedPauseSec)}';

      return [
        TimelineItem(
          id: 'wellbeing:daily:${day.year}-${day.month}-${day.day}',
          moduleId: moduleId,
          scheduledAt: null,
          title: 'Pausas de tela',
          subtitle: subtitle,
          status: status,
          deepLinkRoute: '/m/digital_wellbeing/pause',
          primaryActionLabel: 'Registrar pausa',
          onPrimaryAction: (widgetRef) async {
            await widgetRef
                .read(wellbeingDaoProvider)
                .logPause(
                  triggerKind: PauseTriggerKind.manual,
                  durationSec: snapshot.settings.pauseDurationSec,
                  outcome: PauseOutcome.completed,
                );
          },
          onUndoAction: lastCompleted != null
              ? (widgetRef) async {
                  await widgetRef
                      .read(wellbeingDaoProvider)
                      .undoPauseLog(lastCompleted.id);
                }
              : null,
        ),
      ];
    });
  }

  @override
  Future<List<NotificationIntent>> buildUpcomingNotifications(
    Ref ref, {
    required DateTime from,
    required DateTime to,
  }) async {
    final dao = WellbeingDao(ref.read(appDatabaseProvider));
    final settings = await dao.getOrCreateSettings();

    final slots = WellbeingReminderCalculator.generateUpcomingSlots(
      settings: settings,
      from: from,
      to: to,
    );

    return [
      for (final slot in slots)
        NotificationIntent(
          moduleId: moduleId,
          entityId: settings.id,
          occurrenceKey: slot.occurrenceKey,
          profile: NotificationProfile.contextual,
          scheduledFor: slot.scheduledAt,
          title: slot.title,
          body: slot.body,
          deepLinkRoute: '/m/digital_wellbeing/pause',
          actionIds: const [NotificationChannels.actionWellbeingPauseDone],
          payload: {
            'durationSec': settings.pauseDurationSec,
            'isNightMode': slot.isNightMode,
          },
        ),
    ];
  }

  @override
  Future<void> handleNotificationAction(
    AppDatabase db, {
    required String actionId,
    required Map<String, Object?> payload,
  }) async {
    if (actionId != NotificationChannels.actionWellbeingPauseDone) return;
    final dao = WellbeingDao(db);
    final durationSec = (payload['durationSec'] as num?)?.toInt() ?? 300;
    await dao.logPause(
      triggerKind: PauseTriggerKind.scheduled,
      durationSec: durationSec,
      outcome: PauseOutcome.completed,
    );
  }

  @override
  Future<Map<String, Object?>> exportData(AppDatabase db) {
    return WellbeingDao(db).exportModuleData();
  }

  @override
  Future<void> importData(
    AppDatabase db,
    Map<String, Object?> data, {
    required BackupImportMode mode,
  }) {
    return WellbeingDao(db).importModuleData(data, mode: mode);
  }

  @override
  Future<void> onModuleDisabled() async {
    final target = platform ?? createDefaultWellbeingPlatform();
    await target.stopPauseShield();
  }
}
