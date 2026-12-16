import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/uuid_v7.dart';
import '../../../core/modules/app_module.dart';
import '../domain/wellbeing_models.dart';

/// Acesso a dados local do Módulo **Saúde Digital / Pausa de Tela**.
class WellbeingDao {
  final AppDatabase db;

  const WellbeingDao(this.db);

  // ---------------------------------------------------------------------------
  // Configurações
  // ---------------------------------------------------------------------------

  Future<WellbeingSetting> getOrCreateSettings() async {
    final existing =
        await (db.select(db.wellbeingSettings)
              ..where((t) => t.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return existing;

    final now = nowUtcEpochMs();
    final id = generateUuidV7();
    await db
        .into(db.wellbeingSettings)
        .insert(
          WellbeingSettingsCompanion.insert(
            id: Value(id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return (db.select(
      db.wellbeingSettings,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  Stream<WellbeingSetting> watchSettings() async* {
    await getOrCreateSettings();
    yield* (db.select(db.wellbeingSettings)
          ..where((t) => t.deletedAt.isNull())
          ..limit(1))
        .watchSingle();
  }

  Future<void> saveSettings({
    required int pauseIntervalMin,
    required int pauseDurationSec,
    required bool nightModeEnabled,
    required int nightModeStartMin,
    required bool remindersEnabled,
    required bool androidMonitorEnabled,
  }) async {
    final current = await getOrCreateSettings();
    await (db.update(
      db.wellbeingSettings,
    )..where((t) => t.id.equals(current.id))).write(
      WellbeingSettingsCompanion(
        pauseIntervalMin: Value(pauseIntervalMin),
        pauseDurationSec: Value(pauseDurationSec),
        nightModeEnabled: Value(nightModeEnabled),
        nightModeStartMin: Value(nightModeStartMin),
        remindersEnabled: Value(remindersEnabled),
        androidMonitorEnabled: Value(androidMonitorEnabled),
        updatedAt: Value(nowUtcEpochMs()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Apps monitorados (Nível 2 — Android)
  // ---------------------------------------------------------------------------

  Future<List<WellbeingMonitoredApp>> getMonitoredApps({
    bool activeOnly = false,
  }) {
    final query = db.select(db.wellbeingMonitoredApps)
      ..where((t) => t.deletedAt.isNull());
    if (activeOnly) {
      query.where((t) => t.active.equals(true));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.appLabel)]);
    return query.get();
  }

  Stream<List<WellbeingMonitoredApp>> watchMonitoredApps() {
    return (db.select(db.wellbeingMonitoredApps)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.appLabel)]))
        .watch();
  }

  Future<String> upsertMonitoredApp({
    required String packageName,
    required String appLabel,
    int? dailyLimitMin,
    int? sessionLimitMin = 30,
    bool active = true,
  }) async {
    final now = nowUtcEpochMs();
    final existing =
        await (db.select(db.wellbeingMonitoredApps)
              ..where(
                (t) => t.packageName.equals(packageName) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();

    if (existing != null) {
      await (db.update(
        db.wellbeingMonitoredApps,
      )..where((t) => t.id.equals(existing.id))).write(
        WellbeingMonitoredAppsCompanion(
          appLabel: Value(appLabel),
          dailyLimitMin: Value(dailyLimitMin),
          sessionLimitMin: Value(sessionLimitMin),
          active: Value(active),
          updatedAt: Value(now),
        ),
      );
      return existing.id;
    }

    final id = generateUuidV7();
    await db
        .into(db.wellbeingMonitoredApps)
        .insert(
          WellbeingMonitoredAppsCompanion.insert(
            id: Value(id),
            packageName: packageName,
            appLabel: appLabel,
            dailyLimitMin: Value(dailyLimitMin),
            sessionLimitMin: Value(sessionLimitMin),
            active: Value(active),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return id;
  }

  Future<void> setMonitoredAppActive(String id, bool active) async {
    await (db.update(
      db.wellbeingMonitoredApps,
    )..where((t) => t.id.equals(id))).write(
      WellbeingMonitoredAppsCompanion(
        active: Value(active),
        updatedAt: Value(nowUtcEpochMs()),
      ),
    );
  }

  Future<void> softDeleteMonitoredApp(String id) async {
    final now = nowUtcEpochMs();
    await (db.update(
      db.wellbeingMonitoredApps,
    )..where((t) => t.id.equals(id))).write(
      WellbeingMonitoredAppsCompanion(
        active: const Value(false),
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Registros de pausa
  // ---------------------------------------------------------------------------

  Future<String> logPause({
    required PauseTriggerKind triggerKind,
    String? sourcePackage,
    required int durationSec,
    required PauseOutcome outcome,
    DateTime? loggedAt,
  }) async {
    final now = nowUtcEpochMs();
    final loggedMs = (loggedAt ?? DateTime.now())
        .toUtc()
        .millisecondsSinceEpoch;
    final id = generateUuidV7();

    await db
        .into(db.wellbeingPauseLogs)
        .insert(
          WellbeingPauseLogsCompanion.insert(
            id: Value(id),
            triggerKind: triggerKind.dbValue,
            sourcePackage: Value(sourcePackage),
            durationSec: durationSec,
            outcome: outcome.dbValue,
            loggedAt: loggedMs,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return id;
  }

  Future<void> undoPauseLog(String logId) async {
    final now = nowUtcEpochMs();
    await (db.update(
      db.wellbeingPauseLogs,
    )..where((t) => t.id.equals(logId))).write(
      WellbeingPauseLogsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<List<WellbeingPauseLog>> getDayLogs(DateTime day) {
    final start = DateTime(day.year, day.month, day.day).toUtc();
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999).toUtc();
    return (db.select(db.wellbeingPauseLogs)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.loggedAt.isBetweenValues(
                  start.millisecondsSinceEpoch,
                  end.millisecondsSinceEpoch,
                ),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.loggedAt)]))
        .get();
  }

  Future<List<WellbeingPauseLog>> getRecentLogs({int limit = 20}) {
    return (db.select(db.wellbeingPauseLogs)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.loggedAt)])
          ..limit(limit))
        .get();
  }

  Stream<WellbeingDaySnapshot> watchDaySnapshot(DateTime day) async* {
    await getOrCreateSettings();
    final start = DateTime(day.year, day.month, day.day).toUtc();
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999).toUtc();

    final trigger = db.customSelect(
      'SELECT 1',
      readsFrom: {
        db.wellbeingSettings,
        db.wellbeingMonitoredApps,
        db.wellbeingPauseLogs,
      },
    );

    await for (final _ in trigger.watch()) {
      final settings = await getOrCreateSettings();
      final apps = await getMonitoredApps();
      final logs =
          await (db.select(db.wellbeingPauseLogs)
                ..where(
                  (t) =>
                      t.deletedAt.isNull() &
                      t.loggedAt.isBetweenValues(
                        start.millisecondsSinceEpoch,
                        end.millisecondsSinceEpoch,
                      ),
                )
                ..orderBy([(t) => OrderingTerm.desc(t.loggedAt)]))
              .get();

      yield WellbeingDaySnapshot(
        settings: settings,
        monitoredApps: apps,
        dayLogs: logs,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Backup / Restore JSON
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>> exportModuleData() async {
    final settings = await db.select(db.wellbeingSettings).get();
    final apps = await db.select(db.wellbeingMonitoredApps).get();
    final logs = await db.select(db.wellbeingPauseLogs).get();

    return {
      'settings': [
        for (final s in settings)
          {
            'id': s.id,
            'createdAt': s.createdAt,
            'updatedAt': s.updatedAt,
            'deletedAt': s.deletedAt,
            'pauseIntervalMin': s.pauseIntervalMin,
            'pauseDurationSec': s.pauseDurationSec,
            'nightModeEnabled': s.nightModeEnabled,
            'nightModeStartMin': s.nightModeStartMin,
            'remindersEnabled': s.remindersEnabled,
            'androidMonitorEnabled': s.androidMonitorEnabled,
          },
      ],
      'monitoredApps': [
        for (final a in apps)
          {
            'id': a.id,
            'createdAt': a.createdAt,
            'updatedAt': a.updatedAt,
            'deletedAt': a.deletedAt,
            'packageName': a.packageName,
            'appLabel': a.appLabel,
            'dailyLimitMin': a.dailyLimitMin,
            'sessionLimitMin': a.sessionLimitMin,
            'active': a.active,
          },
      ],
      'pauseLogs': [
        for (final l in logs)
          {
            'id': l.id,
            'createdAt': l.createdAt,
            'updatedAt': l.updatedAt,
            'deletedAt': l.deletedAt,
            'triggerKind': l.triggerKind,
            'sourcePackage': l.sourcePackage,
            'durationSec': l.durationSec,
            'outcome': l.outcome,
            'loggedAt': l.loggedAt,
          },
      ],
    };
  }

  Future<void> importModuleData(
    Map<String, Object?> data, {
    required BackupImportMode mode,
  }) async {
    if (mode == BackupImportMode.replace) {
      await db.delete(db.wellbeingPauseLogs).go();
      await db.delete(db.wellbeingMonitoredApps).go();
      await db.delete(db.wellbeingSettings).go();
    }

    for (final raw in (data['settings'] as List?) ?? const []) {
      final m = _asMap(raw);
      final id = m['id'] as String?;
      if (id == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final existing = await (db.select(
          db.wellbeingSettings,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing != null && existing.updatedAt >= incomingUpdated) {
          continue;
        }
      }
      await db
          .into(db.wellbeingSettings)
          .insertOnConflictUpdate(
            WellbeingSettingsCompanion.insert(
              id: Value(id),
              createdAt: Value((m['createdAt'] as num?)?.toInt() ?? 0),
              updatedAt: Value(incomingUpdated),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
              pauseIntervalMin: Value(
                (m['pauseIntervalMin'] as num?)?.toInt() ?? 50,
              ),
              pauseDurationSec: Value(
                (m['pauseDurationSec'] as num?)?.toInt() ?? 300,
              ),
              nightModeEnabled: Value((m['nightModeEnabled'] as bool?) ?? true),
              nightModeStartMin: Value(
                (m['nightModeStartMin'] as num?)?.toInt() ?? 22 * 60,
              ),
              remindersEnabled: Value((m['remindersEnabled'] as bool?) ?? true),
              androidMonitorEnabled: Value(
                (m['androidMonitorEnabled'] as bool?) ?? false,
              ),
            ),
          );
    }

    for (final raw in (data['monitoredApps'] as List?) ?? const []) {
      final m = _asMap(raw);
      final id = m['id'] as String?;
      final pkg = m['packageName'] as String?;
      if (id == null || pkg == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final existing = await (db.select(
          db.wellbeingMonitoredApps,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing != null && existing.updatedAt >= incomingUpdated) {
          continue;
        }
      }
      await db
          .into(db.wellbeingMonitoredApps)
          .insertOnConflictUpdate(
            WellbeingMonitoredAppsCompanion.insert(
              id: Value(id),
              packageName: pkg,
              appLabel: (m['appLabel'] as String?) ?? pkg,
              dailyLimitMin: Value((m['dailyLimitMin'] as num?)?.toInt()),
              sessionLimitMin: Value((m['sessionLimitMin'] as num?)?.toInt()),
              active: Value((m['active'] as bool?) ?? true),
              createdAt: Value((m['createdAt'] as num?)?.toInt() ?? 0),
              updatedAt: Value(incomingUpdated),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
            ),
          );
    }

    for (final raw in (data['pauseLogs'] as List?) ?? const []) {
      final m = _asMap(raw);
      final id = m['id'] as String?;
      if (id == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final existing = await (db.select(
          db.wellbeingPauseLogs,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing != null && existing.updatedAt >= incomingUpdated) {
          continue;
        }
      }
      await db
          .into(db.wellbeingPauseLogs)
          .insertOnConflictUpdate(
            WellbeingPauseLogsCompanion.insert(
              id: Value(id),
              triggerKind: (m['triggerKind'] as String?) ?? 'manual',
              sourcePackage: Value(m['sourcePackage'] as String?),
              durationSec: (m['durationSec'] as num?)?.toInt() ?? 300,
              outcome: (m['outcome'] as String?) ?? 'completed',
              loggedAt: (m['loggedAt'] as num?)?.toInt() ?? 0,
              createdAt: Value((m['createdAt'] as num?)?.toInt() ?? 0),
              updatedAt: Value(incomingUpdated),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
            ),
          );
    }
  }

  static Map<String, Object?> _asMap(Object? raw) {
    if (raw is Map<String, Object?>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }
}
