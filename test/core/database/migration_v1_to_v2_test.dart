import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/backup/backup_service.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/modules/app_module.dart';
import 'package:hub_de_apoio/core/modules/module_registry.dart';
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
    'migração Drift v1 -> v2 cria 5 novas tabelas e preserva dados v1',
    () async {
      // Monta um banco SQLite exatamente no schema v1 com dados reais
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
      PRAGMA user_version = 1;
    ''');

      raw.execute('''
      INSERT INTO app_settings (key, value_json, updated_at)
      VALUES ('onboarding_done', '{"done":true}', 1700000000000);
      INSERT INTO medications (id, created_at, updated_at, name, dosage_amount, dosage_unit)
      VALUES ('med-v1-1', 1700000000000, 1700000000000, 'Losartana', 50, 'mg');
    ''');

      // Abre com AppDatabase (schemaVersion = 2), disparando onUpgrade(1 -> 2)
      final db = AppDatabase(NativeDatabase.opened(raw));
      addTearDown(db.close);

      // 1) Dados da v1 preservados intactos
      final onboarding = await db.getSettingJson('onboarding_done');
      expect(onboarding?['done'], isTrue);
      final meds = await MedicationsDao(db).getActiveMedications();
      expect(meds, hasLength(1));
      expect(meds.first.name, 'Losartana');

      // 2) Novas tabelas da v2 operacionais
      final waterDao = WaterDao(db);
      await waterDao.ensureDefaults();
      await waterDao.logWater(volumeMl: 250);
      expect(await waterDao.getDayTotalMl(DateTime.now()), 250);

      final workoutsDao = WorkoutsDao(db);
      final planId = await workoutsDao.savePlan(
        name: 'Caminhada',
        modality: 'Caminhada',
        goalKind: WorkoutGoalKind.weeklyCount,
        weeklyTargetCount: 3,
        targetDurationMin: 30,
      );
      await workoutsDao.logWorkout(
        planId: planId,
        modality: 'Caminhada',
        durationMin: 30,
        effortRpe: 2,
      );
      expect(await workoutsDao.getActivePlans(), hasLength(1));
      expect(await workoutsDao.getRecentLogs(), hasLength(1));
    },
  );

  test(
    'BackupService exporta e restaura 3 módulos (Remédios, Água, Exercícios)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final registry = ModuleRegistry([
        const MedicationsModule(),
        const WaterModule(),
        const WorkoutsModule(),
      ]);
      await registry.seedInstalledModules(db);
      await registry.setModuleEnabled(db, moduleId: 'water', enabled: true);
      await registry.setModuleEnabled(db, moduleId: 'workouts', enabled: true);

      final medDao = MedicationsDao(db);
      await medDao.saveMedicationWithSchedule(
        name: 'Vitamina D',
        dosageAmount: 2000,
        dosageUnit: DosageUnit.other,
        instruction: MedicationInstruction.withFood,
        scheduleKind: MedicationScheduleKind.fixedTimes,
        timesJson: '["09:00"]',
        startDate: '2026-12-15',
      );

      final waterDao = WaterDao(db);
      await waterDao.ensureDefaults();
      await waterDao.saveSettings(
        dailyGoalMl: 2500,
        wakeTimeMin: 480,
        sleepTimeMin: 1320,
        reminderIntervalMin: 90,
        silenceWhenGoalMet: true,
      );
      await waterDao.logWater(volumeMl: 500);

      final workoutsDao = WorkoutsDao(db);
      final planId = await workoutsDao.savePlan(
        name: 'Corrida leve',
        modality: 'Corrida',
        goalKind: WorkoutGoalKind.weeklyCount,
        weeklyTargetCount: 4,
        targetDurationMin: 25,
      );
      await workoutsDao.logWorkout(
        planId: planId,
        modality: 'Corrida',
        durationMin: 25,
        effortRpe: 4,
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

      expect(summary.modulesImported, 3);
      expect(
        await MedicationsDao(freshDb).getActiveMedications(),
        hasLength(1),
      );
      expect((await WaterDao(freshDb).getOrCreateSettings()).dailyGoalMl, 2500);
      expect(await WaterDao(freshDb).getDayTotalMl(DateTime.now()), 500);
      expect(await WorkoutsDao(freshDb).getActivePlans(), hasLength(1));
      expect(await WorkoutsDao(freshDb).getRecentLogs(), hasLength(1));
    },
  );
}
