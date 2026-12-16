# Protocolo de Dados Locais, Notificações e Backup — Hub de Apoio

## Banco Local Drift / SQLite (`schemaVersion = 3`)
- `PRAGMA foreign_keys = ON` e `PRAGMA journal_mode = WAL` ativados em `beforeOpen`.
- Migração `v1 → v2` (`onUpgrade` para `from < 2`) cria as 5 tabelas da Fase 2 (`water_*` e `workout_*`) e índices preservando 100% dos dados da v1.
- Migração `v2 → v3` (`onUpgrade` para `from < 3`) cria as 3 tabelas da Fase 3 (`wellbeing_settings`, `wellbeing_monitored_apps`, `wellbeing_pause_logs`) e índices preservando 100% dos dados de Core, Remédios, Água e Exercícios.
- Todas as entidades de domínio usam `SyncColumnsMixin`: `id` (UUID v7), `createdAt` (epoch ms UTC), `updatedAt` (epoch ms UTC), `deletedAt` (nullable, soft delete).

### Tabelas Core
- `installed_modules`: `module_id` (PK), `enabled`, `sort_order`, `config_json`, `enabled_at`, `updated_at`.
- `app_settings`: `key` (PK), `value_json`, `updated_at` (`quiet_hours`, `onboarding_done`, `last_backup_at`).
- `scheduled_notifications_index`: `os_notification_id` (PK 31-bit), `module_id`, `entity_id`, `occurrence_key` (UNIQUE), `profile`, `scheduled_for`, `status`, `payload_json`, `updated_at`.

### Tabelas do Módulo Remédios (`medications`)
- `medications`: dados do medicamento + controle de estoque (`stock_enabled`, `stock_quantity`, `stock_low_threshold`, `stock_alert_sent`).
- `medication_schedules`: suporta os 5 formatos (`fixed_times`, `interval_hours`, `specific_weekdays`, `temp_cycle_days`, `as_needed`).
- `medication_doses_log`: índice único parcial `(schedule_id, scheduled_at) WHERE deleted_at IS NULL AND schedule_id IS NOT NULL`.
- `MedicationsDao.recordDose()` executa em transação atômica: grava/atualiza log, decrementa estoque com piso 0 e sinaliza `crossedLowStockThreshold` uma única vez até reposição (`updateStock`).

### Tabelas dos Módulos Água (`water`) e Exercícios (`workouts`)
- `water_settings`, `water_containers`, `water_logs` (índice `logged_at`).
- `workout_plans` (`weekdays` ou `weekly_count`), `workout_logs` (índice `performed_at`).

### Tabelas do Módulo Saúde Digital (`digital_wellbeing`)
- `wellbeing_settings`: `pause_interval_min` (default 50), `pause_duration_sec` (default 300), `night_mode_enabled`, `night_mode_start_min` (default 1320 / 22:00), `reminders_enabled`, `android_monitor_enabled` (default false).
- `wellbeing_monitored_apps`: `package_name` (índice único parcial `WHERE deleted_at IS NULL`), `app_label`, `daily_limit_min`, `session_limit_min` (default 30), `active`.
- `wellbeing_pause_logs`: `trigger_kind` (`scheduled|manual|app_overlay`), `source_package`, `duration_sec`, `outcome` (`completed|extended|skipped`), `logged_at` (índice `logged_at`).

## Canal Nativo Android (`hub_de_apoio/digital_wellbeing`)
- Métodos suportados: `getPermissionStatus`, `requestPermissions`, `openUsageAccessSettings`, `openOverlaySettings`, `queryDailyUsage`, `listInstalledUserApps`, `configurePauseShield`, `stopPauseShield`.
- Permissões no `AndroidManifest.xml`: `PACKAGE_USAGE_STATS`, `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE` (`PauseShieldService` com `foregroundServiceType="specialUse"`).
- Qualquer recusa ou revogação de permissão degrada graciosamente para o Nível 1 (Flutter puro) sem crash.

## Motor Central de Notificações
- 3 perfis: `critical` (`hub_critical`, fura Horário de Silêncio), `gentle` (`hub_gentle`, respeita silêncio) e `contextual` (`hub_contextual`, silencioso, respeita silêncio).
- Janela deslizante de 7 dias limitada a `kMaxPendingNotificationSlots = 60` (reserva 4 slots do teto de 64 do iOS para snoozes e alertas contextuais).
- Diff idempotente por `occurrenceKey` contra `scheduled_notifications_index`.
- Callback background `@pragma('vm:entry-point') notificationTapBackground` trata ações rápidas de Remédios (`confirm`, `snooze_15m`, `skip`), Água (`water_quick_add`), Exercícios (`workout_confirm`, `workout_snooze_15m`) e Saúde Digital (`wellbeing_pause_done`).

## Envelope de Backup JSON (`formatVersion = 1`)
```json
{
  "formatVersion": 1,
  "exportedAt": "2026-12-16T12:00:00Z",
  "appVersion": "0.1.0",
  "core": { "settings": {}, "installedModules": [] },
  "modules": {
    "medications": { "medications": [], "schedules": [], "dosesLog": [] },
    "water": { "settings": [], "containers": [], "logs": [] },
    "workouts": { "plans": [], "logs": [] },
    "digital_wellbeing": { "settings": [], "monitoredApps": [], "pauseLogs": [] }
  }
}
```
Importação em transação única (`BackupImportMode.replace` ou `mergeLastWriteWins` comparando `updatedAt`), seguida de `notificationEngine.reconcileSchedule()`.
