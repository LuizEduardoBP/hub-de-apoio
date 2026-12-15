# Protocolo de Dados Locais, Notificações e Backup — Hub de Apoio

## Banco Local Drift / SQLite (`schemaVersion = 2`)
- `PRAGMA foreign_keys = ON` e `PRAGMA journal_mode = WAL` ativados em `beforeOpen`.
- Migração `v1 → v2` (`onUpgrade` para `from < 2`) cria as 5 tabelas da Fase 2 (`water_*` e `workout_*`) e índices preservando 100% dos dados da v1.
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

## Motor Central de Notificações
- 3 perfis: `critical` (`hub_critical`, fura Horário de Silêncio), `gentle` (`hub_gentle`, respeita silêncio) e `contextual` (`hub_contextual`, silencioso, respeita silêncio).
- Janela deslizante de 7 dias limitada a `kMaxPendingNotificationSlots = 60` (reserva 4 slots do teto de 64 do iOS para snoozes e alertas contextuais).
- Diff idempotente por `occurrenceKey` contra `scheduled_notifications_index`.
- Callback background `@pragma('vm:entry-point') notificationTapBackground` trata `confirm` (*Tomei*), `snooze_15m` (*Adiar 15 min*) e `skip` (*Pular*).

## Envelope de Backup JSON (`formatVersion = 1`)
```json
{
  "formatVersion": 1,
  "exportedAt": "2026-12-15T15:00:00Z",
  "appVersion": "0.1.0",
  "core": { "settings": {}, "installedModules": [] },
  "modules": { "medications": { "medications": [], "schedules": [], "dosesLog": [] } }
}
```
Importação em transação única (`BackupImportMode.replace` ou `mergeLastWriteWins` comparando `updatedAt`), seguida de `notificationEngine.reconcileSchedule()`.
