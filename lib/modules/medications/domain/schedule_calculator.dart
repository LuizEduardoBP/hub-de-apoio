import 'dart:convert';

import '../../../core/database/app_database.dart';
import 'medication_models.dart';

/// Ocorrência calculada para uma agenda de medicamento.
class ScheduledDoseOccurrence {
  final Medication medication;
  final MedicationSchedule schedule;
  final DateTime scheduledAt;
  final String occurrenceKey;

  const ScheduledDoseOccurrence({
    required this.medication,
    required this.schedule,
    required this.scheduledAt,
    required this.occurrenceKey,
  });
}

/// Motor puro de cálculo das 5 agendas do Módulo Remédios.
///
/// Suporta:
/// 1. `fixed_times`: todos os dias nos horários informados em `timesJson`.
/// 2. `interval_hours`: a cada X horas a partir da âncora (último `takenAt`
///    ou `startDate + times[0]`).
/// 3. `specific_weekdays`: somente nos dias marcados em `weekdaysMask`.
/// 4. `temp_cycle_days`: encerra automaticamente em `startDate + cycleDays - 1`.
/// 5. `as_needed`: sem ocorrências agendadas automaticamente.
abstract final class MedicationScheduleCalculator {
  /// Gera chave idempotente estável para deduplicação e diff de notificações.
  static String buildOccurrenceKey(String scheduleId, DateTime scheduledAt) {
    final isoDate = formatIsoDate(scheduledAt);
    final hm = formatTimeHm(scheduledAt);
    return 'med:$scheduleId:${isoDate}T$hm';
  }

