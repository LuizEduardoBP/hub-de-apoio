import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/uuid_v7.dart';
import '../../../core/modules/app_module.dart';
import '../domain/workout_models.dart';

/// Snapshot semanal e diário do Módulo Exercícios.
class TodayWorkoutsSnapshot {
  final List<WorkoutPlan> plans;
  final List<WorkoutLog> weekLogs;
  final List<WorkoutLog> todayLogs;
  final List<WorkoutLog> recentLogs;
  final Map<String, int> completedThisWeekByPlan;
  final int weeklyTargetTotal;

  const TodayWorkoutsSnapshot({
    required this.plans,
    required this.weekLogs,
    required this.todayLogs,
    required this.recentLogs,
    required this.completedThisWeekByPlan,
    required this.weeklyTargetTotal,
  });

  int get completedThisWeekTotal => weekLogs.length;

  /// Quantos dias distintos da semana atual tiveram ao menos 1 treino.
  int get activeDaysThisWeek {
    final days = <String>{};
    for (final log in weekLogs) {
      final dt = DateTime.fromMillisecondsSinceEpoch(
        log.performedAt,
        isUtc: true,
      ).toLocal();
      days.add('${dt.year}-${dt.month}-${dt.day}');
    }
    return days.length;
  }

  /// Verifica se um plano já foi concluído hoje.
  WorkoutLog? findTodayLogForPlan(String planId) {
    for (final log in todayLogs) {
      if (log.planId == planId) return log;
    }
    return null;
  }
}

/// Acesso a dados do Módulo Exercícios.
class WorkoutsDao {
  final AppDatabase db;

  const WorkoutsDao(this.db);

