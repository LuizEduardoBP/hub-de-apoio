import 'package:drift/drift.dart';

import '../../../core/database/sync_columns_mixin.dart';

/// Planos de treino do Módulo Exercícios.
class WorkoutPlans extends Table with SyncColumnsMixin {
  TextColumn get name => text()();

  TextColumn get modality => text()();

  /// Valores: `weekdays` (dias fixos) ou `weekly_count` (meta semanal flexível).
  TextColumn get goalKind =>
      text().withDefault(const Constant('weekly_count'))();

  /// Bitmask de dias da semana (Seg=1..Dom=64), usado quando `goalKind == 'weekdays'`.
  IntColumn get weekdaysMask => integer().nullable()();

  /// Quantidade alvo de treinos na semana (ex.: 3), usado quando `goalKind == 'weekly_count'`.
  IntColumn get weeklyTargetCount => integer().nullable()();

  IntColumn get targetDurationMin =>
      integer().withDefault(const Constant(30))();

  /// Horário do lembrete pré-treino em minutos desde 00:00 (opcional).
  IntColumn get reminderTimeMin => integer().nullable()();

  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// Histórico de treinos realizados.
@TableIndex(name: 'idx_workout_logs_performed_at', columns: {#performedAt})
class WorkoutLogs extends Table with SyncColumnsMixin {
  TextColumn get planId => text().nullable().references(
    WorkoutPlans,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get modality => text()();

  IntColumn get performedAt => integer()();

  IntColumn get durationMin => integer()();

  /// Percepção de esforço de 1 (Muito leve) a 5 (Muito intenso).
  IntColumn get effortRpe => integer().withDefault(const Constant(3))();

  TextColumn get notes => text().nullable()();
}
