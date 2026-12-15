import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../modules/app_module.dart';
import 'notification_channels.dart';

/// Gateway abstrato para desacoplar o [NotificationEngine] do plugin nativo
/// e viabilizar testes unitários determinísticos.
abstract interface class NotificationGateway {
  Future<void> initialize({
    required void Function(NotificationResponse response) onForegroundResponse,
    required void Function(NotificationResponse response) onBackgroundResponse,
  });

  Future<bool> requestPermissions();

  Future<bool> hasNotificationPermission();

  Future<bool> canScheduleExactAlarms();

  Future<void> schedule({
    required int id,
    required DateTime scheduledFor,
    required NotificationProfile profile,
    required String title,
    required String body,
    required String payloadJson,
    List<String> actionIds = const [],
  });

  Future<void> showImmediate({
    required int id,
    required NotificationProfile profile,
    required String title,
    required String body,
    required String payloadJson,
    List<String> actionIds = const [],
  });

  Future<void> cancel(int id);
}

/// Implementação padrão usando `flutter_local_notifications`.
class LocalNotificationGateway implements NotificationGateway {
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  LocalNotificationGateway([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize({
    required void Function(NotificationResponse response) onForegroundResponse,
    required void Function(NotificationResponse response) onBackgroundResponse,
  }) async {
    if (_initialized) return;

    final settings = InitializationSettings(
      android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: NotificationChannels.darwinCategories,
      ),
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: onForegroundResponse,
      onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
    );

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      for (final channel in NotificationChannels.androidChannels) {
        await androidPlugin.createNotificationChannel(channel);
      }
    }

    _initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
      return granted ?? true;
    }

    final iosPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (iosPlugin != null) {
      final granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  @override
  Future<bool> hasNotificationPermission() async {
    if (kIsWeb) return false;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      return await androidPlugin.areNotificationsEnabled() ?? true;
    }
    return true;
  }

  @override
  Future<bool> canScheduleExactAlarms() async {
    if (kIsWeb) return false;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      return await androidPlugin.canScheduleExactNotifications() ?? false;
    }
    return true;
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime scheduledFor,
    required NotificationProfile profile,
    required String title,
    required String body,
    required String payloadJson,
    List<String> actionIds = const [],
  }) async {
    final tzDate = tz.TZDateTime.from(scheduledFor, tz.local);
    final exactAllowed =
        profile == NotificationProfile.critical &&
        await canScheduleExactAlarms();
    final mode = exactAllowed
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: tzDate,
      title: title,
      body: body,
      payload: payloadJson,
      notificationDetails: NotificationChannels.detailsFor(
        profile,
        actionIds: actionIds,
      ),
      androidScheduleMode: mode,
    );
  }

  @override
  Future<void> showImmediate({
    required int id,
    required NotificationProfile profile,
    required String title,
    required String body,
    required String payloadJson,
    List<String> actionIds = const [],
  }) async {
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: payloadJson,
      notificationDetails: NotificationChannels.detailsFor(
        profile,
        actionIds: actionIds,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _plugin.cancel(id: id);
  }
}
