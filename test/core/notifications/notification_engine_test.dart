import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/modules/app_module.dart';
import 'package:hub_de_apoio/core/modules/module_registry.dart';
import 'package:hub_de_apoio/core/notifications/notification_engine.dart';
import 'package:hub_de_apoio/core/notifications/notification_gateway.dart';
import 'package:hub_de_apoio/core/notifications/quiet_hours.dart';

class FakeNotificationGateway implements NotificationGateway {
  final Map<int, DateTime> scheduled = {};
  final List<int> canceledIds = [];
  int scheduleCallCount = 0;

  @override
  Future<void> initialize({
    required void Function(NotificationResponse response) onForegroundResponse,
    required void Function(NotificationResponse response) onBackgroundResponse,
  }) async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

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
    scheduleCallCount++;
    scheduled[id] = scheduledFor;
  }

  @override
  Future<void> showImmediate({
    required int id,
    required NotificationProfile profile,
    required String title,
    required String body,
    required String payloadJson,
    List<String> actionIds = const [],
  }) async {}

  @override
  Future<void> cancel(int id) async {
    canceledIds.add(id);
    scheduled.remove(id);
  }
}

void main() {
  group('QuietHoursConfig', () {
    const overnight = QuietHoursConfig(
      enabled: true,
      startMin: 22 * 60,
      endMin: 7 * 60,
      allowCriticalOverride: true,
    );

    test('identifica corretamente janela que atravessa a meia-noite', () {
      expect(
        overnight.isWithinQuietHours(DateTime(2026, 12, 15, 22, 0)),
        isTrue,
      );
      expect(
        overnight.isWithinQuietHours(DateTime(2026, 12, 15, 23, 30)),
        isTrue,
      );
      expect(
        overnight.isWithinQuietHours(DateTime(2026, 12, 16, 3, 15)),
        isTrue,
      );
      expect(
        overnight.isWithinQuietHours(DateTime(2026, 12, 16, 6, 59)),
        isTrue,
      );
      expect(
        overnight.isWithinQuietHours(DateTime(2026, 12, 16, 7, 0)),
        isFalse,
      );
      expect(
        overnight.isWithinQuietHours(DateTime(2026, 12, 15, 14, 0)),
        isFalse,
      );
    });

    test('Crítico fura o silêncio; Gentil e Contextual respeitam', () {
      final atNight = DateTime(2026, 12, 15, 23, 0);
      expect(
        overnight.shouldAllow(NotificationProfile.critical, atNight),
        isTrue,
      );
      expect(
        overnight.shouldAllow(NotificationProfile.gentle, atNight),
        isFalse,
      );
      expect(
        overnight.shouldAllow(NotificationProfile.contextual, atNight),
        isFalse,
      );

      final duringDay = DateTime(2026, 12, 15, 10, 0);
      expect(
        overnight.shouldAllow(NotificationProfile.gentle, duringDay),
        isTrue,
      );
      expect(
        overnight.shouldAllow(NotificationProfile.contextual, duringDay),
        isTrue,
      );
    });

    test('respeita janela diurna (ex.: 13:00 – 15:00)', () {
      const afternoon = QuietHoursConfig(
        enabled: true,
        startMin: 13 * 60,
        endMin: 15 * 60,
      );
      expect(
        afternoon.isWithinQuietHours(DateTime(2026, 12, 15, 14, 0)),
        isTrue,
      );
      expect(
        afternoon.isWithinQuietHours(DateTime(2026, 12, 15, 15, 0)),
        isFalse,
      );
      expect(
        afternoon.isWithinQuietHours(DateTime(2026, 12, 15, 12, 59)),
        isFalse,
      );
    });
  });

  group('NotificationEngine (60 slots + diff idempotente)', () {
    late AppDatabase db;
    late FakeNotificationGateway gateway;
    late NotificationEngine engine;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      gateway = FakeNotificationGateway();
      engine = NotificationEngine(
        db: db,
        registry: ModuleRegistry(const []),
        gateway: gateway,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('limita a 60 slots e prioriza Crítico sobre Gentil e Contextual', () {
      final now = DateTime(2026, 12, 15, 8, 0);
      final intents = <NotificationIntent>[];

      // 45 gentis + 30 críticos = 75 intenções
      for (var i = 1; i <= 45; i++) {
        intents.add(
          NotificationIntent(
            moduleId: 'water',
            entityId: 'w',
            occurrenceKey: 'water:$i',
            profile: NotificationProfile.gentle,
            scheduledFor: now.add(Duration(minutes: i * 10)),
            title: 'Água',
            body: 'Beba água',
            deepLinkRoute: '/m/water',
          ),
        );
      }
      for (var i = 1; i <= 30; i++) {
        intents.add(
          NotificationIntent(
            moduleId: 'medications',
            entityId: 'm',
            occurrenceKey: 'med:$i',
            profile: NotificationProfile.critical,
            scheduledFor: now.add(Duration(hours: i)),
            title: 'Remédio',
            body: 'Hora da dose',
            deepLinkRoute: '/m/medications',
          ),
        );
      }

      final planned = NotificationEngine.planSlots(
        intents,
        const QuietHoursConfig(enabled: false),
        now: now,
      );

      expect(planned, hasLength(kMaxPendingNotificationSlots));
      final criticalCount = planned
          .where((p) => p.profile == NotificationProfile.critical)
          .length;
      final gentleCount = planned
          .where((p) => p.profile == NotificationProfile.gentle)
          .length;
      expect(criticalCount, 30);
      expect(gentleCount, 30);
    });

    test(
      'reconcileIntents faz diff idempotente sem reagendar o que não mudou',
      () async {
        final now = DateTime(2026, 12, 15, 8, 0);
        final i1 = NotificationIntent(
          moduleId: 'medications',
          entityId: 'm1',
          occurrenceKey: 'med:s1:2026-12-15T10:00',
          profile: NotificationProfile.critical,
          scheduledFor: DateTime(2026, 12, 15, 10, 0),
          title: 'Remédio 1',
          body: 'Dose',
          deepLinkRoute: '/m/medications/item/m1',
        );
        final i2 = NotificationIntent(
          moduleId: 'medications',
          entityId: 'm2',
          occurrenceKey: 'med:s2:2026-12-15T12:00',
          profile: NotificationProfile.critical,
          scheduledFor: DateTime(2026, 12, 15, 12, 0),
          title: 'Remédio 2',
          body: 'Dose',
          deepLinkRoute: '/m/medications/item/m2',
        );

        final first = await engine.reconcileIntents(
          [i1, i2],
          quietHours: const QuietHoursConfig(),
          now: now,
        );
        expect(first.scheduledCount, 2);
        expect(first.newlyScheduled, 2);
        expect(first.canceledCount, 0);
        expect(gateway.scheduleCallCount, 2);

        // Segunda reconciliação idêntica não reagenda nada
        final second = await engine.reconcileIntents(
          [i1, i2],
          quietHours: const QuietHoursConfig(),
          now: now,
        );
        expect(second.newlyScheduled, 0);
        expect(second.canceledCount, 0);
        expect(gateway.scheduleCallCount, 2);

        // Remover i2 cancela exatamente 1
        final third = await engine.reconcileIntents(
          [i1],
          quietHours: const QuietHoursConfig(),
          now: now,
        );
        expect(third.scheduledCount, 1);
        expect(third.canceledCount, 1);
        expect(gateway.scheduled, hasLength(1));
      },
    );
  });
}