  /// Faz parse seguro da lista de horários `"HH:mm"` de [timesJson].
  static List<(int hour, int minute)> parseTimes(String timesJson) {
    try {
      final decoded = jsonDecode(timesJson);
      if (decoded is! List) return const [];
      final result = <(int, int)>[];
      for (final item in decoded) {
        if (item is! String) continue;
        final parts = item.split(':');
        if (parts.length != 2) continue;
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
          result.add((h, m));
        }
      }
      result.sort((a, b) {
        final byHour = a.$1.compareTo(b.$1);
        return byHour != 0 ? byHour : a.$2.compareTo(b.$2);
      });
      return result;
    } catch (_) {
      return const [];
    }
  }

  /// Calcula a data final efetiva da agenda (inclusive), se houver.
  static DateTime? effectiveEndDate(MedicationSchedule schedule) {
    final start = parseIsoDate(schedule.startDate);
    DateTime? explicitEnd = schedule.endDate != null
        ? parseIsoDate(schedule.endDate!)
        : null;

    if (schedule.scheduleKind == MedicationScheduleKind.tempCycleDays.code &&
        schedule.cycleDays != null &&
        schedule.cycleDays! > 0) {
      final cycleEnd = start.add(Duration(days: schedule.cycleDays! - 1));
      if (explicitEnd == null || cycleEnd.isBefore(explicitEnd)) {
        explicitEnd = cycleEnd;
      }
    }
    return explicitEnd;
  }

  /// Calcula todas as ocorrências de [schedule] dentro da janela `[from, to]` (inclusive).
  ///
  /// [lastTakenAt] é usado como âncora opcional para agendas do tipo `interval_hours`.
  static List<ScheduledDoseOccurrence> generateOccurrences({
    required Medication medication,
    required MedicationSchedule schedule,
    required DateTime from,
    required DateTime to,
    DateTime? lastTakenAt,
  }) {
    if (!medication.active || !schedule.active) return const [];
    if (medication.deletedAt != null || schedule.deletedAt != null) {
      return const [];
    }
    if (to.isBefore(from)) return const [];

    final kind = MedicationScheduleKind.fromCode(schedule.scheduleKind);
    if (kind == MedicationScheduleKind.asNeeded) {
      return const [];
    }

    final startDay = parseIsoDate(schedule.startDate);
    final endDay = effectiveEndDate(schedule);
    final endLimit = endDay != null
        ? DateTime(endDay.year, endDay.month, endDay.day, 23, 59, 59, 999)
        : null;

    if (endLimit != null && from.isAfter(endLimit)) {
      return const [];
    }

    final effectiveTo = (endLimit != null && endLimit.isBefore(to))
        ? endLimit
        : to;

    if (kind == MedicationScheduleKind.intervalHours) {
      return _generateIntervalOccurrences(
        medication: medication,
        schedule: schedule,
        startDay: startDay,
        from: from,
        to: effectiveTo,
        lastTakenAt: lastTakenAt,
      );
    }

    final times = parseTimes(schedule.timesJson);
    if (times.isEmpty) return const [];

    final occurrences = <ScheduledDoseOccurrence>[];
    var cursor = DateTime(from.year, from.month, from.day);
    if (cursor.isBefore(startDay)) {
      cursor = startDay;
    }
    final lastDay = DateTime(
      effectiveTo.year,
      effectiveTo.month,
      effectiveTo.day,
    );

    while (!cursor.isAfter(lastDay)) {
      final allowedDay = switch (kind) {
        MedicationScheduleKind.specificWeekdays => WeekdayMask.containsWeekday(
          schedule.weekdaysMask ?? WeekdayMask.all,
          cursor.weekday,
        ),
        MedicationScheduleKind.fixedTimes ||
        MedicationScheduleKind.tempCycleDays => true,
        MedicationScheduleKind.intervalHours ||
        MedicationScheduleKind.asNeeded => false,
      };

      if (allowedDay) {
        for (final (hour, minute) in times) {
          final dt = DateTime(
            cursor.year,
            cursor.month,
            cursor.day,
            hour,
            minute,
          );
          if (!dt.isBefore(from) && !dt.isAfter(effectiveTo)) {
            occurrences.add(
              ScheduledDoseOccurrence(
                medication: medication,
                schedule: schedule,
                scheduledAt: dt,
                occurrenceKey: buildOccurrenceKey(schedule.id, dt),
              ),
            );
          }
        }
      }

      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }

    return occurrences;
  }

  static List<ScheduledDoseOccurrence> _generateIntervalOccurrences({
    required Medication medication,
    required MedicationSchedule schedule,
    required DateTime startDay,
    required DateTime from,
    required DateTime to,
    DateTime? lastTakenAt,
  }) {
    final intervalHours = schedule.intervalHours;
    if (intervalHours == null || intervalHours <= 0) return const [];

    final step = Duration(hours: intervalHours);
    final times = parseTimes(schedule.timesJson);
    final initialHour = times.isNotEmpty ? times.first.$1 : 8;
    final initialMinute = times.isNotEmpty ? times.first.$2 : 0;

    DateTime cursor;
    if (lastTakenAt != null) {
      cursor = DateTime(
        lastTakenAt.year,
        lastTakenAt.month,
        lastTakenAt.day,
        lastTakenAt.hour,
        lastTakenAt.minute,
      ).add(step);
    } else {
      cursor = DateTime(
        startDay.year,
        startDay.month,
        startDay.day,
        initialHour,
        initialMinute,
      );
    }

    // Avança rapidamente até a janela [from, to] sem loop desnecessário.
    if (cursor.isBefore(from)) {
      final diffMs =
          from.millisecondsSinceEpoch - cursor.millisecondsSinceEpoch;
      final stepMs = step.inMilliseconds;
      final jumps = diffMs ~/ stepMs;
      cursor = cursor.add(Duration(milliseconds: jumps * stepMs));
      while (cursor.isBefore(from)) {
        cursor = cursor.add(step);
      }
    }

    final result = <ScheduledDoseOccurrence>[];
    // Limite de segurança para evitar listas infinitas em janelas enormes.
    var safety = 0;
    while (!cursor.isAfter(to) && safety < 500) {
      result.add(
        ScheduledDoseOccurrence(
          medication: medication,
          schedule: schedule,
          scheduledAt: cursor,
          occurrenceKey: buildOccurrenceKey(schedule.id, cursor),
        ),
      );
      cursor = cursor.add(step);
      safety++;
    }
    return result;
  }

  /// Gera ocorrências de um único dia civil (`00:00` até `23:59:59.999`).
  static List<ScheduledDoseOccurrence> generateForDay({
    required Medication medication,
    required MedicationSchedule schedule,
    required DateTime day,
    DateTime? lastTakenAt,
  }) {
    final from = DateTime(day.year, day.month, day.day);
    final to = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    return generateOccurrences(
      medication: medication,
      schedule: schedule,
      from: from,
      to: to,
      lastTakenAt: lastTakenAt,
    );
  }
}
