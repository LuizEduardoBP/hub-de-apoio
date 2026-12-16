import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../digital_wellbeing_providers.dart';
import '../domain/wellbeing_models.dart';

/// Tela de Pausa Guiada (`/m/digital_wellbeing/pause`).
///
/// Oferece um temporizador suave de respiração/desconexão com tom anti-culpa
/// e registro de pausa concluída ou pulada.
class WellbeingPauseScreen extends ConsumerStatefulWidget {
  final String? sourcePackage;
  final int? initialDurationSec;

  const WellbeingPauseScreen({
    super.key,
    this.sourcePackage,
    this.initialDurationSec,
  });

  @override
  ConsumerState<WellbeingPauseScreen> createState() =>
      _WellbeingPauseScreenState();
}

class _WellbeingPauseScreenState extends ConsumerState<WellbeingPauseScreen> {
  static const List<String> _microActivities = [
    'Inspire devagar por 4 segundos e solte o ar sem pressa.',
    'Olhe para um ponto distante por alguns instantes para relaxar a visão.',
    'Solte os ombros, alongue o pescoço e beba um gole de água.',
  ];

  Timer? _timer;
  int _totalSec = 300;
  int _remainingSec = 300;
  bool _running = false;
  bool _initializedFromSettings = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialDurationSec != null && widget.initialDurationSec! > 0) {
      _totalSec = widget.initialDurationSec!;
      _remainingSec = _totalSec;
      _initializedFromSettings = true;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncFromSettings(int settingsDurationSec) {
    if (_initializedFromSettings) return;
    _initializedFromSettings = true;
    _totalSec = settingsDurationSec.clamp(10, 1800);
    _remainingSec = _totalSec;
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSec <= 1) {
        timer.cancel();
        setState(() {
          _remainingSec = 0;
          _running = false;
        });
        _recordAndClose(PauseOutcome.completed);
      } else {
        setState(() => _remainingSec -= 1);
      }
    });
  }

  Future<void> _recordAndClose(PauseOutcome outcome) async {
    if (_saving) return;
    _timer?.cancel();
    setState(() {
      _running = false;
      _saving = true;
    });

    final elapsed = (_totalSec - _remainingSec).clamp(1, _totalSec);
    final recordedSec = outcome == PauseOutcome.completed
        ? (_remainingSec == 0 ? _totalSec : elapsed)
        : elapsed;

    final trigger = widget.sourcePackage != null
        ? PauseTriggerKind.appOverlay
        : PauseTriggerKind.manual;

    try {
      await ref
          .read(wellbeingDaoProvider)
          .logPause(
            triggerKind: trigger,
            sourcePackage: widget.sourcePackage,
            durationSec: recordedSec,
            outcome: outcome,
          );
      if (mounted) {
        final msg = switch (outcome) {
          PauseOutcome.completed => 'Pausa registrada. Bom descanso!',
          PauseOutcome.extended => 'Tudo bem — mais 10 min no seu ritmo.',
          PauseOutcome.skipped => 'Pausa pulada sem problemas.',
        };
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
        Navigator.of(context).maybePop();
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String _formatClock(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final snapshotAsync = ref.watch(wellbeingDaySnapshotProvider);
    snapshotAsync.whenData((snapshot) {
      _syncFromSettings(snapshot.settings.pauseDurationSec);
    });

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const accent = Color(0xFF7B6EA6);
    final progress = _totalSec > 0 ? 1 - (_remainingSec / _totalSec) : 1.0;
    final tipIndex =
        ((_totalSec - _remainingSec) ~/ 15) % _microActivities.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Pausa Guiada')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: SizedBox(
                  width: 210,
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 210,
                        height: 210,
                        child: CircularProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          strokeWidth: 10,
                          backgroundColor: accent.withValues(alpha: 0.14),
                          valueColor: const AlwaysStoppedAnimation(accent),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatClock(_remainingSec),
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _running
                                ? 'Respire no seu ritmo'
                                : 'Pronto quando quiser',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.spa_outlined, color: accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _microActivities[tipIndex],
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _saving ? null : _toggleTimer,
                icon: Icon(
                  _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(_running ? 'Pausar contagem' : 'Iniciar pausa'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => _recordAndClose(PauseOutcome.skipped),
                      child: const Text('Agora não'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: _saving
                          ? null
                          : () => _recordAndClose(PauseOutcome.completed),
                      child: const Text('Concluir pausa'),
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
}
