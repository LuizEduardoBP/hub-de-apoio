# Status Atual e Roadmap — Hub de Apoio

## Fase 1 (MVP — Fundação Modular + Módulo Remédios) — Concluída
- [x] Projeto Flutter 3.32.5 / Dart 3.8.1 com Riverpod 3, Drift 2.29, `go_router`, `flutter_local_notifications` 20.1, `timezone`, `share_plus`.
- [x] Core DB v1 (`installed_modules`, `app_settings`, `scheduled_notifications_index` + tabelas de Remédios) com `SyncColumnsMixin` (UUID v7 + soft delete).
- [x] Contrato `AppModule` + `ModuleRegistry` (ativar/desativar preservando histórico).
- [x] Motor Central de Notificações (3 perfis, `QuietHoursConfig`, janela deslizante de 60 slots, diff idempotente, handler background `@pragma('vm:entry-point')` e permissões/receivers Android).
- [x] Módulo **Remédios**: 5 agendas (`fixed_times`, `interval_hours`, `specific_weekdays`, `temp_cycle_days`, `as_needed`), decremento atômico de estoque com alerta único, ações de notificação (*Tomei / Adiar 15m / Pular*), lista, cadastro progressivo, detalhe/histórico e relatório médico exportável.
- [x] Core UI: Tema Material 3, `AppShell`, Onboarding (< 60s), tela **Hoje**, **Catálogo de Módulos** e **Ajustes** (Horário de Silêncio + Backup/Restore JSON).

## Fase 2 (Prova de Modularidade — Água + Exercícios + Migração v1 → v2) — Concluída
- [x] Migração Drift `schemaVersion` **1 → 2** (`onUpgrade`) criando 5 novas tabelas com `SyncColumnsMixin` (`water_settings`, `water_containers`, `water_logs`, `workout_plans`, `workout_logs`) preservando 100% dos dados da v1.
- [x] Módulo **Água** (`lib/modules/water/`): seed padrão (2000 ml, 08:00–22:00, 120 min, 3 recipientes), lembretes `gentle` com silenciamento automático ao bater 100% da meta, ação rápida `+200 ml` na notificação, card na tela **Hoje**, histórico de hoje, resumo 7 dias e configurações.
- [x] Módulo **Exercícios** (`lib/modules/workouts/`): CRUD de planos com **dias específicos** (`weekdays_mask`) ou **meta semanal flexível** (`weekly_target_count`), lembretes `contextual` com ação rápida/adiar, check-in rápido com esforço gentil (`1..5`) e constância semanal sem culpa.
- [x] Catálogo de Módulos e Onboarding promovendo **Água** e **Exercícios** para ativáveis/desativáveis.
- [x] Backup/Restore JSON local cobrindo os 3 módulos (`medications`, `water`, `workouts`).

## Fase 3 (Expansão — Saúde Digital / Pausa de Tela + Migração v2 → v3) — Concluída
- [x] Migração Drift `schemaVersion` **2 → 3** (`onUpgrade` para `from < 3`) criando 3 novas tabelas com `SyncColumnsMixin` (`wellbeing_settings`, `wellbeing_monitored_apps` com índice único parcial em `package_name`, `wellbeing_pause_logs`) preservando 100% dos dados anteriores.
- [x] Fronteira nativa (`lib/modules/digital_wellbeing/platform/`): `DigitalWellbeingPlatform`, **Nível 1** (`PureFlutterWellbeingPlatform`), **Nível 2 Android** (`AndroidWellbeingPlatform` + `MethodChannel('hub_de_apoio/digital_wellbeing')` em Kotlin com `UsageStatsManager`, listagem de apps instalados e `PauseShieldService` exibindo overlay gentil anti-culpa) e **Nível 3 iOS** (`IosWellbeingPlatform` com fallback automático para Nível 1 e nota de integração futura com `FamilyControls`/`DeviceActivity`/`ManagedSettings`).
- [x] Módulo **Saúde Digital** (`lib/modules/digital_wellbeing/`): Pausas Conscientes (presets 50/5, 20-20-20, 90/5 e Modo Noite com notificações `contextual` respeitando Horário de Silêncio), tela de **Pausa Guiada** (`/m/digital_wellbeing/pause`), tela principal com card guiado de permissões Android + ranking diário de uso + gestão de apps monitorados, e card resumo na tela **Hoje**.
- [x] Catálogo de Módulos e Onboarding promovendo **Saúde Digital** para ativável/desativável (desativar oculta UI, cancela notificações e para `PauseShieldService` via `onModuleDisabled()` sem apagar histórico).
- [x] Backup/Restore JSON local cobrindo todos os 4 módulos (`medications`, `water`, `workouts`, `digital_wellbeing`).

## Próximos Passos Opcionais
- **Nível 3 (iOS — Xcode):** adicionar App Extensions Swift (`FamilyControls` + `DeviceActivityMonitor` + `ShieldConfiguration`) após aprovação do entitlement `com.apple.developer.family-controls` na Apple Developer Account.
- **Sync / Nuvem opcional:** todas as tabelas de domínio já estão prontas com `SyncColumnsMixin` (UUID v7 + `updatedAt` + `deletedAt`).
