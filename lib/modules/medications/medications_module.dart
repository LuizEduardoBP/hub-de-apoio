import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/modules/app_module.dart';
import '../../core/notifications/notification_channels.dart';
import '../../core/providers/core_providers.dart';
import 'data/medications_dao.dart';
import 'domain/medication_models.dart';
import 'medications_providers.dart';
import 'presentation/medical_report_screen.dart';
import 'presentation/medication_detail_screen.dart';
import 'presentation/medication_form_screen.dart';
import 'presentation/medications_list_screen.dart';
import 'presentation/medications_today_card.dart';

/// Callback opcional para agendar snooze em background/foreground.
typedef SnoozeScheduler =
    Future<void> Function({
      required String medicationId,
      required String title,
      required String body,
      required Map<String, Object?> payload,
    });

/// Implementação plugável do Módulo **Remédios** (Fase 1).
class MedicationsModule implements AppModule {
  final SnoozeScheduler? onSnoozeRequested;

  const MedicationsModule({this.onSnoozeRequested});

  static const String moduleId = 'medications';

  @override
  String get id => moduleId;

  @override
  String get name => 'Remédios';

  @override
  String get shortDescription =>
      'Controle completo de doses, 5 tipos de agenda, estoque com alerta e relatório médico.';

  @override
  IconData get icon => Icons.medication_outlined;

  @override
  Color get accentColor => const Color(0xFF3E7C67);

  @override
  ModuleCategory get category => ModuleCategory.health;

  @override
  bool get defaultEnabled => true;

  @override
  int get defaultSortOrder => 10;

