# Arquitetura — Hub de Apoio

## Estrutura de Pastas (`lib/` e `android/`)
- `lib/main.dart` — Entrypoint que inicializa `AppBootstrap` e monta `ProviderScope`.
- `lib/bootstrap.dart` — Ponto único de composição: instancia `AppDatabase` (schema v3), registra os 4 módulos concretos (`MedicationsModule`, `WaterModule`, `WorkoutsModule`, `DigitalWellbeingModule`) no `ModuleRegistry`, faz seed de `installed_modules`, registra `registerBackgroundModuleResolver` e configura `HubDeApoioApp` com observador de ciclo de vida (`AppLifecycleState.resumed`).
- `lib/core/` — Infraestrutura desacoplada dos módulos:
  - `database/`: `app_database.dart` (v3 com `onUpgrade` 1→2→3), `core_tables.dart`, `sync_columns_mixin.dart`, `uuid_v7.dart`.
  - `modules/`: `app_module.dart`, `timeline_item.dart`, `module_registry.dart`.
  - `notifications/`: `notification_engine.dart`, `notification_channels.dart`, `quiet_hours.dart`, `notification_gateway.dart`, `notification_bg_handler.dart`.
  - `routing/`: `app_router.dart`, `app_shell.dart`.
  - `backup/`: `backup_service.dart`.
  - `providers/`: `core_providers.dart`.
  - `theme/`: `app_theme.dart`.
- `lib/features/` — Telas do Core:
  - `onboarding/onboarding_screen.dart`
  - `today/today_screen.dart`
  - `catalog/catalog_screen.dart`
  - `settings/settings_screen.dart`
- `lib/modules/` — Módulos plugáveis (todos implementam `AppModule`):
  - `medications/` (Fase 1): `data/` (tables, dao), `domain/` (models, schedule calculator, medical report), `presentation/` (list, form, detail, report, today card), `medications_providers.dart`, `medications_module.dart`.
  - `water/` (Fase 2): `data/` (tables, dao), `domain/` (models, reminder calculator), `presentation/` (home, settings, today card), `water_providers.dart`, `water_module.dart`.
  - `workouts/` (Fase 2): `data/` (tables, dao), `domain/` (models, reminder calculator), `presentation/` (home, form/check-in sheet, today card), `workouts_providers.dart`, `workouts_module.dart`.
  - `digital_wellbeing/` (Fase 3): `data/` (tables, dao), `domain/` (models, reminder & policy calculator), `platform/` (`DigitalWellbeingPlatform`, `PureFlutterWellbeingPlatform`, `AndroidWellbeingPlatform`, `IosWellbeingPlatform`), `presentation/` (home, pause screen, today card), `digital_wellbeing_providers.dart`, `digital_wellbeing_module.dart`.
- `android/app/src/main/kotlin/dev/hubdeapoio/hub_de_apoio/`:
  - `MainActivity.kt` — Registra `DigitalWellbeingChannel` no `FlutterEngine`.
  - `wellbeing/DigitalWellbeingChannel.kt` — Handler do `MethodChannel('hub_de_apoio/digital_wellbeing')` (permissões, `UsageStatsManager`, listagem de apps, controle do serviço).
  - `wellbeing/PauseShieldService.kt` — `ForegroundService` (`specialUse`) que monitora o app em primeiro plano e exibe overlay gentil anti-culpa (`TYPE_APPLICATION_OVERLAY`).
  - `wellbeing/WellbeingPolicyStore.kt` — Persistência leve da política e extensões `+10 min` em `SharedPreferences`.

## Contrato `AppModule`
Todo módulo plugável implementa `AppModule` (`lib/core/modules/app_module.dart`):
- Metadados: `id`, `name`, `shortDescription`, `icon`, `accentColor`, `category`, `defaultEnabled`, `defaultSortOrder`.
- Roteamento: `buildRoutes()` sob `/m/<id>/...`.
- Tela Hoje: `watchTodayItems(ref, day)` + `buildTodaySummaryCard(context, ref)`.
- Notificações: `buildUpcomingNotifications(ref, from:, to:)` + `handleNotificationAction(db, actionId:, payload:)`.
- Backup: `exportData(db)` + `importData(db, data, mode:)`.
- Ciclo de vida: `onModuleDisabled()` chamado pelo `ModuleRegistry` ao desativar o módulo (ex.: interromper `PauseShieldService` no Android sem apagar histórico).
