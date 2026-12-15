import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/workout_models.dart';
import '../workouts_providers.dart';

/// Card resumo do Módulo Exercícios exibido na tela **Hoje**.
class WorkoutsTodayCard extends ConsumerWidget {
  const WorkoutsTodayCard({super.key});

  static const Color _accent = Color(0xFFC87D55);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(todayWorkoutsSnapshotProvider);
    final today = ref.watch(todayDateProvider);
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
          leading: Icon(Icons.directions_run_rounded, color: colors.error),
          title: const Text('Exercícios'),
          subtitle: const Text('Não foi possível carregar seus treinos.'),
          trailing: TextButton(
            onPressed: () => ref.invalidate(todayWorkoutsSnapshotProvider),
            child: const Text('Tentar de novo'),
          ),
        ),
      ),
      data: (snapshot) {
        final todayPlans = snapshot.plans
            .where((p) => WorkoutReminderCalculator.isPlanActiveOnDay(p, today))
            .toList();
        final nextPending = todayPlans
            .where((p) => snapshot.findTodayLogForPlan(p.id) == null)
            .firstOrNull;

        final String summaryText;
        if (snapshot.plans.isEmpty) {
          summaryText = 'Crie um plano leve no seu ritmo';
        } else if (nextPending != null) {
          summaryText =
              'Hoje: ${nextPending.name} (${nextPending.targetDurationMin} min) · '
              '${snapshot.completedThisWeekTotal} de ${snapshot.weeklyTargetTotal} na semana';
        } else if (snapshot.todayLogs.isNotEmpty) {
          summaryText =
              'Treino de hoje registrado · ${snapshot.completedThisWeekTotal} de ${snapshot.weeklyTargetTotal} na semana';
        } else {
          summaryText =
              '${snapshot.completedThisWeekTotal} de ${snapshot.weeklyTargetTotal} treinos nesta semana';
        }

        final progress = snapshot.weeklyTargetTotal > 0
            ? (snapshot.completedThisWeekTotal / snapshot.weeklyTargetTotal)
                  .clamp(0.0, 1.0)
            : 0.0;

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push('/m/workouts'),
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
                        child: const Icon(
                          Icons.directions_run_rounded,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Exercícios',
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
                      if (nextPending != null)
                        FilledButton.tonal(
                          onPressed: () =>
                              _quickComplete(context, ref, nextPending),
                          child: const Text('Concluir'),
                        )
                      else
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.onSurfaceVariant,
                        ),
                    ],
                  ),
                  if (snapshot.weeklyTargetTotal > 0) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        color: _accent,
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

  Future<void> _quickComplete(
    BuildContext context,
    WidgetRef ref,
    WorkoutPlan plan,
  ) async {
    HapticFeedback.lightImpact();
    final dao = ref.read(workoutsDaoProvider);
    final logId = await dao.logWorkout(
      planId: plan.id,
      modality: plan.modality,
      durationMin: plan.targetDurationMin,
      effortRpe: 3,
    );
    try {
      await ref.read(notificationReconcilerProvider)();
    } catch (_) {}

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Treino ${plan.name} concluído!'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () async {
            await dao.undoWorkoutLog(logId);
            try {
              await ref.read(notificationReconcilerProvider)();
            } catch (_) {}
          },
        ),
      ),
    );
  }
}
