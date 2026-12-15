import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/modules/app_module.dart';
import '../../core/providers/core_providers.dart';

/// Stream combinada da linha do tempo unificada de todos os módulos ativos.
final todayTimelineProvider = StreamProvider<List<TimelineItem>>((ref) {
  final enabledAsync = ref.watch(enabledModulesProvider);
  final day = ref.watch(todayDateProvider);

  final modules = enabledAsync.value;
  if (modules == null || modules.isEmpty) {
    return Stream.value(const []);
  }

  final controller = StreamController<List<TimelineItem>>();
  final latestByModule = <String, List<TimelineItem>>{};
  final subs = <StreamSubscription<List<TimelineItem>>>[];

  void emitMerged() {
    final merged =
        <TimelineItem>[for (final list in latestByModule.values) ...list]
          ..sort((a, b) {
            if (a.scheduledAt == null && b.scheduledAt == null) {
              return a.title.compareTo(b.title);
            }
            if (a.scheduledAt == null) return 1;
            if (b.scheduledAt == null) return -1;
            return a.scheduledAt!.compareTo(b.scheduledAt!);
          });
    if (!controller.isClosed) {
      controller.add(merged);
    }
  }

  for (final module in modules) {
    latestByModule[module.id] = const [];
    subs.add(
      module.watchTodayItems(ref, day).listen((items) {
        latestByModule[module.id] = items;
        emitMerged();
      }, onError: controller.addError),
    );
  }

  ref.onDispose(() async {
    for (final s in subs) {
      await s.cancel();
    }
    await controller.close();
  });

  return controller.stream;
});

/// Tela principal **Hoje**: saudação leve, cards resumo e linha do tempo unificada.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabledAsync = ref.watch(enabledModulesProvider);
    final timelineAsync = ref.watch(todayTimelineProvider);
    final today = ref.watch(todayDateProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_greetingFor(today)),
            Text(
              _formatTodayDate(today),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: enabledAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: FilledButton.tonal(
            onPressed: () => ref.invalidate(enabledModulesProvider),
            child: const Text('Recarregar'),
          ),
        ),
        data: (modules) {
          if (modules.isEmpty) {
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
                      child: const Icon(Icons.widgets_outlined, size: 34),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhum módulo ativo no momento',
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Escolha no Catálogo o que deseja acompanhar hoje. Seu histórico anterior continua salvo.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.go('/catalog'),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Explorar Catálogo de Módulos'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Cards resumo dos módulos ativos
              for (final module in modules) ...[
                if (module.buildTodaySummaryCard(context, ref)
                    case final card?) ...[
                  card,
                  const SizedBox(height: 12),
                ],
              ],
              const SizedBox(height: 8),
              timelineAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Não foi possível carregar a linha do tempo.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.wb_twilight_rounded,
                              size: 32,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Dia tranquilo por aqui',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Quando você cadastrar horários ou rotinas nos módulos ativos, eles aparecem aqui para check-in em 1 toque.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final pending = items
                      .where((i) => i.status is TimelinePending)
                      .toList();
                  final completed = items
                      .where((i) => i.status is! TimelinePending)
                      .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pending.isNotEmpty) ...[
                        Text(
                          'Agora e próximos',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final item in pending) ...[
                          _TimelineTile(item: item),
                          const SizedBox(height: 8),
                        ],
                      ],
                      if (completed.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Concluídos hoje',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final item in completed) ...[
                          _TimelineTile(item: item),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  String _greetingFor(DateTime now) {
    if (now.hour < 12) return 'Bom dia';
    if (now.hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  String _formatTodayDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}

class _TimelineTile extends ConsumerWidget {
  final TimelineItem item;

  const _TimelineTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = item.status;

    final timeLabel = item.scheduledAt != null
        ? DateFormat('HH:mm').format(item.scheduledAt!)
        : 'Livre';

    final isDone = status is TimelineDone;
    final isSkipped = status is TimelineSkipped;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push(item.deepLinkRoute),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                child: Text(
                  timeLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDone || isSkipped
                        ? colors.onSurfaceVariant
                        : colors.primary,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone || isSkipped
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      switch (status) {
                        TimelineDone(:final at) =>
                          'Registrado às ${DateFormat('HH:mm').format(at)}',
                        TimelineSkipped() => 'Pulado hoje',
                        TimelinePending() => item.subtitle,
                      },
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (status is TimelinePending && item.onPrimaryAction != null)
                FilledButton.tonal(
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    await item.onPrimaryAction!(ref);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.title} registrado.'),
                        duration: const Duration(seconds: 5),
                      ),
                    );
                  },
                  child: Text(item.primaryActionLabel),
                )
              else if (isDone && item.onUndoAction != null)
                IconButton(
                  tooltip: 'Desfazer',
                  icon: Icon(
                    Icons.undo_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                  onPressed: () async {
                    await item.onUndoAction!(ref);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Registro de ${item.title} desfeito.'),
                      ),
                    );
                  },
                )
              else if (isDone)
                Icon(Icons.check_circle_rounded, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
