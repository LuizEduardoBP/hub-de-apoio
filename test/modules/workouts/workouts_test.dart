import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/notifications/notification_channels.dart';
import 'package:hub_de_apoio/modules/workouts/data/workouts_dao.dart';
import 'package:hub_de_apoio/modules/workouts/domain/workout_models.dart';
import 'package:hub_de_apoio/modules/workouts/workouts_module.dart';

void main() {
  late AppDatabase db;
  late WorkoutsDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = WorkoutsDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('suporta planos por dias específicos e meta semanal flexível', () async {
    // 2026-12-14 = Segunda, 2026-12-16 = Quarta, 2026-12-18 = Sexta
    final weekdaysMask = WorkoutWeekdayMask.fromWeekdays([
      DateTime.monday,
      DateTime.wednesday,
      DateTime.friday,
    ]);

    final fixedId = await dao.savePlan(
      name: 'Musculação',
      modality: 'Musculação',
      goalKind: WorkoutGoalKind.weekdays,
      weekdaysMask: weekdaysMask,
      targetDurationMin: 45,
      reminderTimeMin: 18 * 60,
    );

    final weeklyId = await dao.savePlan(
      name: 'Caminhada leve',
      modality: 'Caminhada',
      goalKind: WorkoutGoalKind.weeklyCount,
      weeklyTargetCount: 2,
      targetDurationMin: 30,
      reminderTimeMin: 8 * 60,
    );

    final plans = await dao.getActivePlans();
    expect(plans, hasLength(2));

    final fixedPlan = plans.firstWhere((p) => p.id == fixedId);
    final weeklyPlan = plans.firstWhere((p) => p.id == weeklyId);

    // Plano por dias fixos só ativa em Seg/Qua/Sex
    expect(
      WorkoutReminderCalculator.isPlanActiveOnDay(
        fixedPlan,
        DateTime(2026, 12, 14),
      ),
      isTrue,
    );
    expect(
      WorkoutReminderCalculator.isPlanActiveOnDay(
        fixedPlan,
        DateTime(2026, 12, 15),
      ),
      isFalse,
    );

    // Lembretes de dias fixos na semana = 3
    final fixedReminders = WorkoutReminderCalculator.generateUpcomingReminders(
      plans: [fixedPlan],
      from: DateTime(2026, 12, 14, 7, 0),
      to: DateTime(2026, 12, 20, 23, 59),
    );
    expect(fixedReminders, hasLength(3));

    // Meta semanal flexível: quando ainda faltam treinos, emite lembretes;
    // quando atinge 2/2 na semana atual, pausa lembretes no restante da semana atual
    final weeklyBefore = WorkoutReminderCalculator.generateUpcomingReminders(
      plans: [weeklyPlan],
      from: DateTime(2026, 12, 15, 7, 0),
      to: DateTime(2026, 12, 20, 23, 59),
      completedThisWeekByPlan: {weeklyId: 1},
    );
    expect(weeklyBefore, isNotEmpty);

    final weeklyAfter = WorkoutReminderCalculator.generateUpcomingReminders(
      plans: [weeklyPlan],
      from: DateTime(2026, 12, 15, 7, 0),
      to: DateTime(2026, 12, 20, 23, 59),
      completedThisWeekByPlan: {weeklyId: 2},
    );
    expect(weeklyAfter, isEmpty);
  });

  test('constância semanal e undoWorkoutLog funcionam sem culpa', () async {
    final planId = await dao.savePlan(
      name: 'Yoga',
      modality: 'Yoga',
      goalKind: WorkoutGoalKind.weeklyCount,
      weeklyTargetCount: 3,
      targetDurationMin: 20,
    );

    final day1 = DateTime(2026, 12, 15, 8, 0);
    final day2 = DateTime(2026, 12, 16, 8, 0);

    final log1 = await dao.logWorkout(
      planId: planId,
      modality: 'Yoga',
      durationMin: 20,
      effortRpe: 2,
      performedAt: day1,
    );
    await dao.logWorkout(
      planId: planId,
      modality: 'Yoga',
      durationMin: 25,
      effortRpe: 3,
      performedAt: day2,
    );

    final snap = await dao.loadSnapshot(day2);
    expect(snap.completedThisWeekTotal, 2);
    expect(snap.activeDaysThisWeek, 2);
    expect(snap.weeklyTargetTotal, 3);

    await dao.undoWorkoutLog(log1);
    final afterUndo = await dao.loadSnapshot(day2);
    expect(afterUndo.completedThisWeekTotal, 1);
  });

  test(
    'handleNotificationAction registra treino e suporta snooze 15m',
    () async {
      var snoozed = false;
      final module = WorkoutsModule(
        onSnoozeRequested:
            ({
              required planId,
              required title,
              required body,
              required payload,
            }) async {
              snoozed = true;
            },
      );

      final planId = await dao.savePlan(
        name: 'Corrida',
        modality: 'Corrida',
        goalKind: WorkoutGoalKind.weeklyCount,
        weeklyTargetCount: 3,
        targetDurationMin: 30,
      );

      await module.handleNotificationAction(
        db,
        actionId: NotificationChannels.actionWorkoutConfirm,
        payload: {'planId': planId, 'modality': 'Corrida', 'durationMin': 30},
      );
      expect(await dao.getRecentLogs(), hasLength(1));

      await module.handleNotificationAction(
        db,
        actionId: NotificationChannels.actionWorkoutSnooze,
        payload: {
          'planId': planId,
          'planName': 'Corrida',
          'modality': 'Corrida',
          'durationMin': 30,
        },
      );
      expect(snoozed, isTrue);
    },
  );
}
