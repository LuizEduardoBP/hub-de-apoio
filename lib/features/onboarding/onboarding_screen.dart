import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/modules/module_registry.dart';
import '../../core/notifications/quiet_hours.dart';
import '../../core/providers/core_providers.dart';

/// Fluxo curto de onboarding (< 60 segundos) em 4 passos acolhedores.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  final Set<String> _selectedModules = {'medications'};
  QuietHoursConfig _quietHours = const QuietHoursConfig();
  bool _permissionGranted = false;
  bool _finishing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                        decoration: BoxDecoration(
                          color: i <= _step
                              ? colors.primary
                              : colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: switch (_step) {
                    0 => _buildWelcomeStep(theme, colors),
                    1 => _buildModulesStep(theme, colors),
                    2 => _buildQuietHoursStep(theme, colors),
                    _ => _buildPermissionStep(theme, colors),
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: _finishing
                          ? null
                          : () => setState(() => _step -= 1),
                      child: const Text('Voltar'),
                    ),
                  const Spacer(),
                  if (_step < 3)
                    FilledButton(
                      onPressed: () => setState(() => _step += 1),
                      child: const Text('Continuar'),
                    )
                  else
                    FilledButton(
                      onPressed: _finishing ? null : _finishOnboarding,
                      child: Text(
                        _finishing ? 'Preparando...' : 'Ir para Hoje',
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(ThemeData theme, ColorScheme colors) {
    return Column(
      key: const ValueKey('step-0'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: const Icon(Icons.spa_outlined, size: 34),
        ),
        const SizedBox(height: 24),
        Text(
          'Autocuidado no seu ritmo',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'O Hub de Apoio reúne apenas os módulos que fazem sentido para o seu dia, sem cobranças nem culpa.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: colors.primary),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Tudo fica salvo localmente no seu celular. Nenhum login obrigatório.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModulesStep(ThemeData theme, ColorScheme colors) {
    final registry = ref.watch(moduleRegistryProvider);

    return ListView(
      key: const ValueKey('step-1'),
      children: [
        Text(
          'Escolha seus módulos iniciais',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Você pode ativar ou desativar módulos depois sem perder seu histórico.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        for (final module in registry.allModules) ...[
          Card(
            child: CheckboxListTile(
              value: _selectedModules.contains(module.id),
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    _selectedModules.add(module.id);
                  } else {
                    _selectedModules.remove(module.id);
                  }
                });
              },
              secondary: CircleAvatar(
                backgroundColor: module.accentColor.withValues(alpha: 0.16),
                foregroundColor: module.accentColor,
                child: Icon(module.icon),
              ),
              title: Text(module.name),
              subtitle: Text(module.shortDescription),
            ),
          ),
          const SizedBox(height: 10),
        ],
        for (final upcoming in kUpcomingModules.take(2)) ...[
          Card(
            child: ListTile(
              enabled: false,
              leading: CircleAvatar(
                backgroundColor: colors.surfaceContainerHighest,
                child: Icon(upcoming.icon),
              ),
              title: Text(upcoming.name),
              subtitle: Text(upcoming.shortDescription),
              trailing: Chip(
                label: const Text('Em breve'),
                visualDensity: VisualDensity.compact,
                side: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildQuietHoursStep(ThemeData theme, ColorScheme colors) {
    return ListView(
      key: const ValueKey('step-2'),
      children: [
        Text(
          'Seu Horário de Silêncio',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Lembretes gentis respeitam seu descanso. Lembretes Críticos (como remédios) podem furar o silêncio se você permitir.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Ativar Horário de Silêncio'),
                subtitle: Text(_quietHours.formattedRange),
                value: _quietHours.enabled,
                onChanged: (v) => setState(
                  () => _quietHours = _quietHours.copyWith(enabled: v),
                ),
              ),
              if (_quietHours.enabled) ...[
                const Divider(height: 1),
                ListTile(
                  title: const Text('Início'),
                  trailing: Text(
                    QuietHoursConfig.formatMinutes(_quietHours.startMin),
                    style: theme.textTheme.titleMedium,
                  ),
                  onTap: () => _pickQuietTime(isStart: true),
                ),
                ListTile(
                  title: const Text('Fim'),
                  trailing: Text(
                    QuietHoursConfig.formatMinutes(_quietHours.endMin),
                    style: theme.textTheme.titleMedium,
                  ),
                  onTap: () => _pickQuietTime(isStart: false),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Permitir Críticos no silêncio'),
                  subtitle: const Text(
                    'Recomendado para não perder doses importantes de remédios',
                  ),
                  value: _quietHours.allowCriticalOverride,
                  onChanged: (v) => setState(
                    () => _quietHours = _quietHours.copyWith(
                      allowCriticalOverride: v,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionStep(ThemeData theme, ColorScheme colors) {
    return Column(
      key: const ValueKey('step-3'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Icon(
            _permissionGranted
                ? Icons.notifications_active_rounded
                : Icons.notifications_none_rounded,
            size: 32,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Lembretes no momento certo',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Usamos notificações locais para avisar na hora do remédio e permitir marcar "Tomei" sem nem abrir o app. Se preferir, você pode ativar depois nos Ajustes.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.tonalIcon(
          onPressed: _requestNotifications,
          icon: Icon(
            _permissionGranted
                ? Icons.check_circle_outline
                : Icons.notifications_outlined,
          ),
          label: Text(
            _permissionGranted
                ? 'Notificações permitidas'
                : 'Permitir notificações',
          ),
        ),
      ],
    );
  }

  Future<void> _pickQuietTime({required bool isStart}) async {
    final currentMin = isStart ? _quietHours.startMin : _quietHours.endMin;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentMin ~/ 60, minute: currentMin % 60),
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    setState(() {
      _quietHours = isStart
          ? _quietHours.copyWith(startMin: minutes)
          : _quietHours.copyWith(endMin: minutes);
    });
  }

  Future<void> _requestNotifications() async {
    try {
      final granted = await ref
          .read(notificationEngineProvider)
          .requestPermissions();
      if (mounted) {
        setState(() => _permissionGranted = granted);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _permissionGranted = false);
      }
    }
  }

  Future<void> _finishOnboarding() async {
    setState(() => _finishing = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final registry = ref.read(moduleRegistryProvider);
      final engine = ref.read(notificationEngineProvider);

      for (final module in registry.allModules) {
        await registry.setModuleEnabled(
          db,
          moduleId: module.id,
          enabled: _selectedModules.contains(module.id),
        );
      }
      await engine.saveQuietHours(_quietHours);
      await db.putSettingJson('onboarding_done', {'done': true});

      try {
        await ref.read(notificationReconcilerProvider)();
      } catch (_) {}

      if (mounted) {
        context.go('/today');
      }
    } finally {
      if (mounted) {
        setState(() => _finishing = false);
      }
    }
  }
}
