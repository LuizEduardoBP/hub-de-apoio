import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/core_providers.dart';
import '../digital_wellbeing_providers.dart';
import '../domain/wellbeing_models.dart';
import '../platform/digital_wellbeing_platform.dart';

/// Tela principal do Módulo **Saúde Digital / Pausa de Tela** (`/m/digital_wellbeing`).
class WellbeingHomeScreen extends ConsumerWidget {
  const WellbeingHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(wellbeingDaySnapshotProvider);
    final platform = ref.watch(wellbeingPlatformProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const accent = Color(0xFF7B6EA6);

    return Scaffold(
      appBar: AppBar(title: const Text('Saúde Digital')),
      body: snapshotAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text('Não foi possível carregar Saúde Digital.'),
        ),
        data: (snapshot) {
          final settings = snapshot.settings;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // 1) Resumo de hoje + botão rápido Iniciar pausa agora
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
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
                                  'Pausas de hoje',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  snapshot.completedCount == 0
                                      ? 'Ainda sem pausas hoje — comece quando fizer sentido.'
                                      : '${snapshot.completedCount} '
                                            '${snapshot.completedCount == 1 ? 'pausa concluída' : 'pausas concluídas'} · '
                                            '${WellbeingReminderCalculator.formatDuration(snapshot.totalCompletedPauseSec)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.push('/m/digital_wellbeing/pause'),
                          icon: const Icon(Icons.spa_outlined),
                          label: const Text('Iniciar pausa agora'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 2) Seção Nível 1 — Pausas Conscientes (sempre disponível)
              Text(
                'Pausas Conscientes (Nível 1)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Funciona 100% offline sem permissões especiais e respeita seu Horário de Silêncio.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in WellbeingPreset.all)
                    ChoiceChip(
                      label: Text(preset.label),
                      selected:
                          settings.pauseIntervalMin ==
                              preset.pauseIntervalMin &&
                          settings.pauseDurationSec == preset.pauseDurationSec,
                      onSelected: (_) => _applyPreset(ref, settings, preset),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Lembretes de pausa consciente'),
                      subtitle: Text(
                        'A cada ${settings.pauseIntervalMin} min · pausa de '
                        '${WellbeingReminderCalculator.formatDuration(settings.pauseDurationSec)}',
                      ),
                      value: settings.remindersEnabled,
                      onChanged: (v) =>
                          _saveSettings(ref, settings, remindersEnabled: v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Modo Noite'),
                      subtitle: Text(
                        'Aviso suave às ${WellbeingReminderCalculator.formatMinutesOfDay(settings.nightModeStartMin)} para desacelerar',
                      ),
                      value: settings.nightModeEnabled,
                      onChanged: (v) =>
                          _saveSettings(ref, settings, nightModeEnabled: v),
                    ),
                    if (settings.nightModeEnabled) ...[
                      const Divider(height: 1),
                      ListTile(
                        title: const Text('Horário do Modo Noite'),
                        trailing: Text(
                          WellbeingReminderCalculator.formatMinutesOfDay(
                            settings.nightModeStartMin,
                          ),
                          style: theme.textTheme.titleMedium,
                        ),
                        onTap: () => _pickNightModeTime(context, ref, settings),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 3) Seção Nível 2 — Monitoramento de Apps (Android) ou Nota iOS/Fallback
              Text(
                'Monitoramento de Apps (Nível 2)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (platform.capabilityLevel ==
                  WellbeingCapabilityLevel.androidUsageOverlay)
                _AndroidMonitorSection(snapshot: snapshot)
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Suas Pausas Conscientes (Nível 1) estão ativas normalmente. '
                            'O monitoramento de uso por app com tela gentil sobreposta está '
                            'disponível no Android (Nível 2) e previsto para iOS via Screen Time.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // 4) Registros de hoje
              if (snapshot.dayLogs.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Registros de hoje',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < snapshot.dayLogs.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _PauseLogTile(log: snapshot.dayLogs[i]),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _applyPreset(
    WidgetRef ref,
    WellbeingSetting current,
    WellbeingPreset preset,
  ) async {
    await _saveSettings(
      ref,
      current,
      pauseIntervalMin: preset.pauseIntervalMin,
      pauseDurationSec: preset.pauseDurationSec,
    );
  }

  Future<void> _pickNightModeTime(
    BuildContext context,
    WidgetRef ref,
    WellbeingSetting current,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current.nightModeStartMin ~/ 60,
        minute: current.nightModeStartMin % 60,
      ),
    );
    if (picked == null) return;
    await _saveSettings(
      ref,
      current,
      nightModeStartMin: picked.hour * 60 + picked.minute,
    );
  }

  Future<void> _saveSettings(
    WidgetRef ref,
    WellbeingSetting current, {
    int? pauseIntervalMin,
    int? pauseDurationSec,
    bool? nightModeEnabled,
    int? nightModeStartMin,
    bool? remindersEnabled,
    bool? androidMonitorEnabled,
  }) async {
    await ref
        .read(wellbeingDaoProvider)
        .saveSettings(
          pauseIntervalMin: pauseIntervalMin ?? current.pauseIntervalMin,
          pauseDurationSec: pauseDurationSec ?? current.pauseDurationSec,
          nightModeEnabled: nightModeEnabled ?? current.nightModeEnabled,
          nightModeStartMin: nightModeStartMin ?? current.nightModeStartMin,
          remindersEnabled: remindersEnabled ?? current.remindersEnabled,
          androidMonitorEnabled:
              androidMonitorEnabled ?? current.androidMonitorEnabled,
        );
    try {
      await ref.read(notificationReconcilerProvider)();
    } catch (_) {}
    try {
      await ref.read(wellbeingShieldSyncProvider)();
    } catch (_) {}
  }
}

class _AndroidMonitorSection extends ConsumerWidget {
  final WellbeingDaySnapshot snapshot;

  const _AndroidMonitorSection({required this.snapshot});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permAsync = ref.watch(wellbeingPermissionStatusProvider);
    final usageAsync = ref.watch(wellbeingDailyUsageProvider);
    final platform = ref.watch(wellbeingPlatformProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = snapshot.settings;

    return permAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      error: (_, _) => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Não foi possível verificar permissões do Android. '
            'O Nível 1 segue funcionando normalmente.',
          ),
        ),
      ),
      data: (status) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!status.allGranted) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Permissões opcionais do Android',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Para sugerir pausas gentis sobre apps escolhidos por você, '
                        'o Android pede duas autorizações locais. Se preferir não liberar, '
                        'o Nível 1 continua ativo normalmente.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PermissionRow(
                        title: 'Acesso de Uso',
                        granted: status.usageAccessGranted,
                        onOpen: () async {
                          await platform.openUsageAccessSettings();
                        },
                      ),
                      const SizedBox(height: 8),
                      _PermissionRow(
                        title: 'Exibir sobre outros apps',
                        granted: status.overlayGranted,
                        onOpen: () async {
                          await platform.openOverlaySettings();
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Dica opcional: liberar otimização de bateria ajuda a manter o lembrete pontual em segundo plano.',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            ref.invalidate(wellbeingPermissionStatusProvider);
                            ref.invalidate(wellbeingDailyUsageProvider);
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Atualizar status'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Ativar monitoramento gentil'),
                    subtitle: Text(
                      status.allGranted
                          ? 'Exibe escolha consciente ao atingir o limite dos apps abaixo'
                          : 'Libere as duas permissões acima para ativar o overlay gentil',
                    ),
                    value: settings.androidMonitorEnabled && status.allGranted,
                    onChanged: status.allGranted
                        ? (next) async {
                            await ref
                                .read(wellbeingDaoProvider)
                                .saveSettings(
                                  pauseIntervalMin: settings.pauseIntervalMin,
                                  pauseDurationSec: settings.pauseDurationSec,
                                  nightModeEnabled: settings.nightModeEnabled,
                                  nightModeStartMin: settings.nightModeStartMin,
                                  remindersEnabled: settings.remindersEnabled,
                                  androidMonitorEnabled: next,
                                );
                            await ref.read(wellbeingShieldSyncProvider)();
                          }
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Apps monitorados
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Apps monitorados',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              _showAddMonitoredAppSheet(context, ref, platform),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Adicionar'),
                        ),
                      ],
                    ),
                    if (snapshot.monitoredApps.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Nenhum app escolhido ainda. Toque em "Adicionar" para definir limites leves por sessão ou dia.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      for (final app in snapshot.monitoredApps)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(app.appLabel),
                          subtitle: Text(_formatLimits(app)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: app.active,
                                onChanged: (v) async {
                                  await ref
                                      .read(wellbeingDaoProvider)
                                      .setMonitoredAppActive(app.id, v);
                                  await ref.read(wellbeingShieldSyncProvider)();
                                },
                              ),
                              IconButton(
                                tooltip: 'Remover app',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () async {
                                  await ref
                                      .read(wellbeingDaoProvider)
                                      .softDeleteMonitoredApp(app.id);
                                  await ref.read(wellbeingShieldSyncProvider)();
                                },
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),

            // Ranking diário de uso (quando Acesso de Uso está liberado)
            if (status.usageAccessGranted) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Uso de hoje por app',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      usageAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        error: (_, _) =>
                            const Text('Não foi possível ler o uso de hoje.'),
                        data: (items) {
                          if (items.isEmpty) {
                            return Text(
                              'Sem uso significativo registrado hoje ainda.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            );
                          }
                          final top = items.take(6).toList();
                          return Column(
                            children: [
                              for (final item in top)
                                ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(item.appLabel),
                                  trailing: Text(
                                    '${item.usageMinutes} min',
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static String _formatLimits(WellbeingMonitoredApp app) {
    final parts = <String>[];
    if (app.sessionLimitMin != null) {
      parts.add('Sessão: ${app.sessionLimitMin} min');
    }
    if (app.dailyLimitMin != null) {
      parts.add('Dia: ${app.dailyLimitMin} min');
    }
    return parts.isEmpty ? 'Sem limite definido' : parts.join(' · ');
  }

  Future<void> _showAddMonitoredAppSheet(
    BuildContext context,
    WidgetRef ref,
    DigitalWellbeingPlatform platform,
  ) async {
    final apps = await platform.listInstalledUserApps();
    if (!context.mounted) return;

    InstalledAppInfo? selected = apps.isNotEmpty ? apps.first : null;
    var sessionLimit = 30;
    int? dailyLimit = 60;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Monitorar app com pausa gentil',
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (apps.isEmpty)
                    const Text(
                      'Nenhum app instalado encontrado para listagem neste ambiente.',
                    )
                  else ...[
                    DropdownButtonFormField<InstalledAppInfo>(
                      value: selected,
                      decoration: const InputDecoration(
                        labelText: 'Aplicativo',
                      ),
                      items: [
                        for (final app in apps)
                          DropdownMenuItem(
                            value: app,
                            child: Text(
                              app.appLabel,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setModalState(() => selected = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Expanded(child: Text('Limite por sessão')),
                        DropdownButton<int>(
                          value: sessionLimit,
                          items: const [15, 20, 30, 45, 60]
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text('$m min'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setModalState(() => sessionLimit = v);
                            }
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Expanded(child: Text('Limite diário')),
                        DropdownButton<int?>(
                          value: dailyLimit,
                          items: const [null, 30, 60, 90, 120]
                              .map(
                                (m) => DropdownMenuItem<int?>(
                                  value: m,
                                  child: Text(
                                    m == null ? 'Sem limite' : '$m min',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setModalState(() => dailyLimit = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: selected == null
                          ? null
                          : () async {
                              final chosen = selected!;
                              await ref
                                  .read(wellbeingDaoProvider)
                                  .upsertMonitoredApp(
                                    packageName: chosen.packageName,
                                    appLabel: chosen.appLabel,
                                    sessionLimitMin: sessionLimit,
                                    dailyLimitMin: dailyLimit,
                                  );
                              await ref.read(wellbeingShieldSyncProvider)();
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                      child: const Text('Salvar app'),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final String title;
  final bool granted;
  final VoidCallback onOpen;

  const _PermissionRow({
    required this.title,
    required this.granted,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          granted ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          color: granted ? colors.primary : colors.onSurfaceVariant,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(title)),
        if (!granted)
          FilledButton.tonal(onPressed: onOpen, child: const Text('Liberar'))
        else
          Text(
            'Liberado',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: colors.primary),
          ),
      ],
    );
  }
}

class _PauseLogTile extends ConsumerWidget {
  final WellbeingPauseLog log;

  const _PauseLogTile({required this.log});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outcome = PauseOutcome.fromDb(log.outcome);
    final trigger = PauseTriggerKind.fromDb(log.triggerKind);
    final dt = DateTime.fromMillisecondsSinceEpoch(
      log.loggedAt,
      isUtc: true,
    ).toLocal();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');

    return ListTile(
      leading: Icon(
        outcome == PauseOutcome.completed
            ? Icons.check_circle_outline_rounded
            : Icons.schedule_rounded,
      ),
      title: Text(
        '${outcome.label} · ${WellbeingReminderCalculator.formatDuration(log.durationSec)}',
      ),
      subtitle: Text('${trigger.label} · $hh:$mm'),
      trailing: IconButton(
        tooltip: 'Desfazer registro',
        icon: const Icon(Icons.undo_rounded, size: 20),
        onPressed: () async {
          await ref.read(wellbeingDaoProvider).undoPauseLog(log.id);
        },
      ),
    );
  }
}
