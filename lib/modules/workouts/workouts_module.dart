import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/modules/app_module.dart';
import '../../core/notifications/notification_channels.dart';
import '../../core/providers/core_providers.dart';
import 'data/workouts_dao.dart';
import 'domain/workout_models.dart';
import 'presentation/workout_form_screen.dart';
import 'presentation/workouts_home_screen.dart';
import 'presentation/workouts_today_card.dart';
import 'workouts_providers.dart';

/// Callback opcional para agendar snooze de treino em 15 minutos.
typedef WorkoutSnoozeScheduler =
    Future<void> Function({
      required String planId,
      required String title,
      required String body,
      required Map<String, Object?> payload,
    });

/// Implementação plugável do Módulo **Exercícios** (Fase 2).
class WorkoutsModule implements AppModule {
  final WorkoutSnoozeScheduler? onSnoozeRequested;

  const WorkoutsModule({this.onSnoozeRequested});

  static const String moduleId = 'workouts';

  @override
  String get id => moduleId;

  @override
  String get name => 'Exercícios';

  @override
  String get shortDescription =>
      'Dias fixos ou meta semanal flexível, lembrete pré-treino e constância sem culpa.';

  @override
  IconData get icon => Icons.directions_run_rounded;

  @override
  Color get accentColor => const Color(0xFFC87D55);

  @override
  ModuleCategory get category => ModuleCategory.habits;

  @override
  bool get defaultEnabled => false;

  @override
  int get defaultSortOrder => 30;

  @override
  List<RouteBase> buildRoutes() {
    return [
      GoRoute(
        path: '/m/workouts',
        builder: (context, state) => const WorkoutsHomeScreen(),
      ),
      GoRoute(
        path: '/m/workouts/new',
        builder: (context, state) => const WorkoutFormScreen(),
      ),
      GoRoute(
        path: '/m/workouts/edit/:id',
        builder: (context, state) =>
            WorkoutFormScreen(planId: state.pathParameters['id']),
      ),
    ];
  }

  @override
  Widget? buildTodaySummaryCard(BuildContext context, WidgetRef ref) {
    return const WorkoutsTodayCard();
  }

  @override
  Stream<List<TimelineItem>> watchTodayItems(Ref ref, DateTime day) {
    final dao = WorkoutsDao(ref.watch(appDatabaseProvider));
    return dao.watchSnapshot(day).map((snapshot) {
      final items = <TimelineItem>[];

      for (final plan in snapshot.plans) {
        if (!WorkoutReminderCalculator.isPlanActiveOnDay(plan, day)) {
          continue;
        }
        final todayLog = snapshot.findTodayLogForPlan(plan.id);
        final doneCount = snapshot.completedThisWeekByPlan[plan.id] ?? 0;
        final targetCount = WorkoutReminderCalculator.weeklyTargetFor(plan);

        final DateTime? scheduledAt = plan.reminderTimeMin != null
            ? DateTime(
                day.year,
                day.month,
                day.day,
                plan.reminderTimeMin! ~/ 60,
                plan.reminderTimeMin! % 60,
              )
            : null;

        final TimelineItemStatus status;
        if (todayLog != null) {
          status = TimelineDone(
            DateTime.fromMillisecondsSinceEpoch(
              todayLog.performedAt,
              isUtc: true,
            ).toLocal(),
          );
        } else {
          status = const TimelinePending();
        }

        items.add(
          TimelineItem(
            id: 'workouts:${plan.id}:${day.year}-${day.month}-${day.day}',
            moduleId: moduleId,
            scheduledAt: scheduledAt,
            title: plan.name,
            subtitle:
                '${plan.modality} · ${plan.targetDurationMin} min · $doneCount/$targetCount na semana',
            status: status,
            deepLinkRoute: '/m/workouts',
            primaryActionLabel: 'Concluir',
            onPrimaryAction: (widgetRef) async {
              await widgetRef
                  .read(workoutsDaoProvider)
                  .logWorkout(
                    planId: plan.id,
                    modality: plan.modality,
                    durationMin: plan.targetDurationMin,
                    effortRpe: 3,
                  );
              try {
                await widgetRef.read(notificationReconcilerProvider)();
              } catch (_) {}
            },
            onUndoAction: todayLog != null
                ? (widgetRef) async {
                    await widgetRef
                        .read(workoutsDaoProvider)
                        .undoWorkoutLog(todayLog.id);
                    try {
                      await widgetRef.read(notificationReconcilerProvider)();
                    } catch (_) {}
                  }
                : null,
          ),
        );
      }

      return items;
    });
  }

  @override
  Future<List<NotificationIntent>> buildUpcomingNotifications(
    Ref ref, {
    required DateTime from,
    required DateTime to,
  }) async {
    final dao = WorkoutsDao(ref.read(appDatabaseProvider));
    final snapshot = await dao.loadSnapshot(from);

    final slots = WorkoutReminderCalculator.generateUpcomingReminders(
      plans: snapshot.plans,
      from: from,
      to: to,
      completedThisWeekByPlan: snapshot.completedThisWeekByPlan,
    );

    return [
      for (final slot in slots)
        NotificationIntent(
          moduleId: moduleId,
          entityId: slot.plan.id,
          occurrenceKey: slot.occurrenceKey,
          profile: NotificationProfile.contextual,
          scheduledFor: slot.scheduledAt,
          title: 'Hora do movimento: ${slot.plan.name}',
          body:
              '${slot.plan.modality} (${slot.plan.targetDurationMin} min) — no seu ritmo.',
          deepLinkRoute: '/m/workouts',
          actionIds: const [
            NotificationChannels.actionWorkoutConfirm,
            NotificationChannels.actionWorkoutSnooze,
          ],
          payload: {
            'planId': slot.plan.id,
            'planName': slot.plan.name,
            'modality': slot.plan.modality,
            'durationMin': slot.plan.targetDurationMin,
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
    final planId = payload['planId'] as String?;
    final modality = (payload['modality'] as String?) ?? 'Caminhada';
    final durationMin = (payload['durationMin'] as num?)?.toInt() ?? 30;
    final dao = WorkoutsDao(db);

    switch (actionId) {
      case NotificationChannels.actionWorkoutConfirm:
        await dao.logWorkout(
          planId: planId,
          modality: modality,
          durationMin: durationMin,
          effortRpe: 3,
        );
      case NotificationChannels.actionWorkoutSnooze:
        if (onSnoozeRequested != null && planId != null) {
          final name = (payload['planName'] as String?) ?? modality;
          await onSnoozeRequested!(
            planId: planId,
            title: 'Lembrete de treino: $name',
            body: 'Passaram 15 min — pronto para começar no seu ritmo?',
            payload: payload,
          );
        }
    }
  }

  @override
  Future<Map<String, Object?>> exportData(AppDatabase db) {
    return WorkoutsDao(db).exportModuleData();
  }

  @override
  Future<void> importData(
    AppDatabase db,
    Map<String, Object?> data, {
    required BackupImportMode mode,
  }) {
    return WorkoutsDao(db).importModuleData(data, mode: mode);
  }

  @override
  Future<void> onModuleDisabled() async {}
}
