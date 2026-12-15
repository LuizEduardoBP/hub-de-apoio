import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../backup/backup_service.dart';
import '../database/app_database.dart';
import '../modules/app_module.dart';
import '../modules/module_registry.dart';
import '../notifications/notification_engine.dart';
import '../notifications/notification_gateway.dart';
import '../notifications/quiet_hours.dart';

/// Banco local Drift (SQLite). Deve ser sobrescrito no `ProviderScope` se
/// inicializado no `bootstrap.dart` ou em testes com `NativeDatabase.memory()`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Registro central de módulos plugáveis. Injetado em `bootstrap.dart`.
final moduleRegistryProvider = Provider<ModuleRegistry>((ref) {
  return ModuleRegistry(const []);
});

/// Gateway de notificações (sobrescrito em testes por um fake/mock).
final notificationGatewayProvider = Provider<NotificationGateway>((ref) {
  return LocalNotificationGateway();
});

/// Motor central de notificações.
final notificationEngineProvider = Provider<NotificationEngine>((ref) {
  return NotificationEngine(
    db: ref.watch(appDatabaseProvider),
    registry: ref.watch(moduleRegistryProvider),
    gateway: ref.watch(notificationGatewayProvider),
  );
});

/// Função auxiliar tipada para reconciliar notificações a partir da UI (`WidgetRef`).
final notificationReconcilerProvider =
    Provider<Future<ReconcileResult> Function()>((ref) {
      return () => ref.read(notificationEngineProvider).reconcileSchedule(ref);
    });

/// Serviço de backup/restore local JSON.
final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    db: ref.watch(appDatabaseProvider),
    registry: ref.watch(moduleRegistryProvider),
  );
});

/// Stream dos registros da tabela `installed_modules`.
final installedModulesStreamProvider = StreamProvider<List<InstalledModule>>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchAllInstalledModules();
});

/// Stream dos módulos atualmente ativos.
final enabledModulesProvider = StreamProvider<List<AppModule>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final registry = ref.watch(moduleRegistryProvider);
  return registry.watchEnabledModules(db);
});

/// Stream da configuração do Horário de Silêncio.
final quietHoursProvider = StreamProvider<QuietHoursConfig>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db
      .watchSettingJson(QuietHoursConfig.settingKey)
      .map(QuietHoursConfig.fromJson);
});

/// Stream indicando se o onboarding inicial já foi concluído.
final onboardingDoneProvider = StreamProvider<bool>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchSettingJson('onboarding_done').map((json) {
    return (json?['done'] as bool?) ?? false;
  });
});

/// Data de referência da tela Hoje (pode ser sobrescrita em testes).
final todayDateProvider = Provider<DateTime>((ref) => DateTime.now());
