import 'package:drift/drift.dart';

import '../../../core/database/sync_columns_mixin.dart';

/// Configurações de Saúde Digital / Pausa de Tela (Nível 1 + Nível 2 Android).
class WellbeingSettings extends Table with SyncColumnsMixin {
  /// Intervalo em minutos entre lembretes de pausa consciente (padrão 50 min).
  IntColumn get pauseIntervalMin => integer().withDefault(const Constant(50))();

  /// Duração da pausa guiada em segundos (padrão 300 s = 5 min).
  IntColumn get pauseDurationSec =>
      integer().withDefault(const Constant(300))();

  /// Lembrete suave de "Modo Noite" para desacelerar antes de dormir.
  BoolColumn get nightModeEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Início do Modo Noite em minutos desde 00:00 (padrão 22:00 = 1320).
  IntColumn get nightModeStartMin =>
      integer().withDefault(const Constant(22 * 60))();

  /// Liga/desliga notificações contextuais do Nível 1.
  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Liga/desliga monitoramento de apps + overlay gentil no Android (Nível 2).
  BoolColumn get androidMonitorEnabled =>
      boolean().withDefault(const Constant(false))();
}

/// Apps selecionados pelo usuário para monitoramento gentil no Android (Nível 2).
class WellbeingMonitoredApps extends Table with SyncColumnsMixin {
  /// Nome do pacote Android (ex.: `com.instagram.android`).
  /// Unicidade parcial (`WHERE deleted_at IS NULL`) garantida por índice SQL.
  TextColumn get packageName => text()();

  TextColumn get appLabel => text()();

  /// Limite diário opcional em minutos.
  IntColumn get dailyLimitMin => integer().nullable()();

  /// Limite contínuo por sessão em minutos (padrão 30 min).
  IntColumn get sessionLimitMin =>
      integer().nullable().withDefault(const Constant(30))();

  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// Histórico de pausas conscientes (agendadas, manuais ou via overlay Android).
@TableIndex(name: 'idx_wellbeing_pause_logs_logged_at', columns: {#loggedAt})
class WellbeingPauseLogs extends Table with SyncColumnsMixin {
  /// Origem do registro: `scheduled`, `manual` ou `app_overlay`.
  TextColumn get triggerKind => text()();

  /// Pacote Android de origem quando acionado por `app_overlay` (nullable).
  TextColumn get sourcePackage => text().nullable()();

  /// Duração em segundos da pausa realizada (ou planejada se pulada/estendida).
  IntColumn get durationSec => integer()();

  /// Resultado: `completed`, `extended` ou `skipped`.
  TextColumn get outcome => text()();

  /// Instante UTC em epoch ms.
  IntColumn get loggedAt => integer()();
}
