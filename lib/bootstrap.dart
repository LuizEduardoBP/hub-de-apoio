import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/database/app_database.dart';
import 'core/modules/module_registry.dart';
import 'core/notifications/notification_bg_handler.dart';
import 'core/notifications/notification_channels.dart';
import 'core/notifications/notification_engine.dart';
import 'core/notifications/notification_gateway.dart';
import 'core/providers/core_providers.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'modules/digital_wellbeing/digital_wellbeing_module.dart';
import 'modules/medications/medications_module.dart';
import 'modules/water/water_module.dart';
import 'modules/workouts/workouts_module.dart';

/// Ponto único de composição da aplicação.
///
/// Apenas este arquivo conhece os módulos concretos (`modules/*`) e os conecta
/// ao Core via [ModuleRegistry].
class AppBootstrap {
  final AppDatabase database;
  final ModuleRegistry registry;
  final NotificationGateway gateway;
  final bool onboardingDone;

  const AppBootstrap({
    required this.database,
    required this.registry,
    required this.gateway,
    required this.onboardingDone,
  });

  /// Inicializa banco local, seed dos módulos, motor de notificações e handler
  /// de ações em background.
  static Future<AppBootstrap> initialize({
    AppDatabase? database,
    NotificationGateway? gateway,
    bool initializeNotifications = true,
  }) async {
    final db = database ?? AppDatabase();
    final notifGateway = gateway ?? LocalNotificationGateway();

    late final NotificationEngine engine;
    final medicationsModule = MedicationsModule(
      onSnoozeRequested:
          ({
            required medicationId,
            required title,
            required body,
            required payload,
          }) async {
            await engine.scheduleSnooze(
              moduleId: MedicationsModule.moduleId,
              entityId: medicationId,
              title: title,
              body: body,
              deepLinkRoute: '/m/medications/item/$medicationId',
              payload: payload,
              actionIds: const [
                NotificationChannels.actionConfirm,
                NotificationChannels.actionSnooze15m,
                NotificationChannels.actionSkip,
              ],
            );
          },
    );

    final waterModule = const WaterModule();

    final workoutsModule = WorkoutsModule(
      onSnoozeRequested:
          ({
            required planId,
            required title,
            required body,
            required payload,
          }) async {
            await engine.scheduleSnooze(
              moduleId: WorkoutsModule.moduleId,
              entityId: planId,
              title: title,
              body: body,
              deepLinkRoute: '/m/workouts',
              payload: payload,
              actionIds: const [
                NotificationChannels.actionWorkoutConfirm,
                NotificationChannels.actionWorkoutSnooze,
              ],
            );
          },
    );

    final digitalWellbeingModule = const DigitalWellbeingModule();

    final registry = ModuleRegistry([
      medicationsModule,
      waterModule,
      workoutsModule,
      digitalWellbeingModule,
    ]);
    await registry.seedInstalledModules(db);

    engine = NotificationEngine(
      db: db,
      registry: registry,
      gateway: notifGateway,
    );

    registerBackgroundModuleResolver(registry.getById);

    if (initializeNotifications) {
      try {
        await engine.initialize();
      } catch (_) {
        // Permite abertura graciosa em ambientes sem canais nativos (ex.: testes).
      }
    }

    final onboardingJson = await db.getSettingJson('onboarding_done');
    final onboardingDone = (onboardingJson?['done'] as bool?) ?? false;

    return AppBootstrap(
      database: db,
      registry: registry,
      gateway: notifGateway,
      onboardingDone: onboardingDone,
    );
  }
}

/// Widget raiz do Hub de Apoio com observador de ciclo de vida para reconciliar
/// notificações ao retomar o app (`AppLifecycleState.resumed`).
class HubDeApoioApp extends ConsumerStatefulWidget {
  final bool initialOnboardingDone;

  const HubDeApoioApp({super.key, required this.initialOnboardingDone});

  @override
  ConsumerState<HubDeApoioApp> createState() => _HubDeApoioAppState();
}

class _HubDeApoioAppState extends ConsumerState<HubDeApoioApp>
    with WidgetsBindingObserver {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = _createRouter();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reconcileQuietly();
    });
  }

  GoRouter _createRouter() {
    final container = ProviderScope.containerOf(context, listen: false);
    final routerProvider = Provider<GoRouter>(
      (r) => buildAppRouter(
        r,
        initialOnboardingDone: widget.initialOnboardingDone,
      ),
    );
    return container.read(routerProvider);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reconcileQuietly();
    }
  }

  Future<void> _reconcileQuietly() async {
    try {
      await ref.read(notificationReconcilerProvider)();
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hub de Apoio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
