import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import '../database/uuid_v7.dart';
import '../modules/app_module.dart';
import '../modules/module_registry.dart';
import 'notification_bg_handler.dart';
import 'notification_gateway.dart';
import 'quiet_hours.dart';

/// Orçamento de slots pendentes no OS (reserva 4 slots do teto de 64 do iOS
/// para snoozes imediatos e alertas contextuais).
const int kMaxPendingNotificationSlots = 60;

/// Janela deslizante padrão de agendamento futuro.
const Duration kReconcileHorizon = Duration(days: 7);

/// Resultado de uma reconciliação de agenda para auditoria e testes.
class ReconcileResult {
  final int scheduledCount;
  final int newlyScheduled;
  final int canceledCount;

  const ReconcileResult({
    required this.scheduledCount,
    required this.newlyScheduled,
    required this.canceledCount,
  });
}

/// Motor central de notificações do Hub de Apoio.
class NotificationEngine {
  final AppDatabase db;
  final ModuleRegistry registry;
  final NotificationGateway gateway;
  final void Function(String deepLinkRoute)? onDeepLink;

  static bool _timezoneReady = false;

  NotificationEngine({
    required this.db,
    required this.registry,
    required this.gateway,
    this.onDeepLink,
  });

  /// Inicializa fusos horários e registra canais/callbacks de notificação.
  Future<void> initialize() async {
    await ensureTimezoneInitialized();
    await gateway.initialize(
      onForegroundResponse: _handleForegroundResponse,
      onBackgroundResponse: notificationTapBackground,
    );
  }

  static Future<void> ensureTimezoneInitialized() async {
    if (_timezoneReady) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    _timezoneReady = true;
  }

  Future<bool> requestPermissions() => gateway.requestPermissions();

  Future<bool> hasNotificationPermission() =>
      gateway.hasNotificationPermission();

  Future<bool> canScheduleExactAlarms() => gateway.canScheduleExactAlarms();

  Future<QuietHoursConfig> loadQuietHours() async {
    final json = await db.getSettingJson(QuietHoursConfig.settingKey);
    return QuietHoursConfig.fromJson(json);
  }

  Future<void> saveQuietHours(QuietHoursConfig config) async {
    await db.putSettingJson(QuietHoursConfig.settingKey, config.toJson());
  }

  /// Seleciona e prioriza até [maxSlots] notificações futuras aplicando
  /// Horário de Silêncio (Crítico fura; Gentil e Contextual respeitam).
  static List<NotificationIntent> planSlots(
    List<NotificationIntent> rawIntents,
    QuietHoursConfig quietHours, {
    required DateTime now,
    int maxSlots = kMaxPendingNotificationSlots,
  }) {
    // Deduplica por occurrenceKey mantendo o primeiro encontrado.
    final deduped = <String, NotificationIntent>{};
    for (final intent in rawIntents) {
      if (!intent.scheduledFor.isAfter(now)) continue;
      if (!quietHours.shouldAllow(intent.profile, intent.scheduledFor)) {
        continue;
      }
      deduped.putIfAbsent(intent.occurrenceKey, () => intent);
    }

    int priorityOf(NotificationProfile profile) => switch (profile) {
      NotificationProfile.critical => 0,
      NotificationProfile.gentle => 1,
      NotificationProfile.contextual => 2,
    };

    final sorted = deduped.values.toList()
      ..sort((a, b) {
        final byPriority = priorityOf(
          a.profile,
        ).compareTo(priorityOf(b.profile));
        if (byPriority != 0) return byPriority;
        return a.scheduledFor.compareTo(b.scheduledFor);
      });

    if (sorted.length <= maxSlots) return sorted;
    return sorted.sublist(0, maxSlots);
  }

