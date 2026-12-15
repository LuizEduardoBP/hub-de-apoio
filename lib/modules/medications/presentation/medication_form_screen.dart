import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/modules/app_module.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/medication_models.dart';
import '../domain/schedule_calculator.dart';
import '../medications_providers.dart';

/// Formulário progressivo de cadastro/edição de medicamento.
///
/// Apenas Nome, Dosagem e Quando tomar são visíveis por padrão;
/// Instrução, Estoque, Perfil de notificação e Notas ficam em seção colapsada.
class MedicationFormScreen extends ConsumerStatefulWidget {
  final String? medicationId;

  const MedicationFormScreen({super.key, this.medicationId});

  @override
  ConsumerState<MedicationFormScreen> createState() =>
      _MedicationFormScreenState();
}

class _MedicationFormScreenState extends ConsumerState<MedicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _stockQtyCtrl = TextEditingController(text: '30');
  final _stockThresholdCtrl = TextEditingController(text: '5');
  final _intervalHoursCtrl = TextEditingController(text: '8');
  final _cycleDaysCtrl = TextEditingController(text: '7');

  DosageUnit _dosageUnit = DosageUnit.tablet;
  MedicationInstruction _instruction = MedicationInstruction.free;
  MedicationScheduleKind _scheduleKind = MedicationScheduleKind.fixedTimes;
  NotificationProfile _profile = NotificationProfile.critical;
  String _colorToken = 'sage';
  bool _stockEnabled = false;
  int _weekdaysMask = WeekdayMask.all;
  List<TimeOfDay> _times = const [TimeOfDay(hour: 8, minute: 0)];
  DateTime _startDate = DateTime.now();
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.medicationId != null) {
      _loadExisting(widget.medicationId!);
    }
  }

  Future<void> _loadExisting(String id) async {
    setState(() => _loading = true);
    final item = await ref
        .read(medicationsDaoProvider)
        .getMedicationWithSchedules(id);
    if (item != null && mounted) {
      final med = item.medication;
      _nameCtrl.text = med.name;
      _dosageCtrl.text = formatAmount(med.dosageAmount);
      _dosageUnit = DosageUnit.fromCode(med.dosageUnit);
      _instruction = MedicationInstruction.fromCode(med.instruction);
      _notesCtrl.text = med.notes ?? '';
      _colorToken = med.colorToken;
      _stockEnabled = med.stockEnabled;
      _stockQtyCtrl.text = formatAmount(med.stockQuantity);
      _stockThresholdCtrl.text = formatAmount(med.stockLowThreshold);

      if (item.schedules.isNotEmpty) {
        final s = item.schedules.first;
        _scheduleKind = MedicationScheduleKind.fromCode(s.scheduleKind);
        _profile = s.notificationProfile == NotificationProfile.gentle.name
            ? NotificationProfile.gentle
            : NotificationProfile.critical;
        _weekdaysMask = s.weekdaysMask ?? WeekdayMask.all;
        _startDate = parseIsoDate(s.startDate);
        if (s.intervalHours != null) {
          _intervalHoursCtrl.text = s.intervalHours.toString();
        }
        if (s.cycleDays != null) {
          _cycleDaysCtrl.text = s.cycleDays.toString();
        }
        final parsed = MedicationScheduleCalculator.parseTimes(s.timesJson);
        if (parsed.isNotEmpty) {
          _times = [for (final (h, m) in parsed) TimeOfDay(hour: h, minute: m)];
        }
      }
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _notesCtrl.dispose();
    _stockQtyCtrl.dispose();
    _stockThresholdCtrl.dispose();
    _intervalHoursCtrl.dispose();
    _cycleDaysCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.medicationId != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar remédio' : 'Novo remédio'),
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
                      labelText: 'Nome do medicamento *',
                      hintText: 'Ex.: Losartana, Vitamina D',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Informe o nome do medicamento.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _dosageCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Dosagem *',
                            hintText: 'Ex.: 50',
                          ),
                          validator: (v) {
                            final parsed = double.tryParse(
                              (v ?? '').replaceAll(',', '.'),
                            );
                            if (parsed == null || parsed <= 0) {
                              return 'Informe um valor válido.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<DosageUnit>(
                          value: _dosageUnit,
                          decoration: const InputDecoration(
                            labelText: 'Unidade',
                          ),
                          items: [
                            for (final unit in DosageUnit.values)
                              DropdownMenuItem(
                                value: unit,
                                child: Text(unit.label),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _dosageUnit = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Quando tomar',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final kind in MedicationScheduleKind.values)
                        ChoiceChip(
                          label: Text(kind.label),
                          selected: _scheduleKind == kind,
                          onSelected: (_) =>
                              setState(() => _scheduleKind = kind),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _scheduleKind.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildScheduleFields(theme),
                  const SizedBox(height: 20),
                  Card(
                    child: ExpansionTile(
                      shape: const Border(),
                      title: const Text('Mais detalhes (opcional)'),
                      subtitle: const Text(
                        'Instrução de uso, estoque, alerta e observações',
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        DropdownButtonFormField<MedicationInstruction>(
                          value: _instruction,
                          decoration: const InputDecoration(
                            labelText: 'Instrução de uso',
                          ),
                          items: [
                            for (final inst in MedicationInstruction.values)
                              DropdownMenuItem(
                                value: inst,
                                child: Text(inst.label),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _instruction = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Controlar estoque'),
                          subtitle: const Text(
                            'Avisa quando estiver perto de acabar',
                          ),
                          value: _stockEnabled,
                          onChanged: (v) => setState(() => _stockEnabled = v),
                        ),
                        if (_stockEnabled) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _stockQtyCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Quantidade atual',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _stockThresholdCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Avisar quando <=',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        DropdownButtonFormField<NotificationProfile>(
                          value: _profile,
                          decoration: const InputDecoration(
                            labelText: 'Perfil da notificação',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: NotificationProfile.critical,
                              child: Text('Crítico (fura Horário de Silêncio)'),
                            ),
                            DropdownMenuItem(
                              value: NotificationProfile.gentle,
                              child: Text('Gentil (respeita silêncio)'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _profile = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 8,
                            children: [
                              for (final entry
                                  in MedicationColors.palette.entries)
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _colorToken = entry.key),
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: entry.value,
                                    child: _colorToken == entry.key
                                        ? const Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Observações',
                            hintText: 'Ex.: Tomar com um copo cheio de água',
                          ),
                        ),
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
                          : (isEditing
                                ? 'Salvar alterações'
                                : 'Salvar remédio'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildScheduleFields(ThemeData theme) {
    if (_scheduleKind == MedicationScheduleKind.asNeeded) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.touch_app_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Nenhum alarme será agendado. Você poderá registrar a dose em 1 toque sempre que usar.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_scheduleKind == MedicationScheduleKind.intervalHours) ...[
          TextFormField(
            controller: _intervalHoursCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Intervalo em horas *',
              hintText: 'Ex.: 8 (a cada 8 horas)',
            ),
            validator: (v) {
              final h = int.tryParse(v ?? '');
              if (h == null || h <= 0 || h > 168) {
                return 'Informe um intervalo entre 1 e 168 horas.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
        ],
        if (_scheduleKind == MedicationScheduleKind.specificWeekdays) ...[
          Wrap(
            spacing: 6,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(WeekdayMask.shortLabels[d]!),
                  selected: WeekdayMask.containsWeekday(_weekdaysMask, d),
                  onSelected: (_) {
                    final next = WeekdayMask.toggleWeekday(_weekdaysMask, d);
                    if (next != 0) {
                      setState(() => _weekdaysMask = next);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (_scheduleKind == MedicationScheduleKind.tempCycleDays) ...[
          TextFormField(
            controller: _cycleDaysCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Duração do tratamento (dias) *',
              hintText: 'Ex.: 7',
            ),
            validator: (v) {
              final d = int.tryParse(v ?? '');
              if (d == null || d <= 0 || d > 365) {
                return 'Informe entre 1 e 365 dias.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _scheduleKind == MedicationScheduleKind.intervalHours
                  ? 'Horário da primeira dose'
                  : 'Horários do dia',
              style: theme.textTheme.labelLarge,
            ),
            TextButton.icon(
              onPressed: _addTime,
              icon: const Icon(Icons.add_alarm_rounded, size: 18),
              label: Text(
                _scheduleKind == MedicationScheduleKind.intervalHours
                    ? 'Alterar'
                    : 'Adicionar horário',
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _times.length; i++)
              InputChip(
                label: Text(_formatTimeOfDay(_times[i])),
                onPressed: () => _pickTimeAt(i),
                onDeleted: _times.length > 1
                    ? () => setState(() => _times = [..._times]..removeAt(i))
                    : null,
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _times.isNotEmpty
          ? _times.last
          : const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) return;
    setState(() {
      if (_scheduleKind == MedicationScheduleKind.intervalHours) {
        _times = [picked];
      } else {
        _times = [..._times, picked];
      }
    });
  }

  Future<void> _pickTimeAt(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _times[index],
    );
    if (picked == null) return;
    setState(() {
      final copy = [..._times];
      copy[index] = picked;
      _times = copy;
    });
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final dosage = double.parse(_dosageCtrl.text.trim().replaceAll(',', '.'));
      final stockQty =
          double.tryParse(_stockQtyCtrl.text.trim().replaceAll(',', '.')) ?? 0;
      final stockThreshold =
          double.tryParse(
            _stockThresholdCtrl.text.trim().replaceAll(',', '.'),
          ) ??
          0;
      final intervalHours =
          _scheduleKind == MedicationScheduleKind.intervalHours
          ? int.tryParse(_intervalHoursCtrl.text.trim())
          : null;
      final cycleDays = _scheduleKind == MedicationScheduleKind.tempCycleDays
          ? int.tryParse(_cycleDaysCtrl.text.trim())
          : null;

      final timesList = _scheduleKind == MedicationScheduleKind.asNeeded
          ? <String>[]
          : [for (final t in _times) _formatTimeOfDay(t)];

      final dao = ref.read(medicationsDaoProvider);
      await dao.saveMedicationWithSchedule(
        medicationId: widget.medicationId,
        name: _nameCtrl.text,
        dosageAmount: dosage,
        dosageUnit: _dosageUnit,
        instruction: _instruction,
        notes: _notesCtrl.text,
        colorToken: _colorToken,
        stockEnabled: _stockEnabled,
        stockQuantity: stockQty,
        stockLowThreshold: stockThreshold,
        scheduleKind: _scheduleKind,
        timesJson: jsonEncode(timesList),
        intervalHours: intervalHours,
        weekdaysMask: _scheduleKind == MedicationScheduleKind.specificWeekdays
            ? _weekdaysMask
            : null,
        startDate: formatIsoDate(_startDate),
        cycleDays: cycleDays,
        notificationProfile: _profile,
      );

      // Reconcilia agendamentos no motor central após salvar.
      await ref.read(notificationReconcilerProvider)();
    } catch (_) {
      // Se reconciliação falhar em ambiente sem plugin nativo, não impede o save.
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        context.pop();
      }
    }
  }
}