  Future<List<WorkoutPlan>> getActivePlans() {
    return (db.select(db.workoutPlans)
          ..where((t) => t.deletedAt.isNull() & t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<WorkoutPlan?> getPlanById(String id) {
    return (db.select(
      db.workoutPlans,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<String> savePlan({
    String? id,
    required String name,
    required String modality,
    required WorkoutGoalKind goalKind,
    int? weekdaysMask,
    int? weeklyTargetCount,
    int targetDurationMin = 30,
    int? reminderTimeMin,
  }) async {
    final now = nowUtcEpochMs();
    final planId = id ?? generateUuidV7();
    final existing = await getPlanById(planId);

    if (existing == null) {
      await db
          .into(db.workoutPlans)
          .insert(
            WorkoutPlansCompanion.insert(
              id: Value(planId),
              name: name.trim(),
              modality: modality.trim(),
              goalKind: Value(goalKind.code),
              weekdaysMask: Value(
                goalKind == WorkoutGoalKind.weekdays ? weekdaysMask : null,
              ),
              weeklyTargetCount: Value(
                goalKind == WorkoutGoalKind.weeklyCount
                    ? (weeklyTargetCount ?? 3)
                    : null,
              ),
              targetDurationMin: Value(targetDurationMin.clamp(5, 360)),
              reminderTimeMin: Value(reminderTimeMin),
              active: const Value(true),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    } else {
      await (db.update(
        db.workoutPlans,
      )..where((t) => t.id.equals(planId))).write(
        WorkoutPlansCompanion(
          name: Value(name.trim()),
          modality: Value(modality.trim()),
          goalKind: Value(goalKind.code),
          weekdaysMask: Value(
            goalKind == WorkoutGoalKind.weekdays ? weekdaysMask : null,
          ),
          weeklyTargetCount: Value(
            goalKind == WorkoutGoalKind.weeklyCount
                ? (weeklyTargetCount ?? 3)
                : null,
          ),
          targetDurationMin: Value(targetDurationMin.clamp(5, 360)),
          reminderTimeMin: Value(reminderTimeMin),
          updatedAt: Value(now),
        ),
      );
    }
    return planId;
  }

  Future<void> archivePlan(String planId) async {
    final now = nowUtcEpochMs();
    await (db.update(db.workoutPlans)..where((t) => t.id.equals(planId))).write(
      WorkoutPlansCompanion(
        active: const Value(false),
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<String> logWorkout({
    String? planId,
    required String modality,
    required int durationMin,
    int effortRpe = 3,
    String? notes,
    DateTime? performedAt,
  }) async {
    final now = nowUtcEpochMs();
    final logId = generateUuidV7();
    final ts = (performedAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch;

    await db
        .into(db.workoutLogs)
        .insert(
          WorkoutLogsCompanion.insert(
            id: Value(logId),
            planId: Value(planId),
            modality: modality.trim(),
            performedAt: ts,
            durationMin: durationMin.clamp(1, 600),
            effortRpe: Value(effortRpe.clamp(1, 5)),
            notes: Value(notes?.trim().isEmpty ?? true ? null : notes!.trim()),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return logId;
  }

  Future<void> undoWorkoutLog(String logId) async {
    final now = nowUtcEpochMs();
    await (db.update(db.workoutLogs)..where((t) => t.id.equals(logId))).write(
      WorkoutLogsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<List<WorkoutLog>> getLogsInRange({
    required DateTime from,
    required DateTime to,
  }) {
    final fromMs = from.toUtc().millisecondsSinceEpoch;
    final toMs = to.toUtc().millisecondsSinceEpoch;
    return (db.select(db.workoutLogs)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.performedAt.isBiggerOrEqualValue(fromMs) &
                t.performedAt.isSmallerOrEqualValue(toMs),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.performedAt)]))
        .get();
  }

  Future<List<WorkoutLog>> getRecentLogs({int limit = 20}) {
    return (db.select(db.workoutLogs)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.performedAt)])
          ..limit(limit))
        .get();
  }

  Future<TodayWorkoutsSnapshot> loadSnapshot(DateTime day) async {
    final plans = await getActivePlans();
    final weekStart = WorkoutReminderCalculator.startOfWeek(day);
    final weekEnd = WorkoutReminderCalculator.endOfWeek(day);
    final weekLogs = await getLogsInRange(from: weekStart, to: weekEnd);
    final recentLogs = await getRecentLogs();

    final todayLogs = <WorkoutLog>[];
    final byPlan = <String, int>{};

    for (final log in weekLogs) {
      if (log.planId != null) {
        byPlan[log.planId!] = (byPlan[log.planId!] ?? 0) + 1;
      }
      final dt = DateTime.fromMillisecondsSinceEpoch(
        log.performedAt,
        isUtc: true,
      ).toLocal();
      if (dt.year == day.year && dt.month == day.month && dt.day == day.day) {
        todayLogs.add(log);
      }
    }

    var weeklyTarget = 0;
    for (final p in plans) {
      weeklyTarget += WorkoutReminderCalculator.weeklyTargetFor(p);
    }

    return TodayWorkoutsSnapshot(
      plans: plans,
      weekLogs: weekLogs,
      todayLogs: todayLogs,
      recentLogs: recentLogs,
      completedThisWeekByPlan: byPlan,
      weeklyTargetTotal: weeklyTarget,
    );
  }

  Stream<TodayWorkoutsSnapshot> watchSnapshot(DateTime day) {
    return db
        .customSelect(
          'SELECT COUNT(*) AS c FROM workout_plans '
          'UNION ALL SELECT COUNT(*) FROM workout_logs',
          readsFrom: {db.workoutPlans, db.workoutLogs},
        )
        .watch()
        .asyncMap((_) => loadSnapshot(day));
  }

  // ---------------------------------------------------------------------------
  // Backup / Restore JSON
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>> exportModuleData() async {
    final plans = await db.select(db.workoutPlans).get();
    final logs = await db.select(db.workoutLogs).get();

    return {
      'plans': [
        for (final p in plans)
          {
            'id': p.id,
            'name': p.name,
            'modality': p.modality,
            'goalKind': p.goalKind,
            'weekdaysMask': p.weekdaysMask,
            'weeklyTargetCount': p.weeklyTargetCount,
            'targetDurationMin': p.targetDurationMin,
            'reminderTimeMin': p.reminderTimeMin,
            'active': p.active,
            'createdAt': p.createdAt,
            'updatedAt': p.updatedAt,
            'deletedAt': p.deletedAt,
          },
      ],
      'logs': [
        for (final l in logs)
          {
            'id': l.id,
            'planId': l.planId,
            'modality': l.modality,
            'performedAt': l.performedAt,
            'durationMin': l.durationMin,
            'effortRpe': l.effortRpe,
            'notes': l.notes,
            'createdAt': l.createdAt,
            'updatedAt': l.updatedAt,
            'deletedAt': l.deletedAt,
          },
      ],
    };
  }

  Future<void> importModuleData(
    Map<String, Object?> data, {
    required BackupImportMode mode,
  }) async {
    if (mode == BackupImportMode.replace) {
      await db.delete(db.workoutLogs).go();
      await db.delete(db.workoutPlans).go();
    }

    final plansRaw = (data['plans'] as List?) ?? const [];
    final logsRaw = (data['logs'] as List?) ?? const [];

    for (final item in plansRaw) {
      if (item is! Map) continue;
      final m = item.map((k, v) => MapEntry(k.toString(), v));
      final id = m['id'] as String?;
      if (id == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.workoutPlans,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) continue;
      }
      await db
          .into(db.workoutPlans)
          .insertOnConflictUpdate(
            WorkoutPlansCompanion.insert(
              id: Value(id),
              name: (m['name'] as String?) ?? 'Treino',
              modality: (m['modality'] as String?) ?? 'Caminhada',
              goalKind: Value((m['goalKind'] as String?) ?? 'weekly_count'),
              weekdaysMask: Value((m['weekdaysMask'] as num?)?.toInt()),
              weeklyTargetCount: Value(
                (m['weeklyTargetCount'] as num?)?.toInt(),
              ),
              targetDurationMin: Value(
                (m['targetDurationMin'] as num?)?.toInt() ?? 30,
              ),
              reminderTimeMin: Value((m['reminderTimeMin'] as num?)?.toInt()),
              active: Value((m['active'] as bool?) ?? true),
              createdAt: Value(
                (m['createdAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              ),
              updatedAt: Value(
                incomingUpdated == 0 ? nowUtcEpochMs() : incomingUpdated,
              ),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
            ),
          );
    }

    for (final item in logsRaw) {
      if (item is! Map) continue;
      final m = item.map((k, v) => MapEntry(k.toString(), v));
      final id = m['id'] as String?;
      if (id == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.workoutLogs,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) continue;
      }
      await db
          .into(db.workoutLogs)
          .insertOnConflictUpdate(
            WorkoutLogsCompanion.insert(
              id: Value(id),
              planId: Value(m['planId'] as String?),
              modality: (m['modality'] as String?) ?? 'Caminhada',
              performedAt:
                  (m['performedAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              durationMin: (m['durationMin'] as num?)?.toInt() ?? 30,
              effortRpe: Value((m['effortRpe'] as num?)?.toInt() ?? 3),
              notes: Value(m['notes'] as String?),
              createdAt: Value(
                (m['createdAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              ),
              updatedAt: Value(
                incomingUpdated == 0 ? nowUtcEpochMs() : incomingUpdated,
              ),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
            ),
          );
    }
  }
}
