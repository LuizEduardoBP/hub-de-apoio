import 'package:drift/drift.dart';

import 'uuid_v7.dart';

/// Colunas padrão para entidades de domínio preparadas para sincronização futura.
///
/// Todas as entidades de domínio usam UUID v7 como chave primária e suportam
/// exclusão lógica (*soft delete*) via [deletedAt].
mixin SyncColumnsMixin on Table {
  TextColumn get id => text().clientDefault(generateUuidV7)();

  IntColumn get createdAt => integer().clientDefault(nowUtcEpochMs)();

  IntColumn get updatedAt => integer().clientDefault(nowUtcEpochMs)();

  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
