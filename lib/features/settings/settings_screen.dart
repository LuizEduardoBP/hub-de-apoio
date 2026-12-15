import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/modules/app_module.dart';
import '../../core/notifications/quiet_hours.dart';
import '../../core/providers/core_providers.dart';

/// Tela de Ajustes: Horário de Silêncio, permissões e Backup/Restore JSON local.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quietAsync = ref.watch(quietHoursProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            'Notificações e Silêncio',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          quietAsync.when(
            loading: () => const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              ),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (config) => Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Horário de Silêncio'),
                    subtitle: Text(
                      config.enabled
                          ? 'Ativo das ${config.formattedRange}'
                          : 'Desativado',
                    ),
                    value: config.enabled,
                    onChanged: (v) =>
                        _updateQuietHours(ref, config.copyWith(enabled: v)),
                  ),
                  if (config.enabled) ...[
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Início do silêncio'),
                      trailing: Text(
                        QuietHoursConfig.formatMinutes(config.startMin),
                        style: theme.textTheme.titleSmall,
                      ),
                      onTap: () => _pickTime(context, ref, config, true),
                    ),
                    ListTile(
                      title: const Text('Fim do silêncio'),
                      trailing: Text(
                        QuietHoursConfig.formatMinutes(config.endMin),
                        style: theme.textTheme.titleSmall,
                      ),
                      onTap: () => _pickTime(context, ref, config, false),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Permitir lembretes Críticos'),
                      subtitle: const Text(
                        'Remédios críticos disparam mesmo durante o silêncio',
                      ),
                      value: config.allowCriticalOverride,
                      onChanged: (v) => _updateQuietHours(
                        ref,
                        config.copyWith(allowCriticalOverride: v),
                      ),
                    ),
                  ],
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.notifications_active_outlined,
                      color: colors.primary,
                    ),
                    title: const Text('Permissões de notificação'),
                    subtitle: const Text(
                      'Verificar permissão do sistema e alarmes exatos',
                    ),
                    onTap: () => _requestPermissions(context, ref),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Dados e Privacidade (100% Local)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.upload_file_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('Exportar backup local (JSON)'),
                  subtitle: const Text(
                    'Salva e compartilha configurações, módulos e histórico',
                  ),
                  onTap: () => _exportBackup(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.download_for_offline_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('Restaurar backup (JSON)'),
                  subtitle: const Text(
                    'Restaura um backup exportado anteriormente',
                  ),
                  onTap: () => _showRestoreDialog(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateQuietHours(WidgetRef ref, QuietHoursConfig next) async {
    await ref.read(notificationEngineProvider).saveQuietHours(next);
    try {
      await ref.read(notificationReconcilerProvider)();
    } catch (_) {}
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    QuietHoursConfig config,
    bool isStart,
  ) async {
    final current = isStart ? config.startMin : config.endMin;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    final mins = picked.hour * 60 + picked.minute;
    await _updateQuietHours(
      ref,
      isStart ? config.copyWith(startMin: mins) : config.copyWith(endMin: mins),
    );
  }

  Future<void> _requestPermissions(BuildContext context, WidgetRef ref) async {
    bool granted = false;
    try {
      granted = await ref.read(notificationEngineProvider).requestPermissions();
    } catch (_) {}
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Notificações liberadas neste aparelho.'
              : 'Permissão pendente. Você pode liberar nas configurações do sistema.',
        ),
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final backupService = ref.read(backupServiceProvider);
    final jsonText = await backupService.exportToJsonString();

    try {
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = File(p.join(dir.path, 'hub_de_apoio_backup_$ts.json'));
      await file.writeAsString(jsonText);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], subject: 'Backup Hub de Apoio'),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: jsonText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup JSON copiado para a área de transferência.'),
          ),
        );
      }
    }
  }

  Future<void> _showRestoreDialog(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    var mode = BackupImportMode.replace;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Restaurar backup JSON'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cole abaixo o conteúdo do arquivo JSON exportado:'),
                const SizedBox(height: 10),
                TextField(
                  controller: ctrl,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: '{"formatVersion": 1, ...}',
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<BackupImportMode>(
                  segments: const [
                    ButtonSegment(
                      value: BackupImportMode.replace,
                      label: Text('Substituir'),
                    ),
                    ButtonSegment(
                      value: BackupImportMode.mergeLastWriteWins,
                      label: Text('Mesclar'),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => setLocal(() => mode = s.first),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restaurar'),
            ),
          ],
        ),
      ),
    );

    final raw = ctrl.text.trim();
    ctrl.dispose();

    if (confirmed != true || raw.isEmpty) return;

    try {
      final summary = await ref
          .read(backupServiceProvider)
          .importFromJsonString(raw, mode: mode);
      try {
        await ref.read(notificationReconcilerProvider)();
      } catch (_) {}

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Backup restaurado (${summary.modulesImported} módulo(s) e ${summary.settingsImported} ajuste(s)).',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao restaurar backup: $e')),
        );
      }
    }
  }
}
