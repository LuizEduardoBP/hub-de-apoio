import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/backup/backup_service.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/modules/app_module.dart';
import 'package:hub_de_apoio/core/modules/module_registry.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/data/wellbeing_dao.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/digital_wellbeing_module.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/domain/wellbeing_models.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/platform/pure_flutter_wellbeing_platform.dart';
import 'package:hub_de_apoio/modules/medications/data/medications_dao.dart';
import 'package:hub_de_apoio/modules/medications/domain/medication_models.dart';
import 'package:hub_de_apoio/modules/medications/medications_module.dart';
import 'package:hub_de_apoio/modules/water/data/water_dao.dart';
import 'package:hub_de_apoio/modules/water/water_module.dart';
import 'package:hub_de_apoio/modules/workouts/data/workouts_dao.dart';
import 'package:hub_de_apoio/modules/workouts/domain/workout_models.dart';
import 'package:hub_de_apoio/modules/workouts/workouts_module.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

void main() {
  test(
    'migração Drift v2 -> v3 cria 3 tabelas de Saúde Digital e preserva dados v2',
    () async {
      final raw = sql.sqlite3.openInMemory();
      raw.execute('''
        CREATE TABLE installed_modules (
          module_id TEXT NOT NULL PRIMARY KEY,
          enabled INTEGER NOT NULL DEFAULT 0,
          sort_order INTEGER NOT NULL DEFAULT 0,
          config_json TEXT NOT NULL DEFAULT '{}',
          enabled_at INTEGER NULL,
          updated_at INTEGER NOT NULL
        );
        CREATE TABLE app_settings (
          key TEXT NOT NULL PRIMARY KEY,
          value_json TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        );
        CREATE TABLE scheduled_notifications_index (
          os_notification_id INTEGER NOT NULL PRIMARY KEY,
          module_id TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          occurrence_key TEXT NOT NULL UNIQUE,
          profile TEXT NOT NULL,
          scheduled_for INTEGER NOT NULL,
          status TEXT NOT NULL DEFAULT 'scheduled',
          payload_json TEXT NOT NULL DEFAULT '{}',
          updated_at INTEGER NOT NULL
        );
        CREATE TABLE medications (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          name TEXT NOT NULL,
          dosage_amount REAL NOT NULL,
          dosage_unit TEXT NOT NULL,
          instruction TEXT NOT NULL DEFAULT 'free',
          notes TEXT NULL,
          color_token TEXT NOT NULL DEFAULT 'sage',
          stock_enabled INTEGER NOT NULL DEFAULT 0,
          stock_quantity REAL NOT NULL DEFAULT 0,
          stock_low_threshold REAL NOT NULL DEFAULT 0,
          stock_alert_sent INTEGER NOT NULL DEFAULT 0,
          active INTEGER NOT NULL DEFAULT 1
        );
        CREATE TABLE medication_schedules (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          medication_id TEXT NOT NULL REFERENCES medications(id) ON DELETE CASCADE,
          schedule_kind TEXT NOT NULL,
          times_json TEXT NOT NULL DEFAULT '[]',
          interval_hours INTEGER NULL,
          weekdays_mask INTEGER NULL,
          start_date TEXT NOT NULL,
          end_date TEXT NULL,
          cycle_days INTEGER NULL,
          dose_quantity REAL NOT NULL DEFAULT 1,
          notification_profile TEXT NOT NULL DEFAULT 'critical',
          active INTEGER NOT NULL DEFAULT 1
        );
        CREATE TABLE medication_doses_log (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          medication_id TEXT NOT NULL REFERENCES medications(id) ON DELETE RESTRICT,
          schedule_id TEXT NULL REFERENCES medication_schedules(id) ON DELETE SET NULL,
          scheduled_at INTEGER NULL,
          taken_at INTEGER NULL,
          status TEXT NOT NULL,
          dose_quantity REAL NOT NULL DEFAULT 1,
          notes TEXT NULL
        );
        CREATE TABLE water_settings (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          daily_goal_ml INTEGER NOT NULL DEFAULT 2000,
          wake_time_min INTEGER NOT NULL DEFAULT 480,
          sleep_time_min INTEGER NOT NULL DEFAULT 1320,
          reminder_interval_min INTEGER NOT NULL DEFAULT 120,
          silence_when_goal_met INTEGER NOT NULL DEFAULT 1
        );
        CREATE TABLE water_containers (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          label TEXT NOT NULL,
          volume_ml INTEGER NOT NULL,
          icon_key TEXT NOT NULL DEFAULT 'glass',
          sort_order INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE water_logs (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          container_id TEXT NULL REFERENCES water_containers(id) ON DELETE SET NULL,
          volume_ml INTEGER NOT NULL,
          logged_at INTEGER NOT NULL
        );
        CREATE TABLE workout_plans (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          name TEXT NOT NULL,
          modality TEXT NOT NULL,
          goal_kind TEXT NOT NULL,
          weekdays_mask INTEGER NULL,
          weekly_target_count INTEGER NULL,
          target_duration_min INTEGER NOT NULL DEFAULT 30,
          reminder_time_min INTEGER NULL,
          active INTEGER NOT NULL DEFAULT 1
        );
        CREATE TABLE workout_logs (
          id TEXT NOT NULL PRIMARY KEY,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          plan_id TEXT NULL REFERENCES workout_plans(id) ON DELETE SET NULL,
          modality TEXT NOT NULL,
          performed_at INTEGER NOT NULL,
          duration_min INTEGER NOT NULL,
          effort_rpe INTEGER NOT NULL DEFAULT 3,
          notes TEXT NULL
        );
        PRAGMA user_version = 2;
      ''');

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      raw.execute('''
        INSERT INTO app_settings (key, value_json, updated_at)
        VALUES ('onboarding_done', '{"done":true}', $nowMs);
        INSERT INTO medications (id, created_at, updated_at, name, dosage_amount, dosage_unit)
        VALUES ('med-v2-1', $nowMs, $nowMs, 'Vitamina D', 2000, 'other');
        INSERT INTO water_settings (id, created_at, updated_at, daily_goal_ml)
        VALUES ('water-v2-1', $nowMs, $nowMs, 2400);
        INSERT INTO water_logs (id, created_at, updated_at, volume_ml, logged_at)
        VALUES ('wlog-v2-1', $nowMs, $nowMs, 350, $nowMs);
        INSERT INTO workout_plans (id, created_at, updated_at, name, modality, goal_kind, weekly_target_count, target_duration_min)
        VALUES ('wplan-v2-1', $nowMs, $nowMs, 'Yoga', 'Yoga', 'weekly_count', 3, 20);
      ''');

      // Abre com AppDatabase (schemaVersion = 3), disparando onUpgrade(2 -> 3)
      final db = AppDatabase(NativeDatabase.opened(raw));
      addTearDown(db.close);

      // 1) Dados da v2 preservados 100%
      expect((await db.getSettingJson('onboarding_done'))?['done'], isTrue);
      expect(
        (await MedicationsDao(db).getActiveMedications()).first.name,
        'Vitamina D',
      );
      expect((await WaterDao(db).getOrCreateSettings()).dailyGoalMl, 2400);
      expect(await WaterDao(db).getDayTotalMl(DateTime.now()), 350);
      expect((await WorkoutsDao(db).getActivePlans()).first.name, 'Yoga');

      // 2) Novas tabelas da v3 operacionais
      final wellbeingDao = WellbeingDao(db);
      final settings = await wellbeingDao.getOrCreateSettings();
      expect(settings.pauseIntervalMin, 50);
      expect(settings.pauseDurationSec, 300);

      await wellbeingDao.upsertMonitoredApp(
        packageName: 'com.instagram.android',
        appLabel: 'Instagram',
        sessionLimitMin: 20,
        dailyLimitMin: 60,
      );
      expect(await wellbeingDao.getMonitoredApps(), hasLength(1));

      await wellbeingDao.logPause(
        triggerKind: PauseTriggerKind.manual,
        durationSec: 300,
        outcome: PauseOutcome.completed,
      );
      expect(await wellbeingDao.getDayLogs(DateTime.now()), hasLength(1));
    },
  );

  test(
    'BackupService exporta e restaura todos os 4 módulos (incluindo Saúde Digital)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final registry = ModuleRegistry([
        const MedicationsModule(),
        const WaterModule(),
        const WorkoutsModule(),
        const DigitalWellbeingModule(platform: PureFlutterWellbeingPlatform()),
      ]);
      await registry.seedInstalledModules(db);
      await registry.setModuleEnabled(
        db,
        moduleId: 'digital_wellbeing',
        enabled: true,
      );

      await MedicationsDao(db).saveMedicationWithSchedule(
        name: 'Magnésio',
        dosageAmount: 300,
        dosageUnit: DosageUnit.mg,
        instruction: MedicationInstruction.withFood,
        scheduleKind: MedicationScheduleKind.fixedTimes,
        timesJson: '["21:00"]',
        startDate: '2026-12-16',
      );
      await WaterDao(db).ensureDefaults();
      await WaterDao(db).logWater(volumeMl: 300);
      await WorkoutsDao(db).savePlan(
        name: 'Caminhada',
        modality: 'Caminhada',
        goalKind: WorkoutGoalKind.weeklyCount,
        weeklyTargetCount: 3,
        targetDurationMin: 30,
      );

      final wbDao = WellbeingDao(db);
      await wbDao.saveSettings(
        pauseIntervalMin: 20,
        pauseDurationSec: 20,
        nightModeEnabled: true,
        nightModeStartMin: 22 * 60 + 30,
        remindersEnabled: true,
        androidMonitorEnabled: true,
      );
      await wbDao.upsertMonitoredApp(
        packageName: 'com.zhiliaoapp.musically',
        appLabel: 'TikTok',
        sessionLimitMin: 15,
        dailyLimitMin: 45,
      );
      await wbDao.logPause(
        triggerKind: PauseTriggerKind.appOverlay,
        sourcePackage: 'com.zhiliaoapp.musically',
        durationSec: 300,
        outcome: PauseOutcome.completed,
      );

      final jsonString = await BackupService(
        db: db,
        registry: registry,
      ).exportToJsonString();

      final freshDb = AppDatabase(NativeDatabase.memory());
      addTearDown(freshDb.close);
      final summary = await BackupService(
        db: freshDb,
        registry: registry,
      ).importFromJsonString(jsonString, mode: BackupImportMode.replace);

      expect(summary.modulesImported, 4);
      final restoredSettings = await WellbeingDao(
        freshDb,
      ).getOrCreateSettings();
      expect(restoredSettings.pauseIntervalMin, 20);
      expect(restoredSettings.pauseDurationSec, 20);
      expect(restoredSettings.nightModeStartMin, 22 * 60 + 30);

      final restoredApps = await WellbeingDao(freshDb).getMonitoredApps();
      expect(restoredApps, hasLength(1));
      expect(restoredApps.first.packageName, 'com.zhiliaoapp.musically');
      expect(restoredApps.first.sessionLimitMin, 15);

      final restoredLogs = await WellbeingDao(freshDb).getRecentLogs();
      expect(restoredLogs, hasLength(1));
      expect(restoredLogs.first.triggerKind, 'app_overlay');
    },
  );
}
