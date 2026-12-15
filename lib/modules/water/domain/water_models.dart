import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';

/// Ícones amigáveis para recipientes de hidratação.
enum WaterContainerIcon {
  glass('glass', 'Copo', Icons.local_drink_outlined),
  mug('mug', 'Caneca', Icons.coffee_outlined),
  bottle('bottle', 'Garrafa', Icons.water_drop_outlined),
  pitcher('pitcher', 'Jarra', Icons.opacity_rounded);

  final String key;
  final String label;
  final IconData icon;

  const WaterContainerIcon(this.key, this.label, this.icon);

  static WaterContainerIcon fromKey(String key) {
    return WaterContainerIcon.values.firstWhere(
      (e) => e.key == key,
      orElse: () => WaterContainerIcon.glass,
    );
  }
}

/// Resumo diário de hidratação (usado no gráfico/lista de 7 dias).
class WaterDaySummary {
  final DateTime date;
  final int totalMl;
  final int goalMl;

  const WaterDaySummary({
    required this.date,
    required this.totalMl,
    required this.goalMl,
  });

  double get progress => goalMl > 0 ? (totalMl / goalMl).clamp(0.0, 1.0) : 0.0;

  bool get goalMet => goalMl > 0 && totalMl >= goalMl;
}

/// Ocorrência calculada de lembrete gentil de água.
class WaterReminderSlot {
  final DateTime scheduledAt;
  final String occurrenceKey;

  const WaterReminderSlot({
    required this.scheduledAt,
    required this.occurrenceKey,
  });
}

/// Motor puro de cálculo de lembretes gentis de hidratação.
///
/// Respeita a janela acordada `[wakeTimeMin, sleepTimeMin]` e silencia
/// automaticamente o restante do dia atual quando `silenceWhenGoalMet == true`
/// e `todayTotalMl >= dailyGoalMl`.
abstract final class WaterReminderCalculator {
  static String buildOccurrenceKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return 'water:$y-$m-${d}T$hh:$mm';
  }

  static List<WaterReminderSlot> generateUpcomingSlots({
    required WaterSetting settings,
    required DateTime from,
    required DateTime to,
    required int todayTotalMl,
    DateTime? todayDate,
  }) {
    if (to.isBefore(from)) return const [];
    final interval = settings.reminderIntervalMin;
    if (interval <= 0) return const [];

    final wake = settings.wakeTimeMin.clamp(0, 1439);
    final sleep = settings.sleepTimeMin.clamp(0, 1439);
    if (sleep <= wake) return const [];

    final refToday = todayDate ?? from;
    final todayGoalMet =
        settings.silenceWhenGoalMet && todayTotalMl >= settings.dailyGoalMl;

    final result = <WaterReminderSlot>[];
    var cursorDay = DateTime(from.year, from.month, from.day);
    final lastDay = DateTime(to.year, to.month, to.day);

    while (!cursorDay.isAfter(lastDay)) {
      final isToday =
          cursorDay.year == refToday.year &&
          cursorDay.month == refToday.month &&
          cursorDay.day == refToday.day;

      if (!(isToday && todayGoalMet)) {
        for (var min = wake + interval; min <= sleep; min += interval) {
          final dt = DateTime(
            cursorDay.year,
            cursorDay.month,
            cursorDay.day,
            min ~/ 60,
            min % 60,
          );
          if (dt.isAfter(from) && !dt.isAfter(to)) {
            result.add(
              WaterReminderSlot(
                scheduledAt: dt,
                occurrenceKey: buildOccurrenceKey(dt),
              ),
            );
          }
        }
      }

      cursorDay = DateTime(cursorDay.year, cursorDay.month, cursorDay.day + 1);
    }

    return result;
  }

  static String formatMl(int ml) {
    if (ml >= 1000) {
      final thousands = ml ~/ 1000;
      final rem = (ml % 1000).toString().padLeft(3, '0');
      return '$thousands.$rem ml';
    }
    return '$ml ml';
  }
}
