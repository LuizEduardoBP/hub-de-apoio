import 'package:drift/drift.dart';

import '../../../core/database/sync_columns_mixin.dart';

/// Medicamentos cadastrados pelo usuário.
@TableIndex(
  name: 'idx_medications_active_deleted',
  columns: {#active, #deletedAt},
)
class Medications extends Table with SyncColumnsMixin {
  TextColumn get name => text()();

  RealColumn get dosageAmount => real()();

  /// Valores esperados: `mg`, `ml`, `drops`, `tablet`, `capsule`, `puff`, `other`.
  TextColumn get dosageUnit => text()();

  /// Valores esperados: `fasting`, `with_food`, `free`.
  TextColumn get instruction => text().withDefault(const Constant('free'))();

  TextColumn get notes => text().nullable()();

  TextColumn get colorToken => text().withDefault(const Constant('sage'))();

  BoolColumn get stockEnabled => boolean().withDefault(const Constant(false))();

  RealColumn get stockQuantity => real().withDefault(const Constant(0))();

  RealColumn get stockLowThreshold => real().withDefault(const Constant(0))();

  BoolColumn get stockAlertSent =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// Agendas vinculadas a um medicamento (suporta os 5 formatos da Fase 1).
class MedicationSchedules extends Table with SyncColumnsMixin {
  TextColumn get medicationId =>
      text().references(Medications, #id, onDelete: KeyAction.cascade)();

  /// Valores: `fixed_times`, `interval_hours`, `specific_weekdays`,
  /// `temp_cycle_days`, `as_needed`.
  TextColumn get scheduleKind => text()();

  /// Lista JSON de horários `["08:00","20:00"]`.
  TextColumn get timesJson => text().withDefault(const Constant('[]'))();

  IntColumn get intervalHours => integer().nullable()();

  /// Bitmask de dias da semana: Seg=1, Ter=2, Qua=4, Qui=8, Sex=16, Sab=32, Dom=64.
  IntColumn get weekdaysMask => integer().nullable()();

  /// Data de início no formato `YYYY-MM-DD`.
  TextColumn get startDate => text()();

  /// Data de término opcional no formato `YYYY-MM-DD`.
  TextColumn get endDate => text().nullable()();

  IntColumn get cycleDays => integer().nullable()();

  RealColumn get doseQuantity => real().withDefault(const Constant(1))();

  /// Valores: `critical` (default) ou `gentle`.
  TextColumn get notificationProfile =>
      text().withDefault(const Constant('critical'))();

  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// Histórico de doses registradas (tomadas, puladas ou adiadas).
@TableIndex(
  name: 'idx_med_doses_log_med_sched',
  columns: {#medicationId, #scheduledAt},
)
class MedicationDosesLog extends Table with SyncColumnsMixin {
  TextColumn get medicationId =>
      text().references(Medications, #id, onDelete: KeyAction.restrict)();

  TextColumn get scheduleId => text().nullable().references(
    MedicationSchedules,
    #id,
    onDelete: KeyAction.setNull,
  )();

  IntColumn get scheduledAt => integer().nullable()();

  IntColumn get takenAt => integer().nullable()();

  /// Valores: `taken`, `skipped`, `snoozed`.
  TextColumn get status => text()();

  RealColumn get doseQuantity => real().withDefault(const Constant(1))();

  TextColumn get notes => text().nullable()();
}
