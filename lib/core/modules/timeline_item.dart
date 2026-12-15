import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Estado de um item na linha do tempo da tela **Hoje**.
sealed class TimelineItemStatus {
  const TimelineItemStatus();
}

final class TimelinePending extends TimelineItemStatus {
  const TimelinePending();
}

final class TimelineDone extends TimelineItemStatus {
  final DateTime at;

  const TimelineDone(this.at);
}

final class TimelineSkipped extends TimelineItemStatus {
  const TimelineSkipped();
}

/// Item unificado exibido na linha do tempo da tela **Hoje**.
class TimelineItem {
  final String id;
  final String moduleId;
  final DateTime? scheduledAt;
  final String title;
  final String subtitle;
  final TimelineItemStatus status;
  final String deepLinkRoute;
  final String primaryActionLabel;
  final Future<void> Function(WidgetRef ref)? onPrimaryAction;
  final Future<void> Function(WidgetRef ref)? onUndoAction;

  const TimelineItem({
    required this.id,
    required this.moduleId,
    required this.scheduledAt,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.deepLinkRoute,
    this.primaryActionLabel = 'Concluir',
    this.onPrimaryAction,
    this.onUndoAction,
  });
}
