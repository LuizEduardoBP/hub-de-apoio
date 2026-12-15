import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/medical_report_generator.dart';
import '../medications_providers.dart';

/// Tela de relatório exportável de medicamentos para levar à consulta médica.
class MedicalReportScreen extends ConsumerStatefulWidget {
  const MedicalReportScreen({super.key});

  @override
  ConsumerState<MedicalReportScreen> createState() =>
      _MedicalReportScreenState();
}

class _MedicalReportScreenState extends ConsumerState<MedicalReportScreen> {
  int _days = 30;
  String? _reportText;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    setState(() => _loading = true);
    final dao = ref.read(medicationsDaoProvider);
    final now = DateTime.now();
    final from = now.subtract(Duration(days: _days));
    final items = await dao.getActiveMedicationsWithSchedules();
    final logs = await dao.getLogsInRange(from: from, to: now);

    final text = MedicalReportGenerator.generateTextReport(
      medications: [for (final i in items) i.medication],
      schedules: [for (final i in items) ...i.schedules],
      logs: logs,
      from: from,
      to: now,
    );

    if (mounted) {
      setState(() {
        _reportText = text;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatório para consulta'),
        actions: [
          IconButton(
            tooltip: 'Copiar relatório',
            icon: const Icon(Icons.copy_outlined),
            onPressed: _reportText == null
                ? null
                : () async {
                    await Clipboard.setData(ClipboardData(text: _reportText!));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Relatório copiado para a área de transferência.',
                          ),
                        ),
                      );
                    }
                  },
          ),
          IconButton(
            tooltip: 'Compartilhar',
            icon: const Icon(Icons.share_outlined),
            onPressed: _reportText == null
                ? null
                : () => SharePlus.instance.share(
                    ShareParams(
                      text: _reportText!,
                      subject: 'Relatório de Medicamentos — Hub de Apoio',
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 7, label: Text('7 dias')),
                ButtonSegment(value: 30, label: Text('30 dias')),
                ButtonSegment(value: 90, label: Text('90 dias')),
              ],
              selected: {_days},
              onSelectionChanged: (selection) {
                setState(() => _days = selection.first);
                _generate();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SelectableText(
                          _reportText ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
