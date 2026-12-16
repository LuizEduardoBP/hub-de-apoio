import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../database/app_database.dart';
import 'timeline_item.dart';

export 'timeline_item.dart';

enum ModuleCategory { health, habits, wellbeing }

enum NotificationProfile { critical, gentle, contextual }

enum BackupImportMode { replace, mergeLastWriteWins }

/// Intenção de agendamento emitida por um módulo para o [NotificationEngine].
class NotificationIntent {
  final String moduleId;
  final String entityId;

  /// Chave idempotente no formato `med:<scheduleId>:2026-12-15T08:00`.
  final String occurrenceKey;
  final NotificationProfile profile;
  final DateTime scheduledFor;
  final String title;
  final String body;
  final String deepLinkRoute;
  final List<String> actionIds;
  final Map<String, Object?> payload;

  const NotificationIntent({
    required this.moduleId,
    required this.entityId,
    required this.occurrenceKey,
    required this.profile,
    required this.scheduledFor,
    required this.title,
    required this.body,
    required this.deepLinkRoute,
    this.actionIds = const [],
    this.payload = const {},
  });
}

/// Metadados de módulos planejados para fases futuras exibidos no Catálogo.
class UpcomingModuleInfo {
  final String id;
  final String name;
  final String shortDescription;
  final IconData icon;
  final Color accentColor;
  final ModuleCategory category;
  final String phaseLabel;

  const UpcomingModuleInfo({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.icon,
    required this.accentColor,
    required this.category,
    required this.phaseLabel,
  });
}

/// Contrato único de todo módulo plugável do Hub de Apoio.
abstract interface class AppModule {
  String get id;
  String get name;
  String get shortDescription;
  IconData get icon;
  Color get accentColor;
  ModuleCategory get category;
  bool get defaultEnabled;
  int get defaultSortOrder;

  /// Rotas sob `/m/<id>/...` registradas no `go_router`.
  List<RouteBase> buildRoutes();

  /// Stream reativa dos itens do módulo para a linha do tempo da tela **Hoje**.
  Stream<List<TimelineItem>> watchTodayItems(Ref ref, DateTime day);

  /// Card de resumo exibido na parte superior da tela **Hoje**.
  Widget? buildTodaySummaryCard(BuildContext context, WidgetRef ref);

  /// Constrói intenções de notificação dentro da janela `[from, to]`.
  Future<List<NotificationIntent>> buildUpcomingNotifications(
    Ref ref, {
    required DateTime from,
    required DateTime to,
  });

  /// Trata ações rápidas disparadas na bandeja de notificações (foreground ou background).
  Future<void> handleNotificationAction(
    AppDatabase db, {
    required String actionId,
    required Map<String, Object?> payload,
  });

  /// Exporta dados do módulo para o envelope de backup JSON.
  Future<Map<String, Object?>> exportData(AppDatabase db);

  /// Importa dados do módulo a partir do envelope de backup JSON.
  Future<void> importData(
    AppDatabase db,
    Map<String, Object?> data, {
    required BackupImportMode mode,
  });

  /// Hook chamado pelo [ModuleRegistry] quando o módulo é desativado pelo usuário.
  ///
  /// Útil para interromper serviços nativos em segundo plano sem apagar histórico.
  Future<void> onModuleDisabled();
}
