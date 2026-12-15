import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/notifications/quiet_hours.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/workout_models.dart';
import '../workouts_providers.dart';

/// Formulário de criação/edição de plano de treino.
class WorkoutFormScreen extends ConsumerStatefulWidget {
  final String? planId;

  const WorkoutFormScreen({super.key, this.planId});

  @override
  ConsumerState<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends ConsumerState<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '30');

  String _modality = kDefaultWorkoutModalities.first;
  WorkoutGoalKind _goalKind = WorkoutGoalKind.weeklyCount;
  int _weekdaysMask = WorkoutWeekdayMask.fromWeekdays([
    DateTime.monday,
    DateTime.wednesday,
    DateTime.friday,
  ]);
  int _weeklyTargetCount = 3;
  int? _reminderTimeMin;
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.planId != null) {
      _loadExisting(widget.planId!);
    }
  }

  Future<void> _loadExisting(String id) async {
    setState(() => _loading = true);
    final plan = await ref.read(workoutsDaoProvider).getPlanById(id);
    if (plan != null && mounted) {
      _nameCtrl.text = plan.name;
      _durationCtrl.text = plan.targetDurationMin.toString();
      _modality = plan.modality;
      _goalKind = WorkoutGoalKind.fromCode(plan.goalKind);
      if (plan.weekdaysMask != null) _weekdaysMask = plan.weekdaysMask!;
      if (plan.weeklyTargetCount != null) {
        _weeklyTargetCount = plan.weeklyTargetCount!;
      }
      _reminderTimeMin = plan.reminderTimeMin;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.planId != null;
    final theme = Theme.of(context);

    final modalities = {...kDefaultWorkoutModalities, _modality}.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar plano' : 'Novo plano de treino'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nome do plano *',
                      hintText: 'Ex.: Caminhada leve, Musculação',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Informe o nome do plano.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<String>(
                          value: _modality,
                          decoration: const InputDecoration(
                            labelText: 'Modalidade',
                          ),
                          items: [
                            for (final m in modalities)
                              DropdownMenuItem(value: m, child: Text(m)),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _modality = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _durationCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Duração (min)',
                          ),
                          validator: (v) {
                            final min = int.tryParse(v ?? '');
                            if (min == null || min <= 0) {
                              return 'Valor inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Frequência',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final kind in WorkoutGoalKind.values)
                        ChoiceChip(
                          label: Text(kind.label),
                          selected: _goalKind == kind,
                          onSelected: (_) => setState(() => _goalKind = kind),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _goalKind.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_goalKind == WorkoutGoalKind.weekdays)
                    Wrap(
                      spacing: 6,
                      children: [
                        for (var d = 1; d <= 7; d++)
                          FilterChip(
                            label: Text(WorkoutWeekdayMask.shortLabels[d]!),
                            selected: WorkoutWeekdayMask.containsWeekday(
                              _weekdaysMask,
                              d,
                            ),
                            onSelected: (_) {
                              final next = WorkoutWeekdayMask.toggleWeekday(
                                _weekdaysMask,
                                d,
                              );
                              if (next != 0) {
                                setState(() => _weekdaysMask = next);
                              }
                            },
                          ),
                      ],
                    )
                  else
                    Card(
                      child: ListTile(
                        title: const Text('Quantas vezes por semana?'),
                        trailing: DropdownButton<int>(
                          value: _weeklyTargetCount,
                          underline: const SizedBox.shrink(),
                          items: [
                            for (var i = 1; i <= 7; i++)
                              DropdownMenuItem(
                                value: i,
                                child: Text('${i}x / semana'),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _weeklyTargetCount = v);
                            }
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Lembrete pré-treino'),
                          subtitle: Text(
                            _reminderTimeMin != null
                                ? 'Aviso contextual às ${QuietHoursConfig.formatMinutes(_reminderTimeMin!)}'
                                : 'Opcional (sempre respeita o Horário de Silêncio)',
                          ),
                          value: _reminderTimeMin != null,
                          onChanged: (enabled) {
                            setState(() {
                              _reminderTimeMin = enabled ? 18 * 60 : null;
                            });
                          },
                        ),
                        if (_reminderTimeMin != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            title: const Text('Horário do lembrete'),
                            trailing: Text(
                              QuietHoursConfig.formatMinutes(_reminderTimeMin!),
                              style: theme.textTheme.titleSmall,
                            ),
                            onTap: _pickReminderTime,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      _saving
                          ? 'Salvando...'
                          : (isEditing ? 'Salvar alterações' : 'Salvar plano'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _pickReminderTime() async {
    final current = _reminderTimeMin ?? 18 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() => _reminderTimeMin = picked.hour * 60 + picked.minute);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final duration = int.tryParse(_durationCtrl.text.trim()) ?? 30;
      await ref
          .read(workoutsDaoProvider)
          .savePlan(
            id: widget.planId,
            name: _nameCtrl.text,
            modality: _modality,
            goalKind: _goalKind,
            weekdaysMask: _weekdaysMask,
            weeklyTargetCount: _weeklyTargetCount,
            targetDurationMin: duration,
            reminderTimeMin: _reminderTimeMin,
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

/// Bottom sheet de check-in rápido de treino (duração real, esforço gentil 1..5 e nota).
Future<void> showWorkoutCheckInSheet(
  BuildContext context,
  WidgetRef ref, {
  WorkoutPlan? plan,
}) async {
  var modality = plan?.modality ?? kDefaultWorkoutModalities.first;
  final durationCtrl = TextEditingController(
    text: (plan?.targetDurationMin ?? 30).toString(),
  );
  final notesCtrl = TextEditingController();
  var effort = EffortRpe.moderate;

  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              plan != null ? 'Registrar ${plan.name}' : 'Registrar treino',
              style: Theme.of(
                ctx,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            if (plan == null) ...[
              DropdownButtonFormField<String>(
                value: modality,
                decoration: const InputDecoration(labelText: 'Modalidade'),
                items: [
                  for (final m in kDefaultWorkoutModalities)
                    DropdownMenuItem(value: m, child: Text(m)),
                ],
                onChanged: (v) {
                  if (v != null) setLocal(() => modality = v);
                },
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: durationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Duração real (minutos)',
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Como você se sentiu?',
              style: Theme.of(ctx).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final rpe in EffortRpe.values)
                  ChoiceChip(
                    label: Text(rpe.label),
                    selected: effort == rpe,
                    onSelected: (_) => setLocal(() => effort = rpe),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Nota rápida (opcional)',
                hintText: 'Ex.: Ritmo confortável no parque',
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.check_rounded),
              label: const Text('Concluir treino'),
            ),
          ],
        ),
      ),
    ),
  );

  final duration = int.tryParse(durationCtrl.text.trim()) ?? 30;
  final notes = notesCtrl.text.trim();
  durationCtrl.dispose();
  notesCtrl.dispose();

  if (confirmed != true) return;

  HapticFeedback.lightImpact();
  final dao = ref.read(workoutsDaoProvider);
  final logId = await dao.logWorkout(
    planId: plan?.id,
    modality: modality,
    durationMin: duration,
    effortRpe: effort.value,
    notes: notes.isEmpty ? null : notes,
  );
  try {
    await ref.read(notificationReconcilerProvider)();
  } catch (_) {}

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Treino de $modality registrado!'),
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
