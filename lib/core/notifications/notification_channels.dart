import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../modules/app_module.dart';

/// IDs de canais Android e categorias iOS para os 3 perfis de notificação.
abstract final class NotificationChannels {
  static const String criticalChannelId = 'hub_critical';
  static const String criticalChannelName = 'Lembretes Críticos';
  static const String criticalChannelDesc =
      'Horários importantes de medicamentos e tratamentos (podem furar o Horário de Silêncio).';

  static const String gentleChannelId = 'hub_gentle';
  static const String gentleChannelName = 'Lembretes Gentis';
  static const String gentleChannelDesc =
      'Lembretes leves de hidratação e rotina que sempre respeitam o Horário de Silêncio.';

  static const String contextualChannelId = 'hub_contextual';
  static const String contextualChannelName = 'Avisos Contextuais';
  static const String contextualChannelDesc =
      'Avisos discretos de reposição de estoque, resumos e pausas conscientes.';

  static const String criticalCategoryId = 'hub_cat_critical';

  static const String actionConfirm = 'confirm';
  static const String actionSnooze15m = 'snooze_15m';
  static const String actionSkip = 'skip';
  static const String actionWaterQuickAdd = 'water_quick_add';
  static const String actionWorkoutConfirm = 'workout_confirm';
  static const String actionWorkoutSnooze = 'workout_snooze_15m';
  static const String actionWellbeingPauseDone = 'wellbeing_pause_done';

  /// Canais Android criados na inicialização do plugin.
  static List<AndroidNotificationChannel> get androidChannels => const [
    AndroidNotificationChannel(
      criticalChannelId,
      criticalChannelName,
      description: criticalChannelDesc,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    ),
    AndroidNotificationChannel(
      gentleChannelId,
      gentleChannelName,
      description: gentleChannelDesc,
      importance: Importance.defaultImportance,
      playSound: true,
      enableVibration: false,
    ),
    AndroidNotificationChannel(
      contextualChannelId,
      contextualChannelName,
      description: contextualChannelDesc,
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
    ),
  ];

  /// Categorias iOS com ações rápidas na bandeja de notificações.
  static List<DarwinNotificationCategory> get darwinCategories => [
    DarwinNotificationCategory(
      criticalCategoryId,
      actions: [
        DarwinNotificationAction.plain(actionConfirm, 'Tomei'),
        DarwinNotificationAction.plain(actionSnooze15m, 'Adiar 15 min'),
        DarwinNotificationAction.plain(
          actionSkip,
          'Pular',
          options: {DarwinNotificationActionOption.destructive},
        ),
      ],
    ),
  ];

  static String labelForAction(String actionId) {
    return switch (actionId) {
      actionConfirm => 'Tomei',
      actionSnooze15m => 'Adiar 15 min',
      actionSkip => 'Pular',
      actionWaterQuickAdd => '+200 ml',
      actionWorkoutConfirm => 'Concluir treino',
      actionWorkoutSnooze => 'Adiar 15 min',
      actionWellbeingPauseDone => 'Fiz a pausa',
      _ => actionId,
    };
  }

  /// Constrói [NotificationDetails] para Android e iOS conforme [profile] e [actionIds].
  static NotificationDetails detailsFor(
    NotificationProfile profile, {
    List<String> actionIds = const [],
  }) {
    final androidActions = [
      for (final actionId in actionIds)
        AndroidNotificationAction(
          actionId,
          labelForAction(actionId),
          cancelNotification: true,
          showsUserInterface: false,
        ),
    ];

    return switch (profile) {
      NotificationProfile.critical => NotificationDetails(
        android: AndroidNotificationDetails(
          criticalChannelId,
          criticalChannelName,
          channelDescription: criticalChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.reminder,
          actions: androidActions.isEmpty ? null : androidActions,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
          interruptionLevel: InterruptionLevel.timeSensitive,
          categoryIdentifier: actionIds.isNotEmpty ? criticalCategoryId : null,
        ),
      ),
      NotificationProfile.gentle => NotificationDetails(
        android: AndroidNotificationDetails(
          gentleChannelId,
          gentleChannelName,
          channelDescription: gentleChannelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          playSound: true,
          enableVibration: false,
          actions: androidActions.isEmpty ? null : androidActions,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.active,
        ),
      ),
      NotificationProfile.contextual => NotificationDetails(
        android: AndroidNotificationDetails(
          contextualChannelId,
          contextualChannelName,
          channelDescription: contextualChannelDesc,
          importance: Importance.low,
          priority: Priority.low,
          playSound: false,
          enableVibration: false,
          actions: androidActions.isEmpty ? null : androidActions,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: false,
          interruptionLevel: InterruptionLevel.passive,
        ),
      ),
    };
  }
}
