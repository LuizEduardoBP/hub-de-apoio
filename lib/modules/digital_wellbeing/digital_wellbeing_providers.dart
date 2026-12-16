import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/core_providers.dart';
import 'data/wellbeing_dao.dart';
import 'domain/wellbeing_models.dart';
import 'platform/digital_wellbeing_platform.dart';

final wellbeingDaoProvider = Provider<WellbeingDao>((ref) {
  return WellbeingDao(ref.watch(appDatabaseProvider));
});

/// Porta nativa de Saúde Digital (sobrescrevível em testes com fake).
final wellbeingPlatformProvider = Provider<DigitalWellbeingPlatform>((ref) {
  return createDefaultWellbeingPlatform();
});

/// Snapshot reativo do dia para o módulo Saúde Digital.
final wellbeingDaySnapshotProvider = StreamProvider<WellbeingDaySnapshot>((
  ref,
) {
  final dao = ref.watch(wellbeingDaoProvider);
  final day = ref.watch(todayDateProvider);
  return dao.watchDaySnapshot(day);
});

/// Estado das permissões nativas do Nível 2 (Android).
final wellbeingPermissionStatusProvider =
    FutureProvider<WellbeingPermissionStatus>((ref) {
      final platform = ref.watch(wellbeingPlatformProvider);
      return platform.getPermissionStatus();
    });

/// Ranking diário de uso por app (vazio no Nível 1 ou sem permissão).
final wellbeingDailyUsageProvider = FutureProvider<List<AppUsageSnapshot>>((
  ref,
) async {
  final platform = ref.watch(wellbeingPlatformProvider);
  final day = ref.watch(todayDateProvider);
  final status = await platform.getPermissionStatus();
  if (!status.usageAccessGranted) return const [];
  return platform.queryDailyUsage(day);
});

/// Sincroniza a política do escudo Android com o serviço nativo.
///
/// Se as permissões forem revogadas ou o módulo estiver desativado, interrompe
/// o serviço nativo graciosamente e mantém o Nível 1 funcionando.
final wellbeingShieldSyncProvider = Provider<Future<bool> Function()>((ref) {
  return () async {
    final db = ref.read(appDatabaseProvider);
    final dao = ref.read(wellbeingDaoProvider);
    final platform = ref.read(wellbeingPlatformProvider);

    final installed = await db.getAllInstalledModules();
    final moduleRow = installed
        .where((m) => m.moduleId == 'digital_wellbeing')
        .firstOrNull;
    final moduleEnabled = moduleRow?.enabled ?? false;

    if (!moduleEnabled ||
        platform.capabilityLevel !=
            WellbeingCapabilityLevel.androidUsageOverlay) {
      await platform.stopPauseShield();
      return false;
    }

    final settings = await dao.getOrCreateSettings();
    final apps = await dao.getMonitoredApps(activeOnly: true);
    final policy = WellbeingReminderCalculator.buildShieldPolicy(
      settings: settings,
      apps: apps,
      moduleEnabled: moduleEnabled,
    );

    if (!policy.enabled) {
      await platform.stopPauseShield();
      return false;
    }

    final granted = await platform.hasRequiredPermissions();
    if (!granted) {
      await platform.stopPauseShield();
      return false;
    }

    await platform.configurePauseShield(policy);
    return true;
  };
});
