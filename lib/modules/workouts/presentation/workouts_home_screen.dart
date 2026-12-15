import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/notifications/quiet_hours.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/workout_models.dart';
import '../workouts_providers.dart';
import 'workout_form_screen.dart';

/// Visão principal do Módulo Exercícios: constância semanal gentil, planos e histórico.
class WorkoutsHomeScreen extends ConsumerWidget {
  const WorkoutsHomeScreen({super.key});

  static const Color _accent = Color(0xFFC87D55);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(todayWorkoutsSnapshotProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercícios'),
        actions: [
          IconButton(
            tooltip: 'Registrar treino avulso',
            icon: const Icon(Icons.add_task_rounded),
            onPressed: () => showWorkoutCheckInSheet(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/m/workouts/new'),
        icon: const Icon(Icons.add),
        label: const Text('Novo plano'),
      ),
      body: snapshotAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: FilledButton.tonal(
            onPressed: () => ref.invalidate(todayWorkoutsSnapshotProvider),
            child: const Text('Tentar novamente'),
          ),
        ),
        data: (snapshot) {
          final target = snapshot.weeklyTargetTotal;
          final done = snapshot.completedThisWeekTotal;
          final progress = target > 0 ? (done / target).clamp(0.0, 1.0) : 0.0;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              // Constância semanal gentil (anti-culpa)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: _accent.withValues(alpha: 0.16),
                            foregroundColor: _accent,
                            child: const Icon(Icons.directions_run_rounded),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Constância semanal',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  target > 0
                                      ? '$done de $target treinos nesta semana · ${snapshot.activeDaysThisWeek} dia(s) ativo(s)'
                                      : '$done treino(s) nesta semana · Retome no seu ritmo',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (target > 0) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 7,
                            color: _accent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Planos ativos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (snapshot.plans.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.self_improvement_rounded,
                          size: 32,
                          color: _accent,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Movimento no seu ritmo',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Crie um plano com dias fixos ou uma meta semanal flexível (ex.: 3x por semana).',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () => context.push('/m/workouts/new'),
                          icon: const Icon(Icons.add),
                          label: const Text('Criar primeiro plano'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final plan in snapshot.plans) ...[
                  _WorkoutPlanCard(
                    plan: plan,
                    completedThisWeek:
                        snapshot.completedThisWeekByPlan[plan.id] ?? 0,
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 16),
              Text(
                'Histórico recente',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (snapshot.recentLogs.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Nenhum treino registrado ainda.',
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
                      for (final log in snapshot.recentLogs)
                        ListTile(
                          leading: const Icon(
                            Icons.check_circle_rounded,
                            color: _accent,
                          ),
                          title: Text(
                            '${log.modality} · ${log.durationMin} min',
                          ),
                          subtitle: Text(
                            '${DateFormat('dd/MM · HH:mm').format(DateTime.fromMillisecondsSinceEpoch(log.performedAt, isUtc: true).toLocal())} · '
                            'Esforço: ${EffortRpe.fromValue(log.effortRpe).label}'
                            '${log.notes != null && log.notes!.isNotEmpty ? ' · ${log.notes}' : ''}',
                          ),
                          trailing: IconButton(
                            tooltip: 'Desfazer',
                            icon: const Icon(Icons.undo_rounded),
                            onPressed: () async {
                              await ref
                                  .read(workoutsDaoProvider)
                                  .undoWorkoutLog(log.id);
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
}

class _WorkoutPlanCard extends ConsumerWidget {
  final WorkoutPlan plan;
  final int completedThisWeek;

  const _WorkoutPlanCard({required this.plan, required this.completedThisWeek});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final kind = WorkoutGoalKind.fromCode(plan.goalKind);
    final target = WorkoutReminderCalculator.weeklyTargetFor(plan);

    final scheduleDesc = switch (kind) {
      WorkoutGoalKind.weekdays => WorkoutWeekdayMask.describe(
        plan.weekdaysMask ?? 0,
      ),
      WorkoutGoalKind.weeklyCount =>
        '$completedThisWeek de $target na semana (meta flexível)',
    };

    final reminderText = plan.reminderTimeMin != null
        ? ' · Lembrete às ${QuietHoursConfig.formatMinutes(plan.reminderTimeMin!)}'
        : '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${plan.modality} · ${plan.targetDurationMin} min',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: () =>
                      showWorkoutCheckInSheet(context, ref, plan: plan),
                  child: const Text('Registrar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$scheduleDesc$reminderText',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => context.push('/m/workouts/edit/${plan.id}'),
                  child: const Text('Editar'),
                ),
                TextButton(
                  onPressed: () => _confirmArchive(context, ref),
                  child: const Text('Arquivar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmArchive(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Arquivar plano?'),
        content: Text(
          '${plan.name} será removido dos planos ativos, mas seus treinos já registrados continuam salvos.',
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
      await ref.read(workoutsDaoProvider).archivePlan(plan.id);
      try {
        await ref.read(notificationReconcilerProvider)();
      } catch (_) {}
    }
  }
}
