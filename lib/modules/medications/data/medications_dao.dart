import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/uuid_v7.dart';
import '../../../core/modules/app_module.dart';
import '../domain/medication_models.dart';
import '../domain/schedule_calculator.dart';

/// Resultado do registro de uma dose, informando se o estoque cruzou o alerta.
class RecordDoseResult {
  final String logId;
  final bool crossedLowStockThreshold;
  final double? remainingStock;

  const RecordDoseResult({
    required this.logId,
    required this.crossedLowStockThreshold,
    this.remainingStock,
  });
}

/// Agregado de um medicamento com suas agendas ativas.
class MedicationWithSchedules {
  final Medication medication;
  final List<MedicationSchedule> schedules;

  const MedicationWithSchedules({
    required this.medication,
    required this.schedules,
  });

  bool get isLowStock =>
      medication.stockEnabled &&
      medication.stockQuantity <= medication.stockLowThreshold;
}

/// Snapshot completo do dia para a tela Hoje e para o resumo do módulo.
class TodayMedicationsSnapshot {
  final List<MedicationWithSchedules> medications;
  final List<ScheduledDoseOccurrence> occurrences;
  final List<MedicationDosesLogData> dayLogs;

  const TodayMedicationsSnapshot({
    required this.medications,
    required this.occurrences,
    required this.dayLogs,
  });

  /// Procura um log correspondente a uma ocorrência agendada.
  MedicationDosesLogData? findLogFor(ScheduledDoseOccurrence occurrence) {
    final targetMs = occurrence.scheduledAt.toUtc().millisecondsSinceEpoch;
    for (final log in dayLogs) {
      if (log.scheduleId == occurrence.schedule.id &&
          log.scheduledAt == targetMs &&
          log.deletedAt == null) {
        return log;
      }
    }
    return null;
  }
}

/// Acesso a dados e transações atômicas do Módulo Remédios.
class MedicationsDao {
  final AppDatabase db;

  const MedicationsDao(this.db);

  // ---------------------------------------------------------------------------
  // Leituras e Streams
  // ---------------------------------------------------------------------------