  /// Gera um ID inteiro positivo de 31 bits determinístico para [occurrenceKey].
  static int deterministicNotificationId(String occurrenceKey) {
    // FNV-1a 32-bit truncado para 31 bits positivos (faixa 1..0x7EFFFFFF).
    var hash = 0x811c9dc5;
    for (final unit in occurrenceKey.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    final positive = hash & 0x7EFFFFFF;
    return positive == 0 ? 1 : positive;
  }

  /// Reconcilia a agenda de notificações de todos os módulos ativos.
  Future<ReconcileResult> reconcileSchedule(
    Ref ref, {
    DateTime? now,
    Duration horizon = kReconcileHorizon,
    int maxSlots = kMaxPendingNotificationSlots,
  }) async {
    final anchor = now ?? DateTime.now();
    final to = anchor.add(horizon);
    final quietHours = await loadQuietHours();
    final enabledModules = await registry.getEnabledModules(db);

    final collected = <NotificationIntent>[];
    for (final module in enabledModules) {
      final intents = await module.buildUpcomingNotifications(
        ref,
        from: anchor,
        to: to,
      );
      collected.addAll(intents);
    }

    return reconcileIntents(
      collected,
      quietHours: quietHours,
      now: anchor,
      maxSlots: maxSlots,
    );
  }

  /// Executa o diff de [rawIntents] contra `scheduled_notifications_index`.
  Future<ReconcileResult> reconcileIntents(
    List<NotificationIntent> rawIntents, {
    required QuietHoursConfig quietHours,
    required DateTime now,
    int maxSlots = kMaxPendingNotificationSlots,
  }) async {
    final planned = planSlots(
      rawIntents,
      quietHours,
      now: now,
      maxSlots: maxSlots,
    );

    final desiredByKey = {for (final i in planned) i.occurrenceKey: i};
    final existing = await db.getScheduledNotifications(status: 'scheduled');
    final existingByKey = {for (final row in existing) row.occurrenceKey: row};

    var canceledCount = 0;
    for (final row in existing) {
      final desired = desiredByKey[row.occurrenceKey];
      final desiredEpoch = desired?.scheduledFor.toUtc().millisecondsSinceEpoch;
      if (desired == null || desiredEpoch != row.scheduledFor) {
        await gateway.cancel(row.osNotificationId);
        await db.deleteScheduledNotificationById(row.osNotificationId);
        canceledCount++;
      }
    }

    var newlyScheduled = 0;
    for (final intent in planned) {
      final current = existingByKey[intent.occurrenceKey];
      final targetEpoch = intent.scheduledFor.toUtc().millisecondsSinceEpoch;
      if (current != null && current.scheduledFor == targetEpoch) {
        continue;
      }

      final osId = deterministicNotificationId(intent.occurrenceKey);
      final payloadMap = <String, Object?>{
        ...intent.payload,
        'moduleId': intent.moduleId,
        'entityId': intent.entityId,
        'occurrenceKey': intent.occurrenceKey,
        'deepLinkRoute': intent.deepLinkRoute,
        'scheduledAtMs': targetEpoch,
      };
      final payloadJson = jsonEncode(payloadMap);

      await gateway.schedule(
        id: osId,
        scheduledFor: intent.scheduledFor,
        profile: intent.profile,
        title: intent.title,
        body: intent.body,
        payloadJson: payloadJson,
        actionIds: intent.actionIds,
      );

      await db.upsertScheduledNotification(
        ScheduledNotificationsIndexCompanion.insert(
          osNotificationId: Value(osId),
          moduleId: intent.moduleId,
          entityId: intent.entityId,
          occurrenceKey: intent.occurrenceKey,
          profile: intent.profile.name,
          scheduledFor: targetEpoch,
          status: const Value('scheduled'),
          payloadJson: Value(payloadJson),
          updatedAt: Value(nowUtcEpochMs()),
        ),
      );
      newlyScheduled++;
    }

    return ReconcileResult(
      scheduledCount: planned.length,
      newlyScheduled: newlyScheduled,
      canceledCount: canceledCount,
    );
  }

  /// Agenda um adiamento (snooze) único usando faixa reservada fora dos 60 slots.
  Future<void> scheduleSnooze({
    required String moduleId,
    required String entityId,
    required String title,
    required String body,
    required String deepLinkRoute,
    required Map<String, Object?> payload,
    Duration delay = const Duration(minutes: 15),
    List<String> actionIds = const [],
  }) async {
    final target = DateTime.now().add(delay);
    // Faixa reservada 0x7F000001..0x7F000004 (os 4 slots livres do iOS).
    final slotOffset = (target.millisecondsSinceEpoch % 4) + 1;
    final osId = 0x7F000000 + slotOffset;

    await gateway.schedule(
      id: osId,
      scheduledFor: target,
      profile: NotificationProfile.critical,
      title: title,
      body: body,
      payloadJson: jsonEncode({
        ...payload,
        'moduleId': moduleId,
        'entityId': entityId,
        'deepLinkRoute': deepLinkRoute,
      }),
      actionIds: actionIds,
    );
  }

  /// Dispara um alerta contextual imediato (ex.: estoque baixo), respeitando silêncio.
  Future<void> showContextualAlert({
    required String moduleId,
    required String entityId,
    required String title,
    required String body,
    required String deepLinkRoute,
  }) async {
    final quietHours = await loadQuietHours();
    if (!quietHours.shouldAllow(
      NotificationProfile.contextual,
      DateTime.now(),
    )) {
      return;
    }

    final osId = 0x7F000010 + (entityId.hashCode.abs() % 100);
    await gateway.showImmediate(
      id: osId,
      profile: NotificationProfile.contextual,
      title: title,
      body: body,
      payloadJson: jsonEncode({
        'moduleId': moduleId,
        'entityId': entityId,
        'deepLinkRoute': deepLinkRoute,
      }),
    );
  }

  Future<void> _handleForegroundResponse(NotificationResponse response) async {
    final rawPayload = response.payload;
    if (rawPayload == null || rawPayload.isEmpty) return;

    final decoded = jsonDecode(rawPayload);
    if (decoded is! Map) return;
    final payload = decoded.map((k, v) => MapEntry(k.toString(), v));

    final actionId = response.actionId;
    final moduleId = payload['moduleId'] as String?;
    final occurrenceKey = payload['occurrenceKey'] as String?;
    final deepLink = payload['deepLinkRoute'] as String?;

    if (actionId != null && actionId.isNotEmpty && moduleId != null) {
      final module = registry.getById(moduleId);
      if (module != null) {
        await module.handleNotificationAction(
          db,
          actionId: actionId,
          payload: payload,
        );
      }
      if (occurrenceKey != null) {
        await db.markNotificationStatus(occurrenceKey, 'acted');
      }
      return;
    }

    if (deepLink != null && onDeepLink != null) {
      onDeepLink!(deepLink);
    }
  }
}
