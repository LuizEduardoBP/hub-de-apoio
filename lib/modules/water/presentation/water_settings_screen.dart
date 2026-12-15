import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/notifications/quiet_hours.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/water_models.dart';
import '../water_providers.dart';

/// Tela de configurações do Módulo Água (meta, janela acordada, lembretes e recipientes).
class WaterSettingsScreen extends ConsumerStatefulWidget {
  const WaterSettingsScreen({super.key});

  @override
  ConsumerState<WaterSettingsScreen> createState() =>
      _WaterSettingsScreenState();
}

class _WaterSettingsScreenState extends ConsumerState<WaterSettingsScreen> {
  final _goalCtrl = TextEditingController(text: '2000');
  int _wakeMin = 8 * 60;
  int _sleepMin = 22 * 60;
  int _intervalMin = 120;
  bool _silenceWhenGoalMet = true;
  List<WaterContainer> _containers = const [];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dao = ref.read(waterDaoProvider);
    final settings = await dao.getOrCreateSettings();
    final containers = await dao.getContainers();
    if (!mounted) return;
    setState(() {
      _goalCtrl.text = settings.dailyGoalMl.toString();
      _wakeMin = settings.wakeTimeMin;
      _sleepMin = settings.sleepTimeMin;
      _intervalMin = settings.reminderIntervalMin;
      _silenceWhenGoalMet = settings.silenceWhenGoalMet;
      _containers = containers;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _goalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurar Água')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                TextField(
                  controller: _goalCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Meta diária (ml)',
                    hintText: 'Ex.: 2000',
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Início da janela acordada'),
                        trailing: Text(
                          QuietHoursConfig.formatMinutes(_wakeMin),
                          style: theme.textTheme.titleSmall,
                        ),
                        onTap: () => _pickTime(isWake: true),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: const Text('Fim da janela acordada'),
                        trailing: Text(
                          QuietHoursConfig.formatMinutes(_sleepMin),
                          style: theme.textTheme.titleSmall,
                        ),
                        onTap: () => _pickTime(isWake: false),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: const Text('Intervalo dos lembretes'),
                        trailing: DropdownButton<int>(
                          value: [60, 90, 120, 180].contains(_intervalMin)
                              ? _intervalMin
                              : 120,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 60, child: Text('1 hora')),
                            DropdownMenuItem(
                              value: 90,
                              child: Text('1h 30min'),
                            ),
                            DropdownMenuItem(
                              value: 120,
                              child: Text('2 horas'),
                            ),
                            DropdownMenuItem(
                              value: 180,
                              child: Text('3 horas'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _intervalMin = v);
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Silenciar ao bater a meta'),
                        subtitle: const Text(
                          'Cancela lembretes restantes do dia quando atingir 100%',
                        ),
                        value: _silenceWhenGoalMet,
                        onChanged: (v) =>
                            setState(() => _silenceWhenGoalMet = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recipientes rápidos',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showAddContainerDialog,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Adicionar'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (final c in _containers)
                        ListTile(
                          leading: Icon(
                            WaterContainerIcon.fromKey(c.iconKey).icon,
                          ),
                          title: Text(c.label),
                          subtitle: Text('${c.volumeMl} ml'),
                          trailing: _containers.length > 1
                              ? IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    await ref
                                        .read(waterDaoProvider)
                                        .deleteContainer(c.id);
                                    await _load();
                                  },
                                )
                              : null,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_saving ? 'Salvando...' : 'Salvar ajustes'),
                ),
              ],
            ),
    );
  }

  Future<void> _pickTime({required bool isWake}) async {
    final current = isWake ? _wakeMin : _sleepMin;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    final mins = picked.hour * 60 + picked.minute;
    setState(() {
      if (isWake) {
        _wakeMin = mins;
      } else {
        _sleepMin = mins;
      }
    });
  }

  Future<void> _showAddContainerDialog() async {
    final labelCtrl = TextEditingController();
    final volCtrl = TextEditingController(text: '250');
    var iconKey = WaterContainerIcon.glass.key;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Novo recipiente'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nome (ex.: Garrafinha)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: volCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Volume (ml)'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: iconKey,
                decoration: const InputDecoration(labelText: 'Ícone'),
                items: [
                  for (final i in WaterContainerIcon.values)
                    DropdownMenuItem(value: i.key, child: Text(i.label)),
                ],
                onChanged: (v) {
                  if (v != null) setLocal(() => iconKey = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final vol = int.tryParse(volCtrl.text.trim()) ?? 250;
      final name = labelCtrl.text.trim().isEmpty
          ? 'Recipiente'
          : labelCtrl.text.trim();
      await ref
          .read(waterDaoProvider)
          .saveContainer(label: name, volumeMl: vol, iconKey: iconKey);
      await _load();
    }

    labelCtrl.dispose();
    volCtrl.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final goal = int.tryParse(_goalCtrl.text.trim()) ?? 2000;
      await ref
          .read(waterDaoProvider)
          .saveSettings(
            dailyGoalMl: goal,
            wakeTimeMin: _wakeMin,
            sleepTimeMin: _sleepMin,
            reminderIntervalMin: _intervalMin,
            silenceWhenGoalMet: _silenceWhenGoalMet,
          );
      try {
        await ref.read(notificationReconcilerProvider)();
      } catch (_) {}
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        context.pop();
      }
    }
  }
}
