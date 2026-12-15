import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/modules/app_module.dart';
import 'package:hub_de_apoio/core/modules/module_registry.dart';
import 'package:hub_de_apoio/core/notifications/notification_channels.dart';
import 'package:hub_de_apoio/core/notifications/notification_engine.dart';
import 'package:hub_de_apoio/core/notifications/quiet_hours.dart';
import 'package:hub_de_apoio/modules/water/data/water_dao.dart';
import 'package:hub_de_apoio/modules/water/domain/water_models.dart';
import 'package:hub_de_apoio/modules/water/water_module.dart';

import '../../core/notifications/notification_engine_test.dart';

void main() {
  late AppDatabase db;
  late WaterDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = WaterDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('ensureDefaults cria meta 2000 ml e 3 recipientes padrão', () async {
    final settings = await dao.getOrCreateSettings();
    final containers = await dao.getContainers();

    expect(settings.dailyGoalMl, 2000);
    expect(settings.wakeTimeMin, 8 * 60);
    expect(settings.sleepTimeMin, 22 * 60);
    expect(settings.reminderIntervalMin, 120);
    expect(settings.silenceWhenGoalMet, isTrue);
    expect(containers.map((c) => c.volumeMl), [200, 350, 500]);
  });

  test('logWater soma volume do dia e undoWaterLog remove do total', () async {
    final day = DateTime(2026, 12, 15, 10, 0);
    final id1 = await dao.logWater(volumeMl: 350, loggedAt: day);
    await dao.logWater(volumeMl: 500, loggedAt: day);

    expect(await dao.getDayTotalMl(day), 850);

    await dao.undoWaterLog(id1);
    expect(await dao.getDayTotalMl(day), 500);
  });

  test('silencia lembretes restantes do dia ao atingir 100% da meta', () async {
    final settings = await dao.getOrCreateSettings();
    final now = DateTime(2026, 12, 15, 9, 0);
    final endTomorrow = DateTime(2026, 12, 16, 23, 59);

    // Antes de bater a meta: gera lembretes para hoje (10:00..22:00) e amanhã
    final beforeGoal = WaterReminderCalculator.generateUpcomingSlots(
      settings: settings,
      from: now,
      to: endTomorrow,
      todayTotalMl: 1000,
      todayDate: now,
    );
    final todaySlotsBefore = beforeGoal
        .where((s) => s.scheduledAt.day == 15)
        .toList();
    expect(todaySlotsBefore, isNotEmpty);

    // Após bater a meta (>= 2000 ml): 0 lembretes para hoje, mas mantém amanhã
    final afterGoal = WaterReminderCalculator.generateUpcomingSlots(
      settings: settings,
      from: now,
      to: endTomorrow,
      todayTotalMl: 2000,
      todayDate: now,
    );
    final todaySlotsAfter = afterGoal
        .where((s) => s.scheduledAt.day == 15)
        .toList();
    final tomorrowSlotsAfter = afterGoal
        .where((s) => s.scheduledAt.day == 16)
        .toList();
    expect(todaySlotsAfter, isEmpty);
    expect(tomorrowSlotsAfter, isNotEmpty);

    // Reconciliação no NotificationEngine cancela os pendentes de hoje no OS
    final gateway = FakeNotificationGateway();
    final engine = NotificationEngine(
      db: db,
      registry: ModuleRegistry(const []),
      gateway: gateway,
    );

    NotificationIntent toIntent(WaterReminderSlot slot) => NotificationIntent(
      moduleId: 'water',
      entityId: settings.id,
      occurrenceKey: slot.occurrenceKey,
      profile: NotificationProfile.gentle,
      scheduledFor: slot.scheduledAt,
      title: 'Água',
      body: 'Beba água',
      deepLinkRoute: '/m/water',
    );

    final r1 = await engine.reconcileIntents(
      beforeGoal.map(toIntent).toList(),
      quietHours: const QuietHoursConfig(),
      now: now,
    );
    expect(r1.scheduledCount, greaterThan(tomorrowSlotsAfter.length));

    final r2 = await engine.reconcileIntents(
      afterGoal.map(toIntent).toList(),
      quietHours: const QuietHoursConfig(),
      now: now,
    );
    expect(r2.canceledCount, greaterThan(0));
  });

  test(
    'handleNotificationAction registra água rápida e dispara callback',
    () async {
      var callbackCalled = false;
      final module = WaterModule(
        onWaterLogged: () async => callbackCalled = true,
      );

      await module.handleNotificationAction(
        db,
        actionId: NotificationChannels.actionWaterQuickAdd,
        payload: {'volumeMl': 250},
      );

      expect(await dao.getDayTotalMl(DateTime.now()), 250);
      expect(callbackCalled, isTrue);
    },
  );
}