  @override
  List<RouteBase> buildRoutes() {
    return [
      GoRoute(
        path: '/m/medications',
        builder: (context, state) => const MedicationsListScreen(),
      ),
      GoRoute(
        path: '/m/medications/new',
        builder: (context, state) => const MedicationFormScreen(),
      ),
      GoRoute(
        path: '/m/medications/edit/:id',
        builder: (context, state) =>
            MedicationFormScreen(medicationId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/m/medications/item/:id',
        builder: (context, state) =>
            MedicationDetailScreen(medicationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/m/medications/report',
        builder: (context, state) => const MedicalReportScreen(),
      ),
    ];
  }

  @override
  Widget? buildTodaySummaryCard(BuildContext context, WidgetRef ref) {
    return const MedicationsTodayCard();
  }

  @override
  Stream<List<TimelineItem>> watchTodayItems(Ref ref, DateTime day) {
    final dao = MedicationsDao(ref.watch(appDatabaseProvider));
    return dao.watchDaySnapshot(day).map((snapshot) {
      final items = <TimelineItem>[];

      for (final occ in snapshot.occurrences) {
        final med = occ.medication;
        final sched = occ.schedule;
        final log = snapshot.findLogFor(occ);
        final unit = DosageUnit.fromCode(med.dosageUnit).label;
        final inst = MedicationInstruction.fromCode(med.instruction).label;

        final TimelineItemStatus status;
        if (log != null && log.status == DoseLogStatus.taken.code) {
          final at = log.takenAt != null
              ? DateTime.fromMillisecondsSinceEpoch(log.takenAt!).toLocal()
              : occ.scheduledAt;
          status = TimelineDone(at);
        } else if (log != null && log.status == DoseLogStatus.skipped.code) {
          status = const TimelineSkipped();
        } else {
          status = const TimelinePending();
        }

        items.add(
          TimelineItem(
            id: 'medications:${sched.id}:${occ.scheduledAt.toUtc().millisecondsSinceEpoch}',
            moduleId: moduleId,
            scheduledAt: occ.scheduledAt,
            title: med.name,
            subtitle: '${formatAmount(med.dosageAmount)} $unit · $inst',
            status: status,
            deepLinkRoute: '/m/medications/item/${med.id}',
            primaryActionLabel: 'Tomei',
            onPrimaryAction: (widgetRef) async {
              final d = widgetRef.read(medicationsDaoProvider);
              final res = await d.recordDose(
                medicationId: med.id,
                scheduleId: sched.id,
                scheduledAt: occ.scheduledAt,
                status: DoseLogStatus.taken,
                doseQuantity: sched.doseQuantity,
              );
              if (res.crossedLowStockThreshold) {
                await widgetRef
                    .read(notificationEngineProvider)
                    .showContextualAlert(
                      moduleId: moduleId,
                      entityId: med.id,
                      title: 'Estoque baixo: ${med.name}',
                      body:
                          'Restam ${formatAmount(res.remainingStock ?? 0)} unidades.',
                      deepLinkRoute: '/m/medications/item/${med.id}',
                    );
              }
            },
            onUndoAction: log != null
                ? (widgetRef) =>
                      widgetRef.read(medicationsDaoProvider).undoDoseLog(log.id)
                : null,
          ),
        );
      }

      // Medicamentos "se necessário" aparecem como item sem horário fixo.
      for (final entry in snapshot.medications) {
        final hasAsNeeded = entry.schedules.any(
          (s) => s.scheduleKind == MedicationScheduleKind.asNeeded.code,
        );
        if (!hasAsNeeded) continue;
        final med = entry.medication;
        final unit = DosageUnit.fromCode(med.dosageUnit).label;
        items.add(
          TimelineItem(
            id: 'medications:as_needed:${med.id}',
            moduleId: moduleId,
            scheduledAt: null,
            title: med.name,
            subtitle: '${formatAmount(med.dosageAmount)} $unit · Se necessário',
            status: const TimelinePending(),
            deepLinkRoute: '/m/medications/item/${med.id}',
            primaryActionLabel: 'Registrar',
            onPrimaryAction: (widgetRef) async {
              await widgetRef
                  .read(medicationsDaoProvider)
                  .recordDose(
                    medicationId: med.id,
                    status: DoseLogStatus.taken,
                  );
            },
          ),
        );
      }

      return items;
    });
  }

  @override
  Future<List<NotificationIntent>> buildUpcomingNotifications(
    Ref ref, {
    required DateTime from,
    required DateTime to,
  }) async {
    final dao = MedicationsDao(ref.read(appDatabaseProvider));
    final occurrences = await dao.getPendingOccurrences(from: from, to: to);

    return [
      for (final occ in occurrences)
        NotificationIntent(
          moduleId: moduleId,
          entityId: occ.medication.id,
          occurrenceKey: occ.occurrenceKey,
          profile:
              occ.schedule.notificationProfile ==
                  NotificationProfile.gentle.name
              ? NotificationProfile.gentle
              : NotificationProfile.critical,
          scheduledFor: occ.scheduledAt,
          title: 'Hora do remédio: ${occ.medication.name}',
          body:
              '${formatAmount(occ.medication.dosageAmount)} '
              '${DosageUnit.fromCode(occ.medication.dosageUnit).label} · '
              '${MedicationInstruction.fromCode(occ.medication.instruction).label}',
          deepLinkRoute: '/m/medications/item/${occ.medication.id}',
          actionIds: const [
            NotificationChannels.actionConfirm,
            NotificationChannels.actionSnooze15m,
            NotificationChannels.actionSkip,
          ],
          payload: {
            'medicationId': occ.medication.id,
            'scheduleId': occ.schedule.id,
            'doseQuantity': occ.schedule.doseQuantity,
            'medicationName': occ.medication.name,
          },
        ),
    ];
  }

  @override
  Future<void> handleNotificationAction(
    AppDatabase db, {
    required String actionId,
    required Map<String, Object?> payload,
  }) async {
    final medicationId = payload['medicationId'] as String?;
    if (medicationId == null) return;

    final scheduleId = payload['scheduleId'] as String?;
    final scheduledAtMs = (payload['scheduledAtMs'] as num?)?.toInt();
    final scheduledAt = scheduledAtMs != null
        ? DateTime.fromMillisecondsSinceEpoch(
            scheduledAtMs,
            isUtc: true,
          ).toLocal()
        : null;
    final doseQuantity = (payload['doseQuantity'] as num?)?.toDouble() ?? 1.0;

    final dao = MedicationsDao(db);

    switch (actionId) {
      case NotificationChannels.actionConfirm:
        await dao.recordDose(
          medicationId: medicationId,
          scheduleId: scheduleId,
          scheduledAt: scheduledAt,
          takenAt: DateTime.now(),
          status: DoseLogStatus.taken,
          doseQuantity: doseQuantity,
        );
      case NotificationChannels.actionSkip:
        await dao.recordDose(
          medicationId: medicationId,
          scheduleId: scheduleId,
          scheduledAt: scheduledAt,
          status: DoseLogStatus.skipped,
          doseQuantity: doseQuantity,
        );
      case NotificationChannels.actionSnooze15m:
        await dao.recordDose(
          medicationId: medicationId,
          scheduleId: scheduleId,
          scheduledAt: scheduledAt,
          status: DoseLogStatus.snoozed,
          doseQuantity: doseQuantity,
        );
        if (onSnoozeRequested != null) {
          final name = (payload['medicationName'] as String?) ?? 'Medicamento';
          await onSnoozeRequested!(
            medicationId: medicationId,
            title: 'Lembrete adiado: $name',
            body: 'Passaram 15 min — hora de tomar sua dose.',
            payload: payload,
          );
        }
    }
  }

  @override
  Future<Map<String, Object?>> exportData(AppDatabase db) {
    return MedicationsDao(db).exportModuleData();
  }

  @override
  Future<void> importData(
    AppDatabase db,
    Map<String, Object?> data, {
    required BackupImportMode mode,
  }) {
    return MedicationsDao(db).importModuleData(data, mode: mode);
  }

  @override
  Future<void> onModuleDisabled() async {}
}
