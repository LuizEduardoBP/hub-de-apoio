import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/medication_models.dart';
import '../medications_providers.dart';

/// Tela de detalhes de um medicamento com estoque e histórico real de doses.
class MedicationDetailScreen extends ConsumerWidget {
  final String medicationId;

  const MedicationDetailScreen({super.key, required this.medicationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsWithSchedulesProvider);
    final dao = ref.watch(medicationsDaoProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return medsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Remédio')),
        body: const Center(child: Text('Erro ao carregar medicamento.')),
      ),
      data: (list) {
        final item = list
            .where((e) => e.medication.id == medicationId)
            .firstOrNull;
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Remédio')),
            body: const Center(child: Text('Medicamento não encontrado.')),
          );
        }

        final med = item.medication;
        final unit = DosageUnit.fromCode(med.dosageUnit).label;
        final instruction = MedicationInstruction.fromCode(
          med.instruction,
        ).label;

        return Scaffold(
          appBar: AppBar(
            title: Text(med.name),
            actions: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push('/m/medications/edit/${med.id}'),
              ),
              IconButton(
                tooltip: 'Arquivar',
                icon: const Icon(Icons.archive_outlined),
                onPressed: () => _confirmArchive(context, ref, med),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${formatAmount(med.dosageAmount)} $unit · $instruction',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (med.notes != null && med.notes!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          med.notes!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _recordNow(
                                context,
                                ref,
                                med,
                                item.schedules.firstOrNull,
                              ),
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('Registrar dose agora'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (med.stockEnabled) ...[
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.inventory_2_outlined,
                      color: item.isLowStock ? colors.tertiary : colors.primary,
                    ),
                    title: Text(
                      'Estoque: ${formatAmount(med.stockQuantity)} unidades',
                    ),
                    subtitle: Text(
                      item.isLowStock
                          ? 'Abaixo do limite (${formatAmount(med.stockLowThreshold)}) — hora de repor'
                          : 'Alerta configurado para <= ${formatAmount(med.stockLowThreshold)}',
                    ),
                    trailing: TextButton(
                      onPressed: () => _showRestockDialog(context, ref, med),
                      child: const Text('Repor'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Histórico de doses',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<MedicationDosesLogData>>(
                stream: dao.watchLogsForMedication(med.id),
                builder: (context, snap) {
                  final logs = snap.data ?? const [];
                  if (logs.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Nenhuma dose registrada ainda.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }

                  final fmt = DateFormat('dd/MM/yyyy · HH:mm');
                  return Card(
                    child: Column(
                      children: [
                        for (final log in logs)
                          ListTile(
                            leading: Icon(
                              log.status == DoseLogStatus.taken.code
                                  ? Icons.check_circle_rounded
                                  : Icons.skip_next_rounded,
                              color: log.status == DoseLogStatus.taken.code
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                            title: Text(
                              DoseLogStatus.fromCode(log.status).label,
                            ),
                            subtitle: Text(
                              log.takenAt != null
                                  ? 'Tomada em ${fmt.format(DateTime.fromMillisecondsSinceEpoch(log.takenAt!).toLocal())}'
                                  : (log.scheduledAt != null
                                        ? 'Prevista para ${fmt.format(DateTime.fromMillisecondsSinceEpoch(log.scheduledAt!).toLocal())}'
                                        : 'Registro sem horário'),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _recordNow(
    BuildContext context,
    WidgetRef ref,
    Medication med,
    MedicationSchedule? schedule,
  ) async {
    final dao = ref.read(medicationsDaoProvider);
    final result = await dao.recordDose(
      medicationId: med.id,
      scheduleId: schedule?.scheduleKind == MedicationScheduleKind.asNeeded.code
          ? null
          : schedule?.id,
      status: DoseLogStatus.taken,
      doseQuantity: schedule?.doseQuantity ?? 1,
    );

    if (result.crossedLowStockThreshold) {
      await ref
          .read(notificationEngineProvider)
          .showContextualAlert(
            moduleId: 'medications',
            entityId: med.id,
            title: 'Estoque baixo: ${med.name}',
            body:
                'Restam ${formatAmount(result.remainingStock ?? 0)} unidades.',
            deepLinkRoute: '/m/medications/item/${med.id}',
          );
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dose de ${med.name} registrada.'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => dao.undoDoseLog(result.logId),
        ),
      ),
    );
  }

  Future<void> _showRestockDialog(
    BuildContext context,
    WidgetRef ref,
    Medication med,
  ) async {
    final ctrl = TextEditingController(text: formatAmount(med.stockQuantity));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atualizar estoque'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Nova quantidade'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final qty = double.tryParse(ctrl.text.trim().replaceAll(',', '.'));
      if (qty != null) {
        await ref.read(medicationsDaoProvider).updateStock(med.id, qty);
      }
    }
    ctrl.dispose();
  }

  Future<void> _confirmArchive(
    BuildContext context,
    WidgetRef ref,
    Medication med,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Arquivar remédio?'),
        content: Text(
          '${med.name} deixará de aparecer na agenda e nos lembretes, mas o histórico já registrado continua salvo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Arquivar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(medicationsDaoProvider).archiveMedication(med.id);
      try {
        await ref.read(notificationReconcilerProvider)();
      } catch (_) {}
      if (context.mounted) {
        context.pop();
      }
    }
  }
}
