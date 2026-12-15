import 'package:drift/drift.dart';

import 'uuid_v7.dart';

/// Estado de ativação e ordenação de cada módulo plugável.
///
/// Desativar um módulo apenas muda [enabled] para `false` — nunca apaga dados.
class InstalledModules extends Table {
  TextColumn get moduleId => text()();

  BoolColumn get enabled => boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  TextColumn get configJson => text().withDefault(const Constant('{}'))();

  IntColumn get enabledAt => integer().nullable()();

  IntColumn get updatedAt => integer().clientDefault(nowUtcEpochMs)();

  @override
  Set<Column<Object>> get primaryKey => {moduleId};
}

/// Preferências globais do Core em formato chave -> JSON.
///
/// Chaves previstas: `quiet_hours`, `onboarding_done`, `theme_mode`, `last_backup_at`.
class AppSettings extends Table {
  TextColumn get key => text()();

  TextColumn get valueJson => text()();

  IntColumn get updatedAt => integer().clientDefault(nowUtcEpochMs)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Índice local das notificações agendadas no sistema operacional.
///
/// Permite reconciliação idempotente (diff por [occurrenceKey]) e respeita
/// a cota de 60 slots pendentes (teto de 64 no iOS).
@TableIndex(
  name: 'idx_sched_notif_module_status',
  columns: {#moduleId, #status},
)
@TableIndex(name: 'idx_sched_notif_for', columns: {#scheduledFor})
class ScheduledNotificationsIndex extends Table {
  IntColumn get osNotificationId => integer()();

  TextColumn get moduleId => text()();

  TextColumn get entityId => text()();

  TextColumn get occurrenceKey => text().unique()();

  TextColumn get profile => text()();

  IntColumn get scheduledFor => integer()();

  TextColumn get status => text().withDefault(const Constant('scheduled'))();

  TextColumn get payloadJson => text().withDefault(const Constant('{}'))();

  IntColumn get updatedAt => integer().clientDefault(nowUtcEpochMs)();

  @override
  Set<Column<Object>> get primaryKey => {osNotificationId};
}
