import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/medication_models.dart';
import '../medications_providers.dart';

/// Card resumo do módulo Remédios exibido na tela **Hoje**.
class MedicationsTodayCard extends ConsumerWidget {
  const MedicationsTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(todayMedicationsSnapshotProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return snapshotAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: LinearProgressIndicator(),
        ),
      ),
      error: (err, _) => Card(
        child: ListTile(
          leading: Icon(Icons.medication_outlined, color: colors.error),
          title: const Text('Remédios'),
          subtitle: const Text('Não foi possível carregar o resumo de hoje.'),
          trailing: TextButton(
            onPressed: () => ref.invalidate(todayMedicationsSnapshotProvider),
            child: const Text('Tentar de novo'),
          ),
        ),
      ),
      data: (snapshot) {
        final total = snapshot.occurrences.length;
        var taken = 0;
        DateTime? nextAt;
        final now = DateTime.now();

        for (final occ in snapshot.occurrences) {
          final log = snapshot.findLogFor(occ);
          if (log?.status == DoseLogStatus.taken.code) {
            taken++;
          } else if (log == null &&
              (nextAt == null || occ.scheduledAt.isBefore(nextAt)) &&
              !occ.scheduledAt.isBefore(
                now.subtract(const Duration(hours: 2)),
              )) {
            nextAt = occ.scheduledAt;
          }
        }

        final lowStockCount = snapshot.medications
            .where((m) => m.isLowStock)
            .length;

        final String summaryText;
        if (snapshot.medications.isEmpty) {
          summaryText = 'Nenhum remédio cadastrado ainda';
        } else if (total == 0) {
          summaryText = 'Sem doses agendadas para hoje';
        } else if (taken == total) {
          summaryText = 'Todas as $total doses de hoje registradas';
        } else if (nextAt != null) {
          summaryText =
              '$taken de $total doses tomadas · Próxima às ${formatTimeHm(nextAt)}';
        } else {
          summaryText = '$taken de $total doses tomadas hoje';
        }

        final progress = total > 0 ? taken / total : 0.0;

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push('/m/medications'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: const Icon(Icons.medication_outlined, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Remédios',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              summaryText,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                  if (total > 0) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                      ),
                    ),
                  ],
                  if (lowStockCount > 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.tertiaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 16,
                            color: colors.onTertiaryContainer,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            lowStockCount == 1
                                ? '1 remédio perto de acabar'
                                : '$lowStockCount remédios perto de acabar',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onTertiaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