  Future<List<Medication>> getActiveMedications() {
    return (db.select(db.medications)
          ..where((t) => t.deletedAt.isNull() & t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Stream<List<Medication>> watchActiveMedications() {
    return (db.select(db.medications)
          ..where((t) => t.deletedAt.isNull() & t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<Medication?> getMedicationById(String id) {
    return (db.select(
      db.medications,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<List<MedicationSchedule>> getSchedulesForMedication(
    String medicationId,
  ) {
    return (db.select(db.medicationSchedules)..where(
          (t) =>
              t.medicationId.equals(medicationId) &
              t.deletedAt.isNull() &
              t.active.equals(true),
        ))
        .get();
  }

  Future<List<MedicationWithSchedules>>
  getActiveMedicationsWithSchedules() async {
    final meds = await getActiveMedications();
    if (meds.isEmpty) return const [];
    final allSchedules = await (db.select(
      db.medicationSchedules,
    )..where((t) => t.deletedAt.isNull() & t.active.equals(true))).get();

    final byMed = <String, List<MedicationSchedule>>{};
    for (final s in allSchedules) {
      byMed.putIfAbsent(s.medicationId, () => []).add(s);
    }

    return [
      for (final med in meds)
        MedicationWithSchedules(
          medication: med,
          schedules: byMed[med.id] ?? const [],
        ),
    ];
  }

  Stream<List<MedicationWithSchedules>> watchActiveMedicationsWithSchedules() {
    return db
        .select(db.medications)
        .watch()
        .asyncMap((_) => getActiveMedicationsWithSchedules());
  }

  Future<MedicationWithSchedules?> getMedicationWithSchedules(String id) async {
    final med = await getMedicationById(id);
    if (med == null) return null;
    final schedules = await getSchedulesForMedication(id);
    return MedicationWithSchedules(medication: med, schedules: schedules);
  }

  Future<DateTime?> getLastTakenAtForSchedule(String scheduleId) async {
    final row =
        await (db.select(db.medicationDosesLog)
              ..where(
                (t) =>
                    t.scheduleId.equals(scheduleId) &
                    t.deletedAt.isNull() &
                    t.status.equals(DoseLogStatus.taken.code) &
                    t.takenAt.isNotNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.takenAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row?.takenAt == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(row!.takenAt!).toLocal();
  }

  Future<List<MedicationDosesLogData>> getLogsInRange({
    required DateTime from,
    required DateTime to,
    String? medicationId,
  }) {
    final fromMs = from.toUtc().millisecondsSinceEpoch;
    final toMs = to.toUtc().millisecondsSinceEpoch;

    final query = db.select(db.medicationDosesLog)
      ..where((t) {
        final inRange =
            (t.scheduledAt.isBiggerOrEqualValue(fromMs) &
                t.scheduledAt.isSmallerOrEqualValue(toMs)) |
            (t.takenAt.isBiggerOrEqualValue(fromMs) &
                t.takenAt.isSmallerOrEqualValue(toMs));
        var cond = t.deletedAt.isNull() & inRange;
        if (medicationId != null) {
          cond = cond & t.medicationId.equals(medicationId);
        }
        return cond;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.takenAt),
        (t) => OrderingTerm.desc(t.scheduledAt),
      ]);
    return query.get();
  }

  Stream<List<MedicationDosesLogData>> watchLogsForMedication(
    String medicationId, {
    int limit = 50,
  }) {
    return (db.select(db.medicationDosesLog)
          ..where(
            (t) => t.medicationId.equals(medicationId) & t.deletedAt.isNull(),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.takenAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ])
          ..limit(limit))
        .watch();
  }

  /// Calcula o snapshot completo de ocorrências e logs para [day].
  Future<TodayMedicationsSnapshot> loadDaySnapshot(DateTime day) async {
    final items = await getActiveMedicationsWithSchedules();
    final startOfDay = DateTime(day.year, day.month, day.day);
    final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    final dayLogs = await getLogsInRange(from: startOfDay, to: endOfDay);

    final occurrences = <ScheduledDoseOccurrence>[];
    for (final item in items) {
      for (final sched in item.schedules) {
        DateTime? lastTaken;
        if (sched.scheduleKind == MedicationScheduleKind.intervalHours.code) {
          lastTaken = await getLastTakenAtForSchedule(sched.id);
        }
        occurrences.addAll(
          MedicationScheduleCalculator.generateForDay(
            medication: item.medication,
            schedule: sched,
            day: day,
            lastTakenAt: lastTaken,
          ),
        );
      }
    }

    occurrences.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return TodayMedicationsSnapshot(
      medications: items,
      occurrences: occurrences,
      dayLogs: dayLogs,
    );
  }

  /// Stream reativa disparada sempre que medicamentos, agendas ou logs mudarem.
  Stream<TodayMedicationsSnapshot> watchDaySnapshot(DateTime day) {
    // Observa mudanças em qualquer uma das três tabelas via customSelect.
    return db
        .customSelect(
          'SELECT COUNT(*) AS c FROM medications '
          'UNION ALL SELECT COUNT(*) FROM medication_schedules '
          'UNION ALL SELECT COUNT(*) FROM medication_doses_log',
          readsFrom: {
            db.medications,
            db.medicationSchedules,
            db.medicationDosesLog,
          },
        )
        .watch()
        .asyncMap((_) => loadDaySnapshot(day));
  }

  /// Gera todas as ocorrências futuras em `[from, to]` filtrando as já registradas
  /// como `taken` ou `skipped`.
  Future<List<ScheduledDoseOccurrence>> getPendingOccurrences({
    required DateTime from,
    required DateTime to,
  }) async {
    final items = await getActiveMedicationsWithSchedules();
    final logs = await getLogsInRange(from: from, to: to);
    final settledKeys = <String>{};
    for (final log in logs) {
      if (log.scheduleId != null &&
          log.scheduledAt != null &&
          (log.status == DoseLogStatus.taken.code ||
              log.status == DoseLogStatus.skipped.code)) {
        settledKeys.add('${log.scheduleId}:${log.scheduledAt}');
      }
    }

    final result = <ScheduledDoseOccurrence>[];
    for (final item in items) {
      for (final sched in item.schedules) {
        DateTime? lastTaken;
        if (sched.scheduleKind == MedicationScheduleKind.intervalHours.code) {
          lastTaken = await getLastTakenAtForSchedule(sched.id);
        }
        final generated = MedicationScheduleCalculator.generateOccurrences(
          medication: item.medication,
          schedule: sched,
          from: from,
          to: to,
          lastTakenAt: lastTaken,
        );
        for (final occ in generated) {
          final ms = occ.scheduledAt.toUtc().millisecondsSinceEpoch;
          if (!settledKeys.contains('${sched.id}:$ms')) {
            result.add(occ);
          }
        }
      }
    }
    result.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return result;
  }

  // ---------------------------------------------------------------------------
  // Escritas e Transações Atômicas
  // ---------------------------------------------------------------------------

  /// Cria ou atualiza um medicamento junto com sua agenda principal em transação.
  Future<String> saveMedicationWithSchedule({
    String? medicationId,
    required String name,
    required double dosageAmount,
    required DosageUnit dosageUnit,
    required MedicationInstruction instruction,
    String? notes,
    String colorToken = 'sage',
    bool stockEnabled = false,
    double stockQuantity = 0,
    double stockLowThreshold = 0,
    required MedicationScheduleKind scheduleKind,
    required String timesJson,
    int? intervalHours,
    int? weekdaysMask,
    required String startDate,
    String? endDate,
    int? cycleDays,
    double doseQuantity = 1,
    NotificationProfile notificationProfile = NotificationProfile.critical,
  }) async {
    final now = nowUtcEpochMs();
    final medId = medicationId ?? generateUuidV7();

    await db.transaction(() async {
      final existingMed = await getMedicationById(medId);
      final resetAlert = !stockEnabled || stockQuantity > stockLowThreshold;

      if (existingMed == null) {
        await db
            .into(db.medications)
            .insert(
              MedicationsCompanion.insert(
                id: Value(medId),
                name: name.trim(),
                dosageAmount: dosageAmount,
                dosageUnit: dosageUnit.code,
                instruction: Value(instruction.code),
                notes: Value(
                  notes?.trim().isEmpty ?? true ? null : notes!.trim(),
                ),
                colorToken: Value(colorToken),
                stockEnabled: Value(stockEnabled),
                stockQuantity: Value(stockQuantity),
                stockLowThreshold: Value(stockLowThreshold),
                stockAlertSent: Value(
                  stockEnabled && stockQuantity <= stockLowThreshold,
                ),
                active: const Value(true),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        await (db.update(
          db.medications,
        )..where((t) => t.id.equals(medId))).write(
          MedicationsCompanion(
            name: Value(name.trim()),
            dosageAmount: Value(dosageAmount),
            dosageUnit: Value(dosageUnit.code),
            instruction: Value(instruction.code),
            notes: Value(notes?.trim().isEmpty ?? true ? null : notes!.trim()),
            colorToken: Value(colorToken),
            stockEnabled: Value(stockEnabled),
            stockQuantity: Value(stockQuantity),
            stockLowThreshold: Value(stockLowThreshold),
            stockAlertSent: resetAlert
                ? const Value(false)
                : Value(existingMed.stockAlertSent),
            updatedAt: Value(now),
          ),
        );
      }

      final existingSchedules = await getSchedulesForMedication(medId);
      if (existingSchedules.isEmpty) {
        await db
            .into(db.medicationSchedules)
            .insert(
              MedicationSchedulesCompanion.insert(
                id: Value(generateUuidV7()),
                medicationId: medId,
                scheduleKind: scheduleKind.code,
                timesJson: Value(timesJson),
                intervalHours: Value(intervalHours),
                weekdaysMask: Value(weekdaysMask),
                startDate: startDate,
                endDate: Value(endDate),
                cycleDays: Value(cycleDays),
                doseQuantity: Value(doseQuantity),
                notificationProfile: Value(notificationProfile.name),
                active: const Value(true),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        final primarySchedule = existingSchedules.first;
        await (db.update(
          db.medicationSchedules,
        )..where((t) => t.id.equals(primarySchedule.id))).write(
          MedicationSchedulesCompanion(
            scheduleKind: Value(scheduleKind.code),
            timesJson: Value(timesJson),
            intervalHours: Value(intervalHours),
            weekdaysMask: Value(weekdaysMask),
            startDate: Value(startDate),
            endDate: Value(endDate),
            cycleDays: Value(cycleDays),
            doseQuantity: Value(doseQuantity),
            notificationProfile: Value(notificationProfile.name),
            updatedAt: Value(now),
          ),
        );
      }
    });

    return medId;
  }

  /// Arquiva (soft delete) um medicamento e suas agendas preservando logs.
  Future<void> archiveMedication(String medicationId) async {
    final now = nowUtcEpochMs();
    await db.transaction(() async {
      await (db.update(
        db.medications,
      )..where((t) => t.id.equals(medicationId))).write(
        MedicationsCompanion(
          active: const Value(false),
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      await (db.update(
        db.medicationSchedules,
      )..where((t) => t.medicationId.equals(medicationId))).write(
        MedicationSchedulesCompanion(
          active: const Value(false),
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Atualiza o estoque de um medicamento (ex.: reposição) e limpa o flag de alerta
  /// caso volte a ficar acima do limite.
  Future<void> updateStock(String medicationId, double newQuantity) async {
    final now = nowUtcEpochMs();
    await db.transaction(() async {
      final med = await getMedicationById(medicationId);
      if (med == null) return;
      final qty = math.max(0.0, newQuantity);
      final alertSent = qty > med.stockLowThreshold
          ? false
          : med.stockAlertSent;
      await (db.update(
        db.medications,
      )..where((t) => t.id.equals(medicationId))).write(
        MedicationsCompanion(
          stockEnabled: const Value(true),
          stockQuantity: Value(qty),
          stockAlertSent: Value(alertSent),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Registra uma dose (`taken`, `skipped` ou `snoozed`) em transação atômica.
  ///
  /// Quando [status] é [DoseLogStatus.taken], decrementa o estoque com piso 0
  /// e sinaliza `crossedLowStockThreshold` uma única vez ao cruzar o limite.
  Future<RecordDoseResult> recordDose({
    required String medicationId,
    String? scheduleId,
    DateTime? scheduledAt,
    DateTime? takenAt,
    required DoseLogStatus status,
    double doseQuantity = 1,
    String? notes,
  }) async {
    final now = nowUtcEpochMs();
    final scheduledMs = scheduledAt?.toUtc().millisecondsSinceEpoch;
    final actualTakenMs = status == DoseLogStatus.taken
        ? (takenAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch
        : null;

    var logId = generateUuidV7();
    var crossedLowStock = false;
    double? remainingStock;

    await db.transaction(() async {
      MedicationDosesLogData? existing;
      if (scheduleId != null && scheduledMs != null) {
        existing =
            await (db.select(db.medicationDosesLog)..where(
                  (t) =>
                      t.scheduleId.equals(scheduleId) &
                      t.scheduledAt.equals(scheduledMs) &
                      t.deletedAt.isNull(),
                ))
                .getSingleOrNull();
      }

      final wasAlreadyTaken =
          existing != null && existing.status == DoseLogStatus.taken.code;

      if (existing != null) {
        logId = existing.id;
        await (db.update(
          db.medicationDosesLog,
        )..where((t) => t.id.equals(existing!.id))).write(
          MedicationDosesLogCompanion(
            takenAt: Value(actualTakenMs),
            status: Value(status.code),
            doseQuantity: Value(doseQuantity),
            notes: Value(notes),
            updatedAt: Value(now),
          ),
        );
      } else {
        await db
            .into(db.medicationDosesLog)
            .insert(
              MedicationDosesLogCompanion.insert(
                id: Value(logId),
                medicationId: medicationId,
                scheduleId: Value(scheduleId),
                scheduledAt: Value(scheduledMs),
                takenAt: Value(actualTakenMs),
                status: status.code,
                doseQuantity: Value(doseQuantity),
                notes: Value(notes),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      }

      // Decremento atômico de estoque apenas quando transita para 'taken'.
      if (status == DoseLogStatus.taken && !wasAlreadyTaken) {
        final med = await getMedicationById(medicationId);
        if (med != null && med.stockEnabled) {
          final nextQty = math.max(0.0, med.stockQuantity - doseQuantity);
          remainingStock = nextQty;
          final shouldAlert =
              nextQty <= med.stockLowThreshold && !med.stockAlertSent;
          crossedLowStock = shouldAlert;

          await (db.update(
            db.medications,
          )..where((t) => t.id.equals(medicationId))).write(
            MedicationsCompanion(
              stockQuantity: Value(nextQty),
              stockAlertSent: Value(shouldAlert ? true : med.stockAlertSent),
              updatedAt: Value(now),
            ),
          );
        }
      }
    });

    return RecordDoseResult(
      logId: logId,
      crossedLowStockThreshold: crossedLowStock,
      remainingStock: remainingStock,
    );
  }

  /// Desfaz um registro de dose (soft delete) e devolve o estoque se era `taken`.
  Future<void> undoDoseLog(String logId) async {
    final now = nowUtcEpochMs();
    await db.transaction(() async {
      final log =
          await (db.select(db.medicationDosesLog)
                ..where((t) => t.id.equals(logId) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (log == null) return;

      await (db.update(
        db.medicationDosesLog,
      )..where((t) => t.id.equals(logId))).write(
        MedicationDosesLogCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );

      if (log.status == DoseLogStatus.taken.code) {
        final med = await getMedicationById(log.medicationId);
        if (med != null && med.stockEnabled) {
          final restoredQty = med.stockQuantity + log.doseQuantity;
          await (db.update(
            db.medications,
          )..where((t) => t.id.equals(med.id))).write(
            MedicationsCompanion(
              stockQuantity: Value(restoredQty),
              stockAlertSent: Value(
                restoredQty > med.stockLowThreshold
                    ? false
                    : med.stockAlertSent,
              ),
              updatedAt: Value(now),
            ),
          );
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Backup / Restore JSON do Módulo
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>> exportModuleData() async {
    final meds = await db.select(db.medications).get();
    final scheds = await db.select(db.medicationSchedules).get();
    final logs = await db.select(db.medicationDosesLog).get();

    return {
      'medications': [
        for (final m in meds)
          {
            'id': m.id,
            'name': m.name,
            'dosageAmount': m.dosageAmount,
            'dosageUnit': m.dosageUnit,
            'instruction': m.instruction,
            'notes': m.notes,
            'colorToken': m.colorToken,
            'stockEnabled': m.stockEnabled,
            'stockQuantity': m.stockQuantity,
            'stockLowThreshold': m.stockLowThreshold,
            'stockAlertSent': m.stockAlertSent,
            'active': m.active,
            'createdAt': m.createdAt,
            'updatedAt': m.updatedAt,
            'deletedAt': m.deletedAt,
          },
      ],
      'schedules': [
        for (final s in scheds)
          {
            'id': s.id,
            'medicationId': s.medicationId,
            'scheduleKind': s.scheduleKind,
            'timesJson': s.timesJson,
            'intervalHours': s.intervalHours,
            'weekdaysMask': s.weekdaysMask,
            'startDate': s.startDate,
            'endDate': s.endDate,
            'cycleDays': s.cycleDays,
            'doseQuantity': s.doseQuantity,
            'notificationProfile': s.notificationProfile,
            'active': s.active,
            'createdAt': s.createdAt,
            'updatedAt': s.updatedAt,
            'deletedAt': s.deletedAt,
          },
      ],
      'dosesLog': [
        for (final l in logs)
          {
            'id': l.id,
            'medicationId': l.medicationId,
            'scheduleId': l.scheduleId,
            'scheduledAt': l.scheduledAt,
            'takenAt': l.takenAt,
            'status': l.status,
            'doseQuantity': l.doseQuantity,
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
      await db.delete(db.medicationDosesLog).go();
      await db.delete(db.medicationSchedules).go();
      await db.delete(db.medications).go();
    }

    final medsRaw = (data['medications'] as List?) ?? const [];
    final schedsRaw = (data['schedules'] as List?) ?? const [];
    final logsRaw = (data['dosesLog'] as List?) ?? const [];

    for (final item in medsRaw) {
      if (item is! Map) continue;
      final m = item.map((k, v) => MapEntry(k.toString(), v));
      final id = m['id'] as String?;
      if (id == null) continue;

      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.medications,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) {
          continue;
        }
      }

      await db
          .into(db.medications)
          .insertOnConflictUpdate(
            MedicationsCompanion.insert(
              id: Value(id),
              name: (m['name'] as String?) ?? 'Medicamento',
              dosageAmount: (m['dosageAmount'] as num?)?.toDouble() ?? 1,
              dosageUnit: (m['dosageUnit'] as String?) ?? 'other',
              instruction: Value((m['instruction'] as String?) ?? 'free'),
              notes: Value(m['notes'] as String?),
              colorToken: Value((m['colorToken'] as String?) ?? 'sage'),
              stockEnabled: Value((m['stockEnabled'] as bool?) ?? false),
              stockQuantity: Value(
                (m['stockQuantity'] as num?)?.toDouble() ?? 0,
              ),
              stockLowThreshold: Value(
                (m['stockLowThreshold'] as num?)?.toDouble() ?? 0,
              ),
              stockAlertSent: Value((m['stockAlertSent'] as bool?) ?? false),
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

    for (final item in schedsRaw) {
      if (item is! Map) continue;
      final s = item.map((k, v) => MapEntry(k.toString(), v));
      final id = s['id'] as String?;
      final medId = s['medicationId'] as String?;
      if (id == null || medId == null) continue;

      final incomingUpdated = (s['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.medicationSchedules,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) {
          continue;
        }
      }

      await db
          .into(db.medicationSchedules)
          .insertOnConflictUpdate(
            MedicationSchedulesCompanion.insert(
              id: Value(id),
              medicationId: medId,
              scheduleKind: (s['scheduleKind'] as String?) ?? 'fixed_times',
              timesJson: Value((s['timesJson'] as String?) ?? '[]'),
              intervalHours: Value((s['intervalHours'] as num?)?.toInt()),
              weekdaysMask: Value((s['weekdaysMask'] as num?)?.toInt()),
              startDate:
                  (s['startDate'] as String?) ?? formatIsoDate(DateTime.now()),
              endDate: Value(s['endDate'] as String?),
              cycleDays: Value((s['cycleDays'] as num?)?.toInt()),
              doseQuantity: Value((s['doseQuantity'] as num?)?.toDouble() ?? 1),
              notificationProfile: Value(
                (s['notificationProfile'] as String?) ?? 'critical',
              ),
              active: Value((s['active'] as bool?) ?? true),
              createdAt: Value(
                (s['createdAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              ),
              updatedAt: Value(
                incomingUpdated == 0 ? nowUtcEpochMs() : incomingUpdated,
              ),
              deletedAt: Value((s['deletedAt'] as num?)?.toInt()),
            ),
          );
    }

    for (final item in logsRaw) {
      if (item is! Map) continue;
      final l = item.map((k, v) => MapEntry(k.toString(), v));
      final id = l['id'] as String?;
      final medId = l['medicationId'] as String?;
      if (id == null || medId == null) continue;

      final incomingUpdated = (l['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.medicationDosesLog,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) {
          continue;
        }
      }

      await db
          .into(db.medicationDosesLog)
          .insertOnConflictUpdate(
            MedicationDosesLogCompanion.insert(
              id: Value(id),
              medicationId: medId,
              scheduleId: Value(l['scheduleId'] as String?),
              scheduledAt: Value((l['scheduledAt'] as num?)?.toInt()),
              takenAt: Value((l['takenAt'] as num?)?.toInt()),
              status: (l['status'] as String?) ?? 'taken',
              doseQuantity: Value((l['doseQuantity'] as num?)?.toDouble() ?? 1),
              notes: Value(l['notes'] as String?),
              createdAt: Value(
                (l['createdAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              ),
              updatedAt: Value(
                incomingUpdated == 0 ? nowUtcEpochMs() : incomingUpdated,
              ),
              deletedAt: Value((l['deletedAt'] as num?)?.toInt()),
            ),
          );
    }
  }
}
