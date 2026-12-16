import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/modules/app_module.dart';
import '../../core/modules/module_registry.dart';
import '../../core/providers/core_providers.dart';

/// Catálogo interno de módulos ("Marketplace" local).
///
/// Permite ativar ou desativar módulos preservando 100% do histórico e exibe
/// os módulos planejados para fases futuras com selo "Em breve".
class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registry = ref.watch(moduleRegistryProvider);
    final installedAsync = ref.watch(installedModulesStreamProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de Módulos')),
      body: installedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Erro ao carregar catálogo de módulos.')),
        data: (rows) {
          final enabledById = {for (final r in rows) r.moduleId: r.enabled};

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Text(
                'Disponíveis agora',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (final module in registry.allModules) ...[
                _InstalledModuleCard(
                  module: module,
                  enabled: enabledById[module.id] ?? module.defaultEnabled,
                ),
                const SizedBox(height: 10),
              ],
              if (kUpcomingModules.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Próximas fases',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                for (final upcoming in kUpcomingModules) ...[
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: upcoming.accentColor.withValues(
                          alpha: 0.14,
                        ),
                        foregroundColor: upcoming.accentColor,
                        child: Icon(upcoming.icon),
                      ),
                      title: Text(upcoming.name),
                      subtitle: Text(upcoming.shortDescription),
                      trailing: Chip(
                        label: Text('Em breve · ${upcoming.phaseLabel}'),
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InstalledModuleCard extends ConsumerWidget {
  final AppModule module;
  final bool enabled;

  const _InstalledModuleCard({required this.module, required this.enabled});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: module.accentColor.withValues(alpha: 0.16),
                  foregroundColor: module.accentColor,
                  child: Icon(module.icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            module.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(enabled ? 'Ativo' : 'Disponível'),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: enabled
                                ? colors.primaryContainer
                                : colors.surfaceContainerHighest,
                            labelStyle: theme.textTheme.labelSmall?.copyWith(
                              color: enabled
                                  ? colors.onPrimaryContainer
                                  : colors.onSurfaceVariant,
                            ),
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        module.shortDescription,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: enabled,
                  onChanged: (next) => _toggleModule(context, ref, next),
                ),
              ],
            ),
            if (enabled) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => context.push('/m/${module.id}'),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Abrir módulo'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _toggleModule(
    BuildContext context,
    WidgetRef ref,
    bool nextEnabled,
  ) async {
    if (!nextEnabled) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Desativar ${module.name}?'),
          content: const Text(
            'Seus registros continuam salvos e voltam se você reativar. '
            'Os lembretes futuros deste módulo serão pausados.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Manter ativo'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Desativar'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    final db = ref.read(appDatabaseProvider);
    final registry = ref.read(moduleRegistryProvider);

    await registry.setModuleEnabled(
      db,
      moduleId: module.id,
      enabled: nextEnabled,
      onChanged: () async {
        try {
          await ref.read(notificationReconcilerProvider)();
        } catch (_) {}
      },
    );
  }
}
