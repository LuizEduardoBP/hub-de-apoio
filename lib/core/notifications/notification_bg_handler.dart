import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../database/app_database.dart';
import '../modules/app_module.dart';

/// Fábrica de módulos usada pelo isolate de background para despachar ações
/// sem violar o desacoplamento `core/* -> modules/*`.
typedef BackgroundModuleResolver = AppModule? Function(String moduleId);

BackgroundModuleResolver? _backgroundResolver;

/// Registra o resolvedor de módulos no ponto de composição (`bootstrap.dart`).
void registerBackgroundModuleResolver(BackgroundModuleResolver resolver) {
  _backgroundResolver = resolver;
}

/// Callback top-level executado pelo sistema operacional quando o usuário toca
/// em uma ação rápida (*Tomei / Adiar 15 min / Pular*) com o app em segundo
/// plano ou encerrado.
@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();

  final rawPayload = response.payload;
  final actionId = response.actionId;
  if (rawPayload == null ||
      rawPayload.isEmpty ||
      actionId == null ||
      actionId.isEmpty) {
    return;
  }

  final decoded = jsonDecode(rawPayload);
  if (decoded is! Map) return;
  final payload = decoded.map((k, v) => MapEntry(k.toString(), v));

  final moduleId = payload['moduleId'] as String?;
  final occurrenceKey = payload['occurrenceKey'] as String?;
  if (moduleId == null) return;

  final module = _backgroundResolver?.call(moduleId);
  if (module == null) return;

  final db = AppDatabase();
  try {
    await module.handleNotificationAction(
      db,
      actionId: actionId,
      payload: payload,
    );
    if (occurrenceKey != null) {
      await db.markNotificationStatus(occurrenceKey, 'acted');
    }
  } finally {
    await db.close();
  }
}
