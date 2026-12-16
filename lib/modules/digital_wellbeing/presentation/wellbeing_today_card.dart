import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../digital_wellbeing_providers.dart';
import '../domain/wellbeing_models.dart';

/// Card resumo compacto do Módulo **Saúde Digital** exibido na tela **Hoje**.
class WellbeingTodayCard extends ConsumerWidget {
  const WellbeingTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(wellbeingDaySnapshotProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const accent = Color(0xFF7B6EA6);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/m/digital_wellbeing'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: snapshotAsync.when(
            loading: () => const SizedBox(
              height: 52,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, _) => const Text('Erro ao carregar Saúde Digital.'),
            data: (snapshot) {
              final count = snapshot.completedCount;
              final durationFmt = WellbeingReminderCalculator.formatDuration(
                snapshot.settings.pauseDurationSec,
              );
              final subtitle = count == 0
                  ? 'Nenhuma pausa registrada hoje · bloco de $durationFmt'
                  : '$count ${count == 1 ? 'pausa feita' : 'pausas feitas'} hoje · '
                        '${WellbeingReminderCalculator.formatDuration(snapshot.totalCompletedPauseSec)} de descanso';

              return Row(
                children: [
                  CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.16),
                    foregroundColor: accent,
                    child: const Icon(Icons.self_improvement_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saúde Digital',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: () => context.push('/m/digital_wellbeing/pause'),
                    child: const Text('Pausa'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
