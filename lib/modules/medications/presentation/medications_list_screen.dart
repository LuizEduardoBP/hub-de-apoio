import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/medication_models.dart';
import '../domain/schedule_calculator.dart';
import '../medications_providers.dart';

/// Lista principal de medicamentos do módulo Remédios.
class MedicationsListScreen extends ConsumerWidget {
  const MedicationsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsWithSchedulesProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Remédios'),
        actions: [
          IconButton(
            tooltip: 'Relatório para consulta',
            icon: const Icon(Icons.description_outlined),
            onPressed: () => context.push('/m/medications/report'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/m/medications/new'),
        icon: const Icon(Icons.add),
        label: const Text('Novo remédio'),
      ),
      body: medsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Não foi possível carregar seus remédios.'),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: () =>
                      ref.invalidate(medicationsWithSchedulesProvider),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: const Icon(Icons.medication_outlined, size: 34),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Seus remédios no seu ritmo',
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cadastre horários fixos, intervalos, dias específicos, ciclos temporários ou uso se necessário.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.push('/m/medications/new'),
                      icon: const Icon(Icons.add),
                      label: const Text('Cadastrar primeiro remédio'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final med = item.medication;
              final unit = DosageUnit.fromCode(med.dosageUnit).label;
              final primarySched = item.schedules.isNotEmpty
                  ? item.schedules.first
                  : null;
              final isAsNeeded =
                  primarySched?.scheduleKind ==
                  MedicationScheduleKind.asNeeded.code;
              final accent = MedicationColors.resolve(med.colorToken);

              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => context.push('/m/medications/item/${med.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 36,
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    med.name,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${formatAmount(med.dosageAmount)} $unit · '
                                    '${MedicationInstruction.fromCode(med.instruction).label}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isAsNeeded)
                              FilledButton.tonal(
                                onPressed: () => _recordAsNeeded(
                                  context,
                                  ref,
                                  med.id,
                                  med.name,
                                  primarySched?.doseQuantity ?? 1,
                                ),
                                child: const Text('Registrar'),
                              ),
                          ],
                        ),
                        if (primarySched != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _scheduleSummary(primarySched),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                        if (med.stockEnabled) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 16,
                                color: item.isLowStock
                                    ? colors.tertiary
                                    : colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Estoque: ${formatAmount(med.stockQuantity)}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: item.isLowStock
                                      ? colors.tertiary
                                      : colors.onSurfaceVariant,
                                  fontWeight: item.isLowStock
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                              if (item.isLowStock) ...[
                                const SizedBox(width: 8),
                                Chip(
                                  label: const Text('Repor em breve'),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: colors.tertiaryContainer,
                                  labelStyle: theme.textTheme.labelSmall
                                      ?.copyWith(
                                        color: colors.onTertiaryContainer,
                                      ),
                                  side: BorderSide.none,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _recordAsNeeded(
    BuildContext context,
    WidgetRef ref,
    String medId,
    String medName,
    double doseQty,
  ) async {
    final dao = ref.read(medicationsDaoProvider);
    final result = await dao.recordDose(
      medicationId: medId,
      status: DoseLogStatus.taken,
      doseQuantity: doseQty,
    );

    if (result.crossedLowStockThreshold) {
      await ref
          .read(notificationEngineProvider)
          .showContextualAlert(
            moduleId: 'medications',
            entityId: medId,
            title: 'Estoque baixo: $medName',
            body:
                'Restam ${formatAmount(result.remainingStock ?? 0)} unidades. Que tal repor?',
            deepLinkRoute: '/m/medications/item/$medId',
          );
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dose de $medName registrada agora.'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => dao.undoDoseLog(result.logId),
        ),
      ),
    );
  }

  String _scheduleSummary(dynamic schedule) {
    final kind = MedicationScheduleKind.fromCode(
      schedule.scheduleKind as String,
    );
    final times =
        MedicationScheduleCalculator.parseTimes(schedule.timesJson as String)
            .map(
              (t) =>
                  '${t.$1.toString().padLeft(2, '0')}:${t.$2.toString().padLeft(2, '0')}',
            )
            .join(', ');

    return switch (kind) {
      MedicationScheduleKind.fixedTimes => 'Todos os dias às $times',
      MedicationScheduleKind.intervalHours =>
        'A cada ${schedule.intervalHours ?? 8} horas',
      MedicationScheduleKind.specificWeekdays =>
        '${WeekdayMask.describe((schedule.weekdaysMask as int?) ?? WeekdayMask.all)} às $times',
      MedicationScheduleKind.tempCycleDays =>
        'Ciclo de ${schedule.cycleDays ?? 7} dias ($times)',
      MedicationScheduleKind.asNeeded => 'Se necessário (sem alarme fixo)',
    };
  }
}
