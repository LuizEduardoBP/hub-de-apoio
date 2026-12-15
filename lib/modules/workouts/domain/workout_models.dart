import '../../../core/database/app_database.dart';

/// Modalidades sugeridas no cadastro de planos e treinos avulsos.
const List<String> kDefaultWorkoutModalities = [
  'Caminhada',
  'Corrida',
  'Musculação',
  'Yoga',
  'Ciclismo',
  'Alongamento',
  'Natação',
];

/// Tipo de meta de um plano de exercício.
enum WorkoutGoalKind {
  weekdays(
    'weekdays',
    'Dias específicos',
    'Treinar nos dias da semana marcados',
  ),
  weeklyCount(
    'weekly_count',
    'Meta semanal',
    'Número flexível de treinos na semana (ex.: 3x/semana)',
  );

  final String code;
  final String label;
  final String description;

  const WorkoutGoalKind(this.code, this.label, this.description);

  static WorkoutGoalKind fromCode(String code) {
    return WorkoutGoalKind.values.firstWhere(
      (e) => e.code == code,
      orElse: () => WorkoutGoalKind.weeklyCount,
    );
  }
}

/// Percepção subjetiva de esforço (1..5) com rótulos gentis.
enum EffortRpe {
  veryLight(1, 'Muito leve'),
  light(2, 'Leve'),
  moderate(3, 'Moderado'),
  strong(4, 'Forte'),
  intense(5, 'Intenso');

  final int value;
  final String label;

  const EffortRpe(this.value, this.label);

  static EffortRpe fromValue(int value) {
    return EffortRpe.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EffortRpe.moderate,
    );
  }
}

/// Bitmask de dias da semana (Seg=1, Ter=2, Qua=4, Qui=8, Sex=16, Sáb=32, Dom=64).
abstract final class WorkoutWeekdayMask {
  static const int all = 127;

  static int bitForWeekday(int weekday) => 1 << (weekday - 1);

  static bool containsWeekday(int mask, int weekday) =>
      (mask & bitForWeekday(weekday)) != 0;

  static int toggleWeekday(int mask, int weekday) =>
      mask ^ bitForWeekday(weekday);

  static int fromWeekdays(Iterable<int> weekdays) {
    var mask = 0;
    for (final d in weekdays) {
      if (d >= 1 && d <= 7) mask |= bitForWeekday(d);
    }
    return mask;
  }

  static const Map<int, String> shortLabels = {
    DateTime.monday: 'Seg',
    DateTime.tuesday: 'Ter',
    DateTime.wednesday: 'Qua',
    DateTime.thursday: 'Qui',
    DateTime.friday: 'Sex',
    DateTime.saturday: 'Sáb',
    DateTime.sunday: 'Dom',
  };

  static int countDays(int mask) {
    var count = 0;
    for (var d = 1; d <= 7; d++) {
      if (containsWeekday(mask, d)) count++;
    }
    return count;
  }

  static String describe(int mask) {
    if (mask == all) return 'Todos os dias';
    final parts = <String>[
      for (var d = 1; d <= 7; d++)
        if (containsWeekday(mask, d)) shortLabels[d]!,
    ];
    return parts.isEmpty ? 'Nenhum dia' : parts.join(', ');
  }
}

/// Ocorrência de lembrete pré-treino calculada para o motor de notificações.
class WorkoutReminderSlot {
  final WorkoutPlan plan;
  final DateTime scheduledAt;
  final String occurrenceKey;

  const WorkoutReminderSlot({
    required this.plan,
    required this.scheduledAt,
    required this.occurrenceKey,
  });
}

/// Motor puro de cálculo de metas semanais e lembretes contextuais de Exercícios.
abstract final class WorkoutReminderCalculator {
  /// Retorna a segunda-feira `00:00` da semana de [day].
  static DateTime startOfWeek(DateTime day) {
    final normalized = DateTime(day.year, day.month, day.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  /// Retorna o domingo `23:59:59.999` da semana de [day].
  static DateTime endOfWeek(DateTime day) {
    final start = startOfWeek(day);
    return DateTime(start.year, start.month, start.day + 6, 23, 59, 59, 999);
  }

  static String buildOccurrenceKey(String planId, DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return 'workout:$planId:$y-$m-${d}T$hh:$mm';
  }

  /// Verifica se um plano está previsto para [day].
  static bool isPlanActiveOnDay(WorkoutPlan plan, DateTime day) {
    if (!plan.active || plan.deletedAt != null) return false;
    final kind = WorkoutGoalKind.fromCode(plan.goalKind);
    if (kind == WorkoutGoalKind.weekdays) {
      return WorkoutWeekdayMask.containsWeekday(
        plan.weekdaysMask ?? 0,
        day.weekday,
      );
    }
    return true;
  }

  /// Meta semanal esperada de um plano (em número de treinos).
  static int weeklyTargetFor(WorkoutPlan plan) {
    final kind = WorkoutGoalKind.fromCode(plan.goalKind);
    if (kind == WorkoutGoalKind.weekdays) {
      return WorkoutWeekdayMask.countDays(plan.weekdaysMask ?? 0);
    }
    return (plan.weeklyTargetCount ?? 3).clamp(1, 7);
  }

  /// Gera lembretes contextuais dentro de `[from, to]` para planos ativos com horário.
  static List<WorkoutReminderSlot> generateUpcomingReminders({
    required List<WorkoutPlan> plans,
    required DateTime from,
    required DateTime to,
    Map<String, int> completedThisWeekByPlan = const {},
  }) {
    if (to.isBefore(from)) return const [];

    final currentWeekStart = startOfWeek(from);
    final currentWeekEnd = endOfWeek(from);
    final result = <WorkoutReminderSlot>[];

    for (final plan in plans) {
      if (!plan.active || plan.deletedAt != null) continue;
      final reminderMin = plan.reminderTimeMin;
      if (reminderMin == null || reminderMin < 0 || reminderMin >= 1440) {
        continue;
      }

      final kind = WorkoutGoalKind.fromCode(plan.goalKind);
      final target = weeklyTargetFor(plan);
      final doneThisWeek = completedThisWeekByPlan[plan.id] ?? 0;

      var cursorDay = DateTime(from.year, from.month, from.day);
      final lastDay = DateTime(to.year, to.month, to.day);

      while (!cursorDay.isAfter(lastDay)) {
        final inCurrentWeek =
            !cursorDay.isBefore(currentWeekStart) &&
            !cursorDay.isAfter(currentWeekEnd);

        final shouldEmit = switch (kind) {
          WorkoutGoalKind.weekdays => WorkoutWeekdayMask.containsWeekday(
            plan.weekdaysMask ?? 0,
            cursorDay.weekday,
          ),
          WorkoutGoalKind.weeklyCount =>
            !(inCurrentWeek && doneThisWeek >= target),
        };

        if (shouldEmit) {
          final dt = DateTime(
            cursorDay.year,
            cursorDay.month,
            cursorDay.day,
            reminderMin ~/ 60,
            reminderMin % 60,
          );
          if (dt.isAfter(from) && !dt.isAfter(to)) {
            result.add(
              WorkoutReminderSlot(
                plan: plan,
                scheduledAt: dt,
                occurrenceKey: buildOccurrenceKey(plan.id, dt),
              ),
            );
          }
        }

        cursorDay = DateTime(
          cursorDay.year,
          cursorDay.month,
          cursorDay.day + 1,
        );
      }
    }

    result.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return result;
  }
}
