import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import 'medication_models.dart';
import 'schedule_calculator.dart';

/// Gera um relatório legível e estruturado de medicamentos para consulta médica.
abstract final class MedicalReportGenerator {
  static String generateTextReport({
    required List<Medication> medications,
    required List<MedicationSchedule> schedules,
    required List<MedicationDosesLogData> logs,
    required DateTime from,
    required DateTime to,
  }) {
    final dateFmt = DateFormat('dd/MM/yyyy');
    final dateTimeFmt = DateFormat('dd/MM/yyyy HH:mm');
    final buf = StringBuffer()
      ..writeln('HUB DE APOIO — RELATÓRIO DE MEDICAMENTOS')
      ..writeln('Período: ${dateFmt.format(from)} a ${dateFmt.format(to)}')
      ..writeln('Gerado em: ${dateTimeFmt.format(DateTime.now())}')
      ..writeln('=' * 48)
      ..writeln();

    if (medications.isEmpty) {
      buf.writeln('Nenhum medicamento cadastrado no período.');
      return buf.toString();
    }

    for (final med in medications) {
      final unit = DosageUnit.fromCode(med.dosageUnit).label;
      final instruction = MedicationInstruction.fromCode(med.instruction).label;
      final medSchedules = schedules
          .where((s) => s.medicationId == med.id)
          .toList();
      final medLogs = logs.where((l) => l.medicationId == med.id).toList()
        ..sort((a, b) {
          final aTs = a.takenAt ?? a.scheduledAt ?? a.createdAt;
          final bTs = b.takenAt ?? b.scheduledAt ?? b.createdAt;
          return bTs.compareTo(aTs);
        });

      final takenCount = medLogs
          .where((l) => l.status == DoseLogStatus.taken.code)
          .length;
      final skippedCount = medLogs
          .where((l) => l.status == DoseLogStatus.skipped.code)
          .length;
      final decided = takenCount + skippedCount;
      final adherencePct = decided > 0
          ? ((takenCount / decided) * 100).round()
          : null;

      buf
        ..writeln('${med.name} — ${formatAmount(med.dosageAmount)} $unit')
        ..writeln('  Instrução: $instruction');

      if (med.notes != null && med.notes!.trim().isNotEmpty) {
        buf.writeln('  Observações: ${med.notes!.trim()}');
      }

      if (medSchedules.isNotEmpty) {
        for (final sched in medSchedules) {
          buf.writeln('  Agenda: ${_describeSchedule(sched)}');
        }
      }

      if (med.stockEnabled) {
        buf.writeln(
          '  Estoque atual: ${formatAmount(med.stockQuantity)} '
          '(alerta <= ${formatAmount(med.stockLowThreshold)})',
        );
      }

      if (adherencePct != null) {
        buf.writeln(
          '  Adesão no período: $adherencePct% '
          '($takenCount tomadas, $skippedCount puladas)',
        );
      } else {
        buf.writeln('  Registros no período: $takenCount tomadas');
      }

      if (medLogs.isNotEmpty) {
        buf.writeln('  Histórico recente:');
        for (final log in medLogs.take(30)) {
          final status = DoseLogStatus.fromCode(log.status).label;
          final actual = log.takenAt != null
              ? dateTimeFmt.format(
                  DateTime.fromMillisecondsSinceEpoch(log.takenAt!).toLocal(),
                )
              : '—';
          final scheduled = log.scheduledAt != null
              ? dateTimeFmt.format(
                  DateTime.fromMillisecondsSinceEpoch(
                    log.scheduledAt!,
                  ).toLocal(),
                )
              : 'Se necessário';
          buf.writeln('    • [$status] Real: $actual (Previsto: $scheduled)');
        }
      }

      buf.writeln();
    }

    return buf.toString();
  }

  static String _describeSchedule(MedicationSchedule s) {
    final kind = MedicationScheduleKind.fromCode(s.scheduleKind);
    final times = MedicationScheduleCalculator.parseTimes(s.timesJson)
        .map(
          (t) =>
              '${t.$1.toString().padLeft(2, '0')}:${t.$2.toString().padLeft(2, '0')}',
        )
        .join(', ');

    return switch (kind) {
      MedicationScheduleKind.fixedTimes => 'Horários fixos ($times)',
      MedicationScheduleKind.intervalHours =>
        'A cada ${s.intervalHours ?? 8} horas (início ${s.startDate})',
      MedicationScheduleKind.specificWeekdays =>
        '${WeekdayMask.describe(s.weekdaysMask ?? WeekdayMask.all)} às $times',
      MedicationScheduleKind.tempCycleDays =>
        'Ciclo de ${s.cycleDays ?? 7} dias a partir de ${s.startDate} ($times)',
      MedicationScheduleKind.asNeeded => 'Se necessário (avulso)',
    };
  }
}
