import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/backup/backup_service.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/modules/app_module.dart';
import 'package:hub_de_apoio/core/modules/module_registry.dart';
import 'package:hub_de_apoio/modules/medications/data/medications_dao.dart';
import 'package:hub_de_apoio/modules/medications/domain/medication_models.dart';
import 'package:hub_de_apoio/modules/medications/medications_module.dart';

void main() {
  late AppDatabase db;
  late ModuleRegistry registry;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    registry = ModuleRegistry([const MedicationsModule()]);
    await registry.seedInstalledModules(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('seedInstalledModules habilita Remédios por padrão', () async {
    final enabled = await registry.getEnabledModules(db);
    expect(enabled.map((m) => m.id), ['medications']);
  });

  test(
    'desativar módulo oculta da lista ativa mas preserva histórico',
    () async {
      final dao = MedicationsDao(db);
      final medId = await dao.saveMedicationWithSchedule(
        name: 'Losartana',
        dosageAmount: 50,
        dosageUnit: DosageUnit.mg,
        instruction: MedicationInstruction.free,
        scheduleKind: MedicationScheduleKind.fixedTimes,
        timesJson: '["08:00"]',
        startDate: '2026-12-15',
      );
      await dao.recordDose(medicationId: medId, status: DoseLogStatus.taken);

      await registry.setModuleEnabled(
        db,
        moduleId: 'medications',
        enabled: false,
      );
      expect(await registry.getEnabledModules(db), isEmpty);

      // Dados continuam intactos no banco
      final meds = await dao.getActiveMedications();
      expect(meds, hasLength(1));
      expect(meds.first.name, 'Losartana');

      // Reativar traz tudo de volta
      await registry.setModuleEnabled(
        db,
        moduleId: 'medications',
        enabled: true,
      );
      expect((await registry.getEnabledModules(db)).map((m) => m.id), [
        'medications',
      ]);
    },
  );

  test(
    'BackupService exporta e restaura 100% dos dados em banco limpo',
    () async {
      final dao = MedicationsDao(db);
      await db.putSettingJson('onboarding_done', {'done': true});
      final medId = await dao.saveMedicationWithSchedule(
        name: 'Vitamina D',
        dosageAmount: 2000,
        dosageUnit: DosageUnit.other,
        instruction: MedicationInstruction.withFood,
        stockEnabled: true,
        stockQuantity: 15,
        stockLowThreshold: 5,
        scheduleKind: MedicationScheduleKind.fixedTimes,
        timesJson: '["09:00"]',
        startDate: '2026-12-15',
      );
      await dao.recordDose(medicationId: medId, status: DoseLogStatus.taken);

      final backupService = BackupService(db: db, registry: registry);
      final jsonString = await backupService.exportToJsonString();

      // Instala em um banco totalmente limpo
      final freshDb = AppDatabase(NativeDatabase.memory());
      addTearDown(freshDb.close);
      final freshBackup = BackupService(db: freshDb, registry: registry);

      final summary = await freshBackup.importFromJsonString(
        jsonString,
        mode: BackupImportMode.replace,
      );
      expect(summary.modulesImported, 1);

      final freshDao = MedicationsDao(freshDb);
      final restoredMeds = await freshDao.getActiveMedications();
      expect(restoredMeds, hasLength(1));
      expect(restoredMeds.first.name, 'Vitamina D');
      expect(restoredMeds.first.stockQuantity, 14);

      final onboarding = await freshDb.getSettingJson('onboarding_done');
      expect(onboarding?['done'], isTrue);
    },
  );
}
