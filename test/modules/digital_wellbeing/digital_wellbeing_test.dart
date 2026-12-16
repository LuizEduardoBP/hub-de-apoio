import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub_de_apoio/core/database/app_database.dart';
import 'package:hub_de_apoio/core/modules/module_registry.dart';
import 'package:hub_de_apoio/core/notifications/notification_channels.dart';
import 'package:hub_de_apoio/core/notifications/notification_engine.dart';
import 'package:hub_de_apoio/core/notifications/quiet_hours.dart';
import 'package:hub_de_apoio/core/providers/core_providers.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/data/wellbeing_dao.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/digital_wellbeing_module.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/digital_wellbeing_providers.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/domain/wellbeing_models.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/platform/digital_wellbeing_platform.dart';
import 'package:hub_de_apoio/modules/digital_wellbeing/platform/ios_wellbeing_platform.dart';

import '../../core/notifications/notification_engine_test.dart';

class FakeWellbeingPlatform implements DigitalWellbeingPlatform {
  @override
  WellbeingCapabilityLevel capabilityLevel;

  bool usageAccessGranted;
  bool overlayGranted;
  List<AppUsageSnapshot> usageSnapshots;
  List<InstalledAppInfo> installedApps;

  final List<PauseShieldPolicy> configuredPolicies = [];
  int stopCalls = 0;

  FakeWellbeingPlatform({
    this.capabilityLevel = WellbeingCapabilityLevel.androidUsageOverlay,
    this.usageAccessGranted = false,
    this.overlayGranted = false,
    this.usageSnapshots = const [],
    this.installedApps = const [],
  });

  @override
  Future<WellbeingPermissionStatus> getPermissionStatus() async {
    return WellbeingPermissionStatus(
      usageAccessGranted: usageAccessGranted,
      overlayGranted: overlayGranted,
    );
  }

  @override
  Future<bool> hasRequiredPermissions() async =>
      usageAccessGranted && overlayGranted;

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> openUsageAccessSettings() async {}

  @override
  Future<void> openOverlaySettings() async {}

  @override
  Future<List<AppUsageSnapshot>> queryDailyUsage(DateTime day) async =>
      usageAccessGranted ? usageSnapshots : const [];

  @override
  Future<List<InstalledAppInfo>> listInstalledUserApps() async => installedApps;

  @override
  Future<void> configurePauseShield(PauseShieldPolicy policy) async {
    configuredPolicies.add(policy);
  }

  @override
  Future<void> stopPauseShield() async {
    stopCalls += 1;
  }
}

