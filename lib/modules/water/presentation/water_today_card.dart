import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/water_models.dart';
import '../water_providers.dart';

/// Card resumo do Módulo Água exibido na tela **Hoje**, com atalhos em 1 toque.
class WaterTodayCard extends ConsumerWidget {
  const WaterTodayCard({super.key});

  static const Color _accent = Color(0xFF4A90A4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(todayWaterSnapshotProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return snapshotAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: LinearProgressIndicator(),
        ),
      ),
      error: (_, _) => Card(
        child: ListTile(
          leading: Icon(Icons.water_drop_outlined, color: colors.error),
          title: const Text('Água'),
          subtitle: const Text('Não foi possível carregar sua hidratação.'),
          trailing: TextButton(
            onPressed: () => ref.invalidate(todayWaterSnapshotProvider),
            child: const Text('Tentar de novo'),
          ),
        ),
      ),
      data: (snapshot) {
        final totalFmt = WaterReminderCalculator.formatMl(snapshot.totalMl);
        final goalFmt = WaterReminderCalculator.formatMl(
          snapshot.settings.dailyGoalMl,
        );

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push('/m/water'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: _accent.withValues(alpha: 0.16),
                        foregroundColor: _accent,
                        child: const Icon(Icons.water_drop_outlined, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Água',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              snapshot.goalMet
                                  ? '$totalFmt · Meta de hoje alcançada'
                                  : '$totalFmt / $goalFmt',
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
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: snapshot.progress,
                      minHeight: 6,
                      color: _accent,
                    ),
                  ),
                  if (snapshot.containers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in snapshot.containers.take(3))
                          ActionChip(
                            avatar: Icon(
                              WaterContainerIcon.fromKey(c.iconKey).icon,
                              size: 16,
                              color: _accent,
                            ),
                            label: Text('+${c.volumeMl} ml'),
                            onPressed: () =>
                                _quickAdd(context, ref, c.volumeMl, c.id),
                          ),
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
  }

  Future<void> _quickAdd(
    BuildContext context,
    WidgetRef ref,
    int volumeMl,
    String containerId,
  ) async {
    HapticFeedback.lightImpact();
    final dao = ref.read(waterDaoProvider);
    final logId = await dao.logWater(
      volumeMl: volumeMl,
      containerId: containerId,
    );
    try {
      await ref.read(notificationReconcilerProvider)();
    } catch (_) {}

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('+$volumeMl ml registrados.'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () async {
            await dao.undoWaterLog(logId);
            try {
              await ref.read(notificationReconcilerProvider)();
            } catch (_) {}
          },
        ),
      ),
    );
  }
}
