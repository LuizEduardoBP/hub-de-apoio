import 'package:drift/drift.dart';

import '../../../core/database/sync_columns_mixin.dart';

/// Configurações de hidratação do Módulo Água.
class WaterSettings extends Table with SyncColumnsMixin {
  IntColumn get dailyGoalMl => integer().withDefault(const Constant(2000))();

  /// Início da janela acordada em minutos desde 00:00 (padrão 08:00 = 480).
  IntColumn get wakeTimeMin => integer().withDefault(const Constant(480))();

  /// Fim da janela acordada em minutos desde 00:00 (padrão 22:00 = 1320).
  IntColumn get sleepTimeMin => integer().withDefault(const Constant(1320))();

  /// Intervalo entre lembretes gentis em minutos (padrão 120 min = 2h).
  IntColumn get reminderIntervalMin =>
      integer().withDefault(const Constant(120))();

  /// Quando `true`, cancela lembretes restantes do dia ao atingir `dailyGoalMl`.
  BoolColumn get silenceWhenGoalMet =>
      boolean().withDefault(const Constant(true))();
}

/// Atalhos de recipientes cadastrados pelo usuário (ex.: Copo 200 ml).
class WaterContainers extends Table with SyncColumnsMixin {
  TextColumn get label => text()();

  IntColumn get volumeMl => integer()();

  /// Valores sugeridos: `glass`, `mug`, `bottle`, `pitcher`.
  TextColumn get iconKey => text().withDefault(const Constant('glass'))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Registros de consumo de água.
@TableIndex(name: 'idx_water_logs_logged_at', columns: {#loggedAt})
class WaterLogs extends Table with SyncColumnsMixin {
  TextColumn get containerId => text().nullable().references(
    WaterContainers,
    #id,
    onDelete: KeyAction.setNull,
  )();

  IntColumn get volumeMl => integer()();

  IntColumn get loggedAt => integer()();
}