void main() {
  group('WellbeingReminderCalculator', () {
    test('gera blocos periódicos (50 min) e lembrete de Modo Noite', () {
      const settings = WellbeingSetting(
        id: 'wb-1',
        createdAt: 0,
        updatedAt: 0,
        pauseIntervalMin: 50,
        pauseDurationSec: 300,
        nightModeEnabled: true,
        nightModeStartMin: 22 * 60,
        remindersEnabled: true,
        androidMonitorEnabled: false,
      );

      final from = DateTime(2026, 12, 16, 8, 0);
      final to = DateTime(2026, 12, 16, 23, 0);
      final slots = WellbeingReminderCalculator.generateUpcomingSlots(
        settings: settings,
        from: from,
        to: to,
      );

      expect(slots, isNotEmpty);
      expect(slots.first.scheduledAt, DateTime(2026, 12, 16, 8, 50));
      expect(slots.any((s) => s.isNightMode), isTrue);
      expect(
        slots.firstWhere((s) => s.isNightMode).scheduledAt,
        DateTime(2026, 12, 16, 22, 0),
      );
    });

    test('retorna vazio quando lembretes estão desativados', () {
      const settings = WellbeingSetting(
        id: 'wb-2',
        createdAt: 0,
        updatedAt: 0,
        pauseIntervalMin: 20,
        pauseDurationSec: 20,
        nightModeEnabled: true,
        nightModeStartMin: 22 * 60,
        remindersEnabled: false,
        androidMonitorEnabled: false,
      );

      final slots = WellbeingReminderCalculator.generateUpcomingSlots(
        settings: settings,
        from: DateTime(2026, 12, 16, 8, 0),
        to: DateTime(2026, 12, 17, 8, 0),
      );

      expect(slots, isEmpty);
    });
  });

  group('WellbeingDao e DigitalWellbeingModule', () {
    test(
      'registra pausa, permite desfazer e trata ação rápida de notificação',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final dao = WellbeingDao(db);

        final logId = await dao.logPause(
          triggerKind: PauseTriggerKind.manual,
          durationSec: 300,
          outcome: PauseOutcome.completed,
        );
        expect(await dao.getDayLogs(DateTime.now()), hasLength(1));

        await dao.undoPauseLog(logId);
        expect(await dao.getDayLogs(DateTime.now()), isEmpty);

        const module = DigitalWellbeingModule();
        await module.handleNotificationAction(
          db,
          actionId: NotificationChannels.actionWellbeingPauseDone,
          payload: const {'durationSec': 120},
        );
        final logs = await dao.getRecentLogs();
        expect(logs, hasLength(1));
        expect(logs.first.triggerKind, 'scheduled');
        expect(logs.first.durationSec, 120);
        expect(logs.first.outcome, 'completed');
      },
    );

    test(
      'notificações contextuais de Saúde Digital respeitam Horário de Silêncio',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final gateway = FakeNotificationGateway();
        const module = DigitalWellbeingModule();
        final registry = ModuleRegistry([module]);
        await registry.seedInstalledModules(db);
        await registry.setModuleEnabled(
          db,
          moduleId: DigitalWellbeingModule.moduleId,
          enabled: true,
        );

        final dao = WellbeingDao(db);
        await dao.saveSettings(
          pauseIntervalMin: 60,
          pauseDurationSec: 300,
          nightModeEnabled: true,
          nightModeStartMin: 22 * 60,
          remindersEnabled: true,
          androidMonitorEnabled: false,
        );

        final engine = NotificationEngine(
          db: db,
          registry: registry,
          gateway: gateway,
        );
        await engine.saveQuietHours(
          const QuietHoursConfig(
            enabled: true,
            startMin: 21 * 60,
            endMin: 7 * 60,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            moduleRegistryProvider.overrideWithValue(registry),
            notificationGatewayProvider.overrideWithValue(gateway),
          ],
        );
        addTearDown(container.dispose);

        await engine.reconcileSchedule(
          container.read(_refProvider),
          now: DateTime(2026, 12, 16, 20, 30),
        );

        // O lembrete de 21:00 e o Modo Noite de 22:00 caem no silêncio (21:00-07:00)
        final scheduledInQuiet = gateway.scheduled.values.where(
          (dt) => dt.hour >= 21 || dt.hour < 7,
        );
        expect(scheduledInQuiet, isEmpty);
      },
    );
  });

  group('Fronteira Nativa e Fallback Gracioso', () {
    test(
      'degrada graciosamente para Nível 1 quando permissão Android é negada/revogada',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final fakePlatform = FakeWellbeingPlatform(
          capabilityLevel: WellbeingCapabilityLevel.androidUsageOverlay,
          usageAccessGranted: true,
          overlayGranted: false, // permissão de overlay negada
        );
        final module = DigitalWellbeingModule(platform: fakePlatform);
        final registry = ModuleRegistry([module]);
        await registry.seedInstalledModules(db);
        await registry.setModuleEnabled(
          db,
          moduleId: DigitalWellbeingModule.moduleId,
          enabled: true,
        );

        final dao = WellbeingDao(db);
        await dao.saveSettings(
          pauseIntervalMin: 50,
          pauseDurationSec: 300,
          nightModeEnabled: true,
          nightModeStartMin: 22 * 60,
          remindersEnabled: true,
          androidMonitorEnabled: true,
        );
        await dao.upsertMonitoredApp(
          packageName: 'com.instagram.android',
          appLabel: 'Instagram',
          sessionLimitMin: 30,
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            moduleRegistryProvider.overrideWithValue(registry),
            wellbeingPlatformProvider.overrideWithValue(fakePlatform),
          ],
        );
        addTearDown(container.dispose);

        // Sem overlay -> não ativa shield e chama stopPauseShield()
        final activeWithoutPerm = await container.read(
          wellbeingShieldSyncProvider,
        )();
        expect(activeWithoutPerm, isFalse);
        expect(fakePlatform.configuredPolicies, isEmpty);
        expect(fakePlatform.stopCalls, 1);

        // Concede overlay -> ativa shield com política correta
        fakePlatform.overlayGranted = true;
        final activeWithPerm = await container.read(
          wellbeingShieldSyncProvider,
        )();
        expect(activeWithPerm, isTrue);
        expect(fakePlatform.configuredPolicies, hasLength(1));
        expect(
          fakePlatform.configuredPolicies.first.rules.first.packageName,
          'com.instagram.android',
        );

        // Desativar módulo para o serviço Android preservando histórico
        await dao.logPause(
          triggerKind: PauseTriggerKind.manual,
          durationSec: 300,
          outcome: PauseOutcome.completed,
        );
        await registry.setModuleEnabled(
          db,
          moduleId: DigitalWellbeingModule.moduleId,
          enabled: false,
        );
        expect(fakePlatform.stopCalls, 2);
        expect(await dao.getRecentLogs(), hasLength(1));
      },
    );

    test('IosWellbeingPlatform faz fallback limpo para pureFlutter', () async {
      const ios = IosWellbeingPlatform();
      expect(ios.capabilityLevel, WellbeingCapabilityLevel.pureFlutter);
      expect(await ios.hasRequiredPermissions(), isTrue);
      expect(await ios.queryDailyUsage(DateTime.now()), isEmpty);
      expect(await ios.listInstalledUserApps(), isEmpty);
    });
  });
}

final _refProvider = Provider<Ref>((ref) => ref);
