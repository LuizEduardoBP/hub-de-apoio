import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/modules/app_module.dart';
import '../../core/notifications/notification_channels.dart';
import '../../core/providers/core_providers.dart';
import 'data/water_dao.dart';
import 'domain/water_models.dart';
import 'presentation/water_home_screen.dart';
import 'presentation/water_settings_screen.dart';
import 'presentation/water_today_card.dart';
import 'water_providers.dart';

/// Callback opcional para reconciliar notificações após ação rápida na bandeja.
typedef WaterReconcileCallback = Future<void> Function();

/// Implementação plugável do Módulo **Água** (Fase 2).
class WaterModule implements AppModule {
  final WaterReconcileCallback? onWaterLogged;

  const WaterModule({this.onWaterLogged});

  static const String moduleId = 'water';

  @override
  String get id => moduleId;

  @override
  String get name => 'Água';

  @override
  String get shortDescription =>
      'Meta diária em ml, atalhos de recipientes e lembretes gentis que param ao bater a meta.';

  @override
  IconData get icon => Icons.water_drop_outlined;

  @override
  Color get accentColor => const Color(0xFF4A90A4);

  @override
  ModuleCategory get category => ModuleCategory.habits;

  @override
  bool get defaultEnabled => false;

  @override
  int get defaultSortOrder => 20;

  @override
  List<RouteBase> buildRoutes() {
    return [
      GoRoute(
        path: '/m/water',
        builder: (context, state) => const WaterHomeScreen(),
      ),
      GoRoute(
        path: '/m/water/settings',
        builder: (context, state) => const WaterSettingsScreen(),
      ),
    ];
  }

  @override
  Widget? buildTodaySummaryCard(BuildContext context, WidgetRef ref) {
    return const WaterTodayCard();
  }

  @override
  Stream<List<TimelineItem>> watchTodayItems(Ref ref, DateTime day) {
    final dao = WaterDao(ref.watch(appDatabaseProvider));
    return dao.watchDaySnapshot(day).map((snapshot) {
      final defaultContainer = snapshot.containers.isNotEmpty
          ? snapshot.containers.first
          : null;
      final quickVolume = defaultContainer?.volumeMl ?? 200;
      final totalFmt = WaterReminderCalculator.formatMl(snapshot.totalMl);
      final goalFmt = WaterReminderCalculator.formatMl(
        snapshot.settings.dailyGoalMl,
      );

      final lastLog = snapshot.dayLogs.isNotEmpty
          ? snapshot.dayLogs.first
          : null;

      final TimelineItemStatus status;
      if (snapshot.goalMet && lastLog != null) {
        status = TimelineDone(
          DateTime.fromMillisecondsSinceEpoch(
            lastLog.loggedAt,
            isUtc: true,
          ).toLocal(),
        );
      } else {
        status = const TimelinePending();
      }

      return [
        TimelineItem(
          id: 'water:daily:${day.year}-${day.month}-${day.day}',
          moduleId: moduleId,
          scheduledAt: null,
          title: 'Hidratação de hoje',
          subtitle: snapshot.goalMet
              ? '$totalFmt · Meta alcançada'
              : '$totalFmt / $goalFmt',
          status: status,
          deepLinkRoute: '/m/water',
          primaryActionLabel: '+$quickVolume ml',
          onPrimaryAction: (widgetRef) async {
            await widgetRef
                .read(waterDaoProvider)
                .logWater(
                  volumeMl: quickVolume,
                  containerId: defaultContainer?.id,
                );
            try {
              await widgetRef.read(notificationReconcilerProvider)();
            } catch (_) {}
          },
          onUndoAction: lastLog != null
              ? (widgetRef) async {
                  await widgetRef
                      .read(waterDaoProvider)
                      .undoWaterLog(lastLog.id);
                  try {
                    await widgetRef.read(notificationReconcilerProvider)();
                  } catch (_) {}
                }
              : null,
        ),
      ];
    });
  }

  @override
  Future<List<NotificationIntent>> buildUpcomingNotifications(
    Ref ref, {
    required DateTime from,
    required DateTime to,
  }) async {
    final dao = WaterDao(ref.read(appDatabaseProvider));
    final settings = await dao.getOrCreateSettings();
    final containers = await dao.getContainers();
    final defaultContainer = containers.isNotEmpty ? containers.first : null;
    final quickVolume = defaultContainer?.volumeMl ?? 200;
    final todayTotal = await dao.getDayTotalMl(from);

    final slots = WaterReminderCalculator.generateUpcomingSlots(
      settings: settings,
      from: from,
      to: to,
      todayTotalMl: todayTotal,
      todayDate: from,
    );

    return [
      for (final slot in slots)
        NotificationIntent(
          moduleId: moduleId,
          entityId: settings.id,
          occurrenceKey: slot.occurrenceKey,
          profile: NotificationProfile.gentle,
          scheduledFor: slot.scheduledAt,
          title: 'Hora de beber água',
          body:
              'Que tal um copo agora? Meta de hoje: ${WaterReminderCalculator.formatMl(settings.dailyGoalMl)}.',
          deepLinkRoute: '/m/water',
          actionIds: const [NotificationChannels.actionWaterQuickAdd],
          payload: {
            'volumeMl': quickVolume,
            'containerId': defaultContainer?.id,
          },
        ),
    ];
  }

  @override
  Future<void> handleNotificationAction(
    AppDatabase db, {
    required String actionId,
    required Map<String, Object?> payload,
  }) async {
    if (actionId != NotificationChannels.actionWaterQuickAdd) return;
    final dao = WaterDao(db);
    final volumeMl = (payload['volumeMl'] as num?)?.toInt() ?? 200;
    final containerId = payload['containerId'] as String?;

    await dao.logWater(volumeMl: volumeMl, containerId: containerId);

    if (onWaterLogged != null) {
      await onWaterLogged!();
    }
  }

  @override
  Future<Map<String, Object?>> exportData(AppDatabase db) {
    return WaterDao(db).exportModuleData();
  }

  @override
  Future<void> importData(
    AppDatabase db,
    Map<String, Object?> data, {
    required BackupImportMode mode,
  }) {
    return WaterDao(db).importModuleData(data, mode: mode);
  }

  @override
  Future<void> onModuleDisabled() async {}
}
