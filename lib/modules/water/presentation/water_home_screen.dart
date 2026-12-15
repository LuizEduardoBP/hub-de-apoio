import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/water_models.dart';
import '../water_providers.dart';

/// Visão principal do Módulo Água: progresso, atalhos, histórico de hoje e 7 dias.
class WaterHomeScreen extends ConsumerWidget {
  const WaterHomeScreen({super.key});

  static const Color _accent = Color(0xFF4A90A4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(todayWaterSnapshotProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Água'),
        actions: [
          IconButton(
            tooltip: 'Configurar meta e lembretes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/m/water/settings'),
          ),
        ],
      ),
      body: snapshotAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: FilledButton.tonal(
            onPressed: () => ref.invalidate(todayWaterSnapshotProvider),
            child: const Text('Tentar novamente'),
          ),
        ),
        data: (snapshot) {
          final pct = (snapshot.progress * 100).round();
          final daysMet = snapshot.last7Days.where((d) => d.goalMet).length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // Card de progresso do dia
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 132,
                        height: 132,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: snapshot.progress,
                              strokeWidth: 10,
                              color: _accent,
                              backgroundColor: _accent.withValues(alpha: 0.14),
                              strokeCap: StrokeCap.round,
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$pct%',
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: _accent,
                                        ),
                                  ),
                                  Text(
                                    WaterReminderCalculator.formatMl(
                                      snapshot.totalMl,
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        snapshot.goalMet
                            ? 'Meta de ${WaterReminderCalculator.formatMl(snapshot.settings.dailyGoalMl)} alcançada hoje!'
                            : 'Faltam ${WaterReminderCalculator.formatMl(snapshot.remainingMl)} para sua meta diária',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (snapshot.goalMet &&
                          snapshot.settings.silenceWhenGoalMet) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Lembretes restantes de hoje silenciados automaticamente.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Registrar em 1 toque',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final c in snapshot.containers)
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          _quickAdd(context, ref, c.volumeMl, c.id),
                      icon: Icon(
                        WaterContainerIcon.fromKey(c.iconKey).icon,
                        size: 18,
                      ),
                      label: Text('${c.label} (+${c.volumeMl} ml)'),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Últimos 7 dias',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$daysMet de 7 dias na meta',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final day in snapshot.last7Days)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 22,
                              height: 72,
                              alignment: Alignment.bottomCenter,
                              decoration: BoxDecoration(
                                color: _accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: FractionallySizedBox(
                                heightFactor: day.progress.clamp(0.05, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: day.totalMl == 0
                                        ? Colors.transparent
                                        : _accent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              DateFormat('dd/MM').format(day.date),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Registros de hoje',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (snapshot.dayLogs.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Nenhum registro ainda hoje. Use um atalho acima quando beber água.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final log in snapshot.dayLogs)
                        ListTile(
                          leading: const Icon(
                            Icons.water_drop_rounded,
                            color: _accent,
                          ),
                          title: Text('+${log.volumeMl} ml'),
                          subtitle: Text(
                            DateFormat('HH:mm').format(
                              DateTime.fromMillisecondsSinceEpoch(
                                log.loggedAt,
                                isUtc: true,
                              ).toLocal(),
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Desfazer',
                            icon: const Icon(Icons.undo_rounded),
                            onPressed: () async {
                              await ref
                                  .read(waterDaoProvider)
                                  .undoWaterLog(log.id);
                              try {
                                await ref.read(
                                  notificationReconcilerProvider,
                                )();
                              } catch (_) {}
                            },
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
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
