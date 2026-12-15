import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/notifications/notification_channels.dart';
import 'package:hub_de_apoio/modules/medications/data/medications_dao.dart';
import 'package:hub_de_apoio/modules/medications/domain/medical_report_generator.dart';
import 'package:hub_de_apoio/modules/medications/domain/medication_models.dart';
import 'package:hub_de_apoio/modules/medications/domain/schedule_calculator.dart';
import 'package:hub_de_apoio/modules/medications/medications_module.dart';

void main() {
  late AppDatabase db;
  late MedicationsDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = MedicationsDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('5 Agendas do Módulo Remédios', () {
    test(
      '1. fixed_times gera ocorrências diárias nos horários configurados',
      () async {
        final medId = await dao.saveMedicationWithSchedule(
          name: 'Losartana',
          dosageAmount: 50,
          dosageUnit: DosageUnit.mg,
          instruction: MedicationInstruction.free,
          scheduleKind: MedicationScheduleKind.fixedTimes,
          timesJson: '["08:00","20:00"]',
          startDate: '2026-12-15',
        );
        final bundle = (await dao.getMedicationWithSchedules(medId))!;

        final occs = MedicationScheduleCalculator.generateOccurrences(
          medication: bundle.medication,
          schedule: bundle.schedules.first,
          from: DateTime(2026, 12, 15, 0, 0),
          to: DateTime(2026, 12, 16, 23, 59),
        );
        expect(occs, hasLength(4));
        expect(occs.first.scheduledAt, DateTime(2026, 12, 15, 8, 0));
        expect(occs.last.scheduledAt, DateTime(2026, 12, 16, 20, 0));
      },
    );

    test('2. interval_hours calcula a partir da âncora lastTakenAt', () async {
      final medId = await dao.saveMedicationWithSchedule(
        name: 'Amoxicilina',
        dosageAmount: 500,
        dosageUnit: DosageUnit.mg,
        instruction: MedicationInstruction.withFood,
        scheduleKind: MedicationScheduleKind.intervalHours,
        timesJson: '["08:00"]',
        intervalHours: 8,
        startDate: '2026-12-15',
      );
      final bundle = (await dao.getMedicationWithSchedules(medId))!;

      final occs = MedicationScheduleCalculator.generateOccurrences(
        medication: bundle.medication,
        schedule: bundle.schedules.first,
        from: DateTime(2026, 12, 15, 9, 0),
        to: DateTime(2026, 12, 16, 10, 0),
        lastTakenAt: DateTime(2026, 12, 15, 9, 30),
      );
      expect(occs.map((o) => o.scheduledAt), [
        DateTime(2026, 12, 15, 17, 30),
        DateTime(2026, 12, 16, 1, 30),
        DateTime(2026, 12, 16, 9, 30),
      ]);
    });

    test('3. specific_weekdays dispara apenas nos dias marcados', () async {
      // 2026-12-14 = Segunda, 2026-12-16 = Quarta, 2026-12-18 = Sexta
      final mask = WeekdayMask.fromWeekdays([
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      ]);
      final medId = await dao.saveMedicationWithSchedule(
        name: 'Vitamina B12',
        dosageAmount: 1,
        dosageUnit: DosageUnit.capsule,
        instruction: MedicationInstruction.free,
        scheduleKind: MedicationScheduleKind.specificWeekdays,
        timesJson: '["09:00"]',
        weekdaysMask: mask,
        startDate: '2026-12-14',
      );
      final bundle = (await dao.getMedicationWithSchedules(medId))!;

      final occs = MedicationScheduleCalculator.generateOccurrences(
        medication: bundle.medication,
        schedule: bundle.schedules.first,
        from: DateTime(2026, 12, 14, 0, 0),
        to: DateTime(2026, 12, 20, 23, 59),
      );
      expect(occs, hasLength(3));
      expect(occs.map((o) => o.scheduledAt.weekday), [
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      ]);
    });

    test('4. temp_cycle_days encerra automaticamente após N dias', () async {
      final medId = await dao.saveMedicationWithSchedule(
        name: 'Azitromicina',
        dosageAmount: 500,
        dosageUnit: DosageUnit.mg,
        instruction: MedicationInstruction.free,
        scheduleKind: MedicationScheduleKind.tempCycleDays,
        timesJson: '["12:00"]',
        startDate: '2026-12-15',
        cycleDays: 3,
      );
      final bundle = (await dao.getMedicationWithSchedules(medId))!;

      final occs = MedicationScheduleCalculator.generateOccurrences(
        medication: bundle.medication,
        schedule: bundle.schedules.first,
        from: DateTime(2026, 12, 15, 0, 0),
        to: DateTime(2026, 12, 25, 23, 59),
      );
      // 15, 16 e 17 de dezembro (3 dias exatos)
      expect(occs, hasLength(3));
      expect(occs.last.scheduledAt, DateTime(2026, 12, 17, 12, 0));
    });

    test('5. as_needed não gera ocorrências automáticas', () async {
      final medId = await dao.saveMedicationWithSchedule(
        name: 'Dipirona',
        dosageAmount: 500,
        dosageUnit: DosageUnit.mg,
        instruction: MedicationInstruction.free,
        scheduleKind: MedicationScheduleKind.asNeeded,
        timesJson: '[]',
        startDate: '2026-12-15',
      );
      final bundle = (await dao.getMedicationWithSchedules(medId))!;

      final occs = MedicationScheduleCalculator.generateOccurrences(
        medication: bundle.medication,
        schedule: bundle.schedules.first,
        from: DateTime(2026, 12, 15, 0, 0),
        to: DateTime(2026, 12, 22, 23, 59),
      );
      expect(occs, isEmpty);
    });
  });

  group('Estoque atômico, alerta único e Desfazer', () {
    test(
      'decrementa estoque, dispara alerta único e restaura ao desfazer',
      () async {
        final medId = await dao.saveMedicationWithSchedule(
          name: 'Omeprazol',
          dosageAmount: 20,
          dosageUnit: DosageUnit.capsule,
          instruction: MedicationInstruction.fasting,
          stockEnabled: true,
          stockQuantity: 3,
          stockLowThreshold: 2,
          scheduleKind: MedicationScheduleKind.fixedTimes,
          timesJson: '["07:00"]',
          startDate: '2026-12-15',
        );

        // 3 -> 2: cruza limite (<= 2) e dispara alerta pela 1ª vez
        final r1 = await dao.recordDose(
          medicationId: medId,
          status: DoseLogStatus.taken,
          doseQuantity: 1,
        );
        expect(r1.remainingStock, 2);
        expect(r1.crossedLowStockThreshold, isTrue);

        // 2 -> 1: já alertado, não repete spam
        final r2 = await dao.recordDose(
          medicationId: medId,
          status: DoseLogStatus.taken,
          doseQuantity: 1,
        );
        expect(r2.remainingStock, 1);
        expect(r2.crossedLowStockThreshold, isFalse);

        // Desfazer r2 devolve 1 unidade (1 -> 2)
        await dao.undoDoseLog(r2.logId);
        final afterUndo = (await dao.getMedicationById(medId))!;
        expect(afterUndo.stockQuantity, 2);

        // Reposição acima do limite reseta flag de alerta
        await dao.updateStock(medId, 10);
        final restocked = (await dao.getMedicationById(medId))!;
        expect(restocked.stockQuantity, 10);
        expect(restocked.stockAlertSent, isFalse);
      },
    );
  });

  group('Ações na notificação (Tomei / Adiar 15m / Pular) e Relatório', () {
    test(
      'handleNotificationAction grava taken, snoozed e skipped corretamente',
      () async {
        var snoozeCalled = false;
        final module = MedicationsModule(
          onSnoozeRequested:
              ({
                required medicationId,
                required title,
                required body,
                required payload,
              }) async {
                snoozeCalled = true;
              },
        );

        final medId = await dao.saveMedicationWithSchedule(
          name: 'Metformina',
          dosageAmount: 850,
          dosageUnit: DosageUnit.mg,
          instruction: MedicationInstruction.withFood,
          stockEnabled: true,
          stockQuantity: 10,
          stockLowThreshold: 2,
          scheduleKind: MedicationScheduleKind.fixedTimes,
          timesJson: '["08:00","12:00","20:00"]',
          startDate: '2026-12-15',
        );
        final sched = (await dao.getSchedulesForMedication(medId)).first;

        // 1) Tomei
        await module.handleNotificationAction(
          db,
          actionId: NotificationChannels.actionConfirm,
          payload: {
            'medicationId': medId,
            'scheduleId': sched.id,
            'scheduledAtMs': DateTime(
              2026,
              12,
              15,
              8,
              0,
            ).toUtc().millisecondsSinceEpoch,
            'doseQuantity': 1.0,
            'medicationName': 'Metformina',
          },
        );
        expect((await dao.getMedicationById(medId))!.stockQuantity, 9);

        // 2) Adiar 15m
        await module.handleNotificationAction(
          db,
          actionId: NotificationChannels.actionSnooze15m,
          payload: {
            'medicationId': medId,
            'scheduleId': sched.id,
            'scheduledAtMs': DateTime(
              2026,
              12,
              15,
              12,
              0,
            ).toUtc().millisecondsSinceEpoch,
            'doseQuantity': 1.0,
            'medicationName': 'Metformina',
          },
        );
        expect(snoozeCalled, isTrue);

        // 3) Pular
        await module.handleNotificationAction(
          db,
          actionId: NotificationChannels.actionSkip,
          payload: {
            'medicationId': medId,
            'scheduleId': sched.id,
            'scheduledAtMs': DateTime(
              2026,
              12,
              15,
              20,
              0,
            ).toUtc().millisecondsSinceEpoch,
            'doseQuantity': 1.0,
            'medicationName': 'Metformina',
          },
        );

        final logs = await dao.getLogsInRange(
          from: DateTime(2026, 12, 15, 0, 0),
          to: DateTime(2026, 12, 15, 23, 59),
        );
        expect(logs, hasLength(3));
        expect(logs.map((l) => l.status).toSet(), {
          'taken',
          'snoozed',
          'skipped',
        });

        final report = MedicalReportGenerator.generateTextReport(
          medications: [(await dao.getMedicationById(medId))!],
          schedules: [sched],
          logs: logs,
          from: DateTime(2026, 12, 1),
          to: DateTime(2026, 12, 15),
        );
        expect(report, contains('Metformina'));
        expect(report, contains('850 mg'));
        expect(report, contains('Adesão no período: 50%'));
      },
    );
  });
}
