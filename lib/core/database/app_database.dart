import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../modules/digital_wellbeing/data/wellbeing_tables.dart';
import '../../modules/medications/data/medications_tables.dart';
import '../../modules/water/data/water_tables.dart';
import '../../modules/workouts/data/workouts_tables.dart';
import 'core_tables.dart';
import 'uuid_v7.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    InstalledModules,
    AppSettings,
    ScheduledNotificationsIndex,
    Medications,
    MedicationSchedules,
    MedicationDosesLog,
    WaterSettings,
    WaterContainers,
    WaterLogs,
    WorkoutPlans,
    WorkoutLogs,
    WellbeingSettings,
    WellbeingMonitoredApps,
    WellbeingPauseLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_med_doses_unique_occurrence '
        'ON medication_doses_log (schedule_id, scheduled_at) '
        'WHERE deleted_at IS NULL AND schedule_id IS NOT NULL',
      );
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_wellbeing_monitored_apps_unique_pkg '
        'ON wellbeing_monitored_apps (package_name) '
        'WHERE deleted_at IS NULL',
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(waterSettings);
        await m.createTable(waterContainers);
        await m.createTable(waterLogs);
        await m.createTable(workoutPlans);
        await m.createTable(workoutLogs);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_water_logs_logged_at '
          'ON water_logs (logged_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_workout_logs_performed_at '
          'ON workout_logs (performed_at)',
        );
      }
      if (from < 3) {
        await m.createTable(wellbeingSettings);
        await m.createTable(wellbeingMonitoredApps);
        await m.createTable(wellbeingPauseLogs);
        await customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS idx_wellbeing_monitored_apps_unique_pkg '
          'ON wellbeing_monitored_apps (package_name) '
          'WHERE deleted_at IS NULL',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_wellbeing_pause_logs_logged_at '
          'ON wellbeing_pause_logs (logged_at)',
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'hub_de_apoio');
  }

  // ---------------------------------------------------------------------------
  // Helpers de AppSettings
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>?> getSettingJson(String key) async {
    final row = await (select(
      appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.valueJson);
    if (decoded is Map<String, Object?>) return decoded;
    if (decoded is Map) {
      return decoded.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  Stream<Map<String, Object?>?> watchSettingJson(String key) {
    return (select(
      appSettings,
    )..where((t) => t.key.equals(key))).watchSingleOrNull().map((row) {
      if (row == null) return null;
      final decoded = jsonDecode(row.valueJson);
      if (decoded is Map<String, Object?>) return decoded;
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
      return null;
    });
  }

  Future<void> putSettingJson(String key, Map<String, Object?> value) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(
        key: key,
        valueJson: jsonEncode(value),
        updatedAt: Value(nowUtcEpochMs()),
      ),
    );
  }

  Future<List<AppSetting>> getAllSettings() => select(appSettings).get();

  // ---------------------------------------------------------------------------
  // Helpers de InstalledModules
  // ---------------------------------------------------------------------------

  Future<List<InstalledModule>> getAllInstalledModules() {
    return (select(
      installedModules,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
  }

  Stream<List<InstalledModule>> watchAllInstalledModules() {
    return (select(
      installedModules,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();
  }

  Future<void> upsertInstalledModule(InstalledModulesCompanion entry) {
    return into(installedModules).insertOnConflictUpdate(entry);
  }

  Future<void> setInstalledModuleEnabled(String moduleId, bool enabled) async {
    final now = nowUtcEpochMs();
    await (update(
      installedModules,
    )..where((t) => t.moduleId.equals(moduleId))).write(
      InstalledModulesCompanion(
        enabled: Value(enabled),
        enabledAt: enabled ? Value(now) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers de ScheduledNotificationsIndex
  // ---------------------------------------------------------------------------

  Future<List<ScheduledNotificationsIndexData>> getScheduledNotifications({
    String? status,
  }) {
    final query = select(scheduledNotificationsIndex);
    if (status != null) {
      query.where((t) => t.status.equals(status));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.scheduledFor)]);
    return query.get();
  }

  Future<void> upsertScheduledNotification(
    ScheduledNotificationsIndexCompanion entry,
  ) {
    return into(scheduledNotificationsIndex).insertOnConflictUpdate(entry);
  }

  Future<void> markNotificationStatus(
    String occurrenceKey,
    String status,
  ) async {
    await (update(
      scheduledNotificationsIndex,
    )..where((t) => t.occurrenceKey.equals(occurrenceKey))).write(
      ScheduledNotificationsIndexCompanion(
        status: Value(status),
        updatedAt: Value(nowUtcEpochMs()),
      ),
    );
  }

  Future<void> deleteScheduledNotificationById(int osNotificationId) async {
    await (delete(
      scheduledNotificationsIndex,
    )..where((t) => t.osNotificationId.equals(osNotificationId))).go();
  }
}
