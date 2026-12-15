import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/uuid_v7.dart';
import '../../../core/modules/app_module.dart';
import '../domain/water_models.dart';

/// Snapshot completo do dia para a tela Hoje e para a visão principal de Água.
class TodayWaterSnapshot {
  final WaterSetting settings;
  final List<WaterContainer> containers;
  final List<WaterLog> dayLogs;
  final int totalMl;
  final List<WaterDaySummary> last7Days;

  const TodayWaterSnapshot({
    required this.settings,
    required this.containers,
    required this.dayLogs,
    required this.totalMl,
    required this.last7Days,
  });

  double get progress => settings.dailyGoalMl > 0
      ? (totalMl / settings.dailyGoalMl).clamp(0.0, 1.0)
      : 0.0;

  bool get goalMet =>
      settings.dailyGoalMl > 0 && totalMl >= settings.dailyGoalMl;

  int get remainingMl => (settings.dailyGoalMl - totalMl).clamp(0, 999999);
}

/// Acesso a dados e seed padrão do Módulo Água.
class WaterDao {
  final AppDatabase db;

  const WaterDao(this.db);

  /// Garante existência de configuração padrão e 3 recipientes iniciais.
  Future<void> ensureDefaults() async {
    final now = nowUtcEpochMs();
    final existingSettings =
        await (db.select(db.waterSettings)
              ..where((t) => t.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();

    if (existingSettings == null) {
      await db
          .into(db.waterSettings)
          .insert(
            WaterSettingsCompanion.insert(
              id: Value(generateUuidV7()),
              dailyGoalMl: const Value(2000),
              wakeTimeMin: const Value(8 * 60),
              sleepTimeMin: const Value(22 * 60),
              reminderIntervalMin: const Value(120),
              silenceWhenGoalMet: const Value(true),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }

    final existingContainers = await (db.select(
      db.waterContainers,
    )..where((t) => t.deletedAt.isNull())).get();

    if (existingContainers.isEmpty) {
      final defaults = const [
        ('Copo', 200, 'glass', 1),
        ('Caneca', 350, 'mug', 2),
        ('Garrafa', 500, 'bottle', 3),
      ];
      for (final (label, vol, iconKey, sortOrder) in defaults) {
        await db
            .into(db.waterContainers)
            .insert(
              WaterContainersCompanion.insert(
                id: Value(generateUuidV7()),
                label: label,
                volumeMl: vol,
                iconKey: Value(iconKey),
                sortOrder: Value(sortOrder),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      }
    }
  }

  Future<WaterSetting> getOrCreateSettings() async {
    await ensureDefaults();
    return (db.select(db.waterSettings)
          ..where((t) => t.deletedAt.isNull())
          ..limit(1))
        .getSingle();
  }

  Future<List<WaterContainer>> getContainers() async {
    await ensureDefaults();
    return (db.select(db.waterContainers)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Future<void> saveSettings({
    required int dailyGoalMl,
    required int wakeTimeMin,
    required int sleepTimeMin,
    required int reminderIntervalMin,
    required bool silenceWhenGoalMet,
  }) async {
    final current = await getOrCreateSettings();
    await (db.update(
      db.waterSettings,
    )..where((t) => t.id.equals(current.id))).write(
      WaterSettingsCompanion(
        dailyGoalMl: Value(dailyGoalMl.clamp(250, 10000)),
        wakeTimeMin: Value(wakeTimeMin.clamp(0, 1439)),
        sleepTimeMin: Value(sleepTimeMin.clamp(0, 1439)),
        reminderIntervalMin: Value(reminderIntervalMin.clamp(30, 480)),
        silenceWhenGoalMet: Value(silenceWhenGoalMet),
        updatedAt: Value(nowUtcEpochMs()),
      ),
    );
  }

  Future<String> saveContainer({
    String? id,
    required String label,
    required int volumeMl,
    required String iconKey,
    int? sortOrder,
  }) async {
    final now = nowUtcEpochMs();
    final containerId = id ?? generateUuidV7();
    final existing = await (db.select(
      db.waterContainers,
    )..where((t) => t.id.equals(containerId))).getSingleOrNull();

    if (existing == null) {
      final count = (await getContainers()).length;
      await db
          .into(db.waterContainers)
          .insert(
            WaterContainersCompanion.insert(
              id: Value(containerId),
              label: label.trim(),
              volumeMl: volumeMl.clamp(50, 5000),
              iconKey: Value(iconKey),
              sortOrder: Value(sortOrder ?? (count + 1)),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    } else {
      await (db.update(
        db.waterContainers,
      )..where((t) => t.id.equals(containerId))).write(
        WaterContainersCompanion(
          label: Value(label.trim()),
          volumeMl: Value(volumeMl.clamp(50, 5000)),
          iconKey: Value(iconKey),
          sortOrder: sortOrder != null
              ? Value(sortOrder)
              : const Value.absent(),
          updatedAt: Value(now),
        ),
      );
    }
    return containerId;
  }

  Future<void> deleteContainer(String id) async {
    final now = nowUtcEpochMs();
    await (db.update(db.waterContainers)..where((t) => t.id.equals(id))).write(
      WaterContainersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<String> logWater({
    required int volumeMl,
    String? containerId,
    DateTime? loggedAt,
  }) async {
    final now = nowUtcEpochMs();
    final logId = generateUuidV7();
    final ts = (loggedAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch;

    await db
        .into(db.waterLogs)
        .insert(
          WaterLogsCompanion.insert(
            id: Value(logId),
            containerId: Value(containerId),
            volumeMl: volumeMl.clamp(1, 5000),
            loggedAt: ts,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return logId;
  }

  Future<void> undoWaterLog(String logId) async {
    final now = nowUtcEpochMs();
    await (db.update(db.waterLogs)..where((t) => t.id.equals(logId))).write(
      WaterLogsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<List<WaterLog>> getLogsInRange({
    required DateTime from,
    required DateTime to,
  }) {
    final fromMs = from.toUtc().millisecondsSinceEpoch;
    final toMs = to.toUtc().millisecondsSinceEpoch;
    return (db.select(db.waterLogs)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.loggedAt.isBiggerOrEqualValue(fromMs) &
                t.loggedAt.isSmallerOrEqualValue(toMs),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.loggedAt)]))
        .get();
  }

  Future<int> getDayTotalMl(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    final logs = await getLogsInRange(from: start, to: end);
    var sum = 0;
    for (final l in logs) {
      sum += l.volumeMl;
    }
    return sum;
  }

  Future<TodayWaterSnapshot> loadDaySnapshot(DateTime day) async {
    final settings = await getOrCreateSettings();
    final containers = await getContainers();
    final startOfDay = DateTime(day.year, day.month, day.day);
    final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);

    final weekStart = startOfDay.subtract(const Duration(days: 6));
    final weekLogs = await getLogsInRange(from: weekStart, to: endOfDay);

    final dayLogs = <WaterLog>[];
    final totalsByDayKey = <String, int>{};

    for (final log in weekLogs) {
      final localDt = DateTime.fromMillisecondsSinceEpoch(
        log.loggedAt,
        isUtc: true,
      ).toLocal();
      final key = '${localDt.year}-${localDt.month}-${localDt.day}';
      totalsByDayKey[key] = (totalsByDayKey[key] ?? 0) + log.volumeMl;
      if (localDt.year == day.year &&
          localDt.month == day.month &&
          localDt.day == day.day) {
        dayLogs.add(log);
      }
    }

    final last7Days = <WaterDaySummary>[];
    for (var i = 6; i >= 0; i--) {
      final d = startOfDay.subtract(Duration(days: i));
      final key = '${d.year}-${d.month}-${d.day}';
      last7Days.add(
        WaterDaySummary(
          date: d,
          totalMl: totalsByDayKey[key] ?? 0,
          goalMl: settings.dailyGoalMl,
        ),
      );
    }

    final todayKey = '${day.year}-${day.month}-${day.day}';
    return TodayWaterSnapshot(
      settings: settings,
      containers: containers,
      dayLogs: dayLogs,
      totalMl: totalsByDayKey[todayKey] ?? 0,
      last7Days: last7Days,
    );
  }

  Stream<TodayWaterSnapshot> watchDaySnapshot(DateTime day) {
    return db
        .customSelect(
          'SELECT COUNT(*) AS c FROM water_settings '
          'UNION ALL SELECT COUNT(*) FROM water_containers '
          'UNION ALL SELECT COUNT(*) FROM water_logs',
          readsFrom: {db.waterSettings, db.waterContainers, db.waterLogs},
        )
        .watch()
        .asyncMap((_) => loadDaySnapshot(day));
  }

  // ---------------------------------------------------------------------------
  // Backup / Restore JSON
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>> exportModuleData() async {
    final settings = await db.select(db.waterSettings).get();
    final containers = await db.select(db.waterContainers).get();
    final logs = await db.select(db.waterLogs).get();

    return {
      'settings': [
        for (final s in settings)
          {
            'id': s.id,
            'dailyGoalMl': s.dailyGoalMl,
            'wakeTimeMin': s.wakeTimeMin,
            'sleepTimeMin': s.sleepTimeMin,
            'reminderIntervalMin': s.reminderIntervalMin,
            'silenceWhenGoalMet': s.silenceWhenGoalMet,
            'createdAt': s.createdAt,
            'updatedAt': s.updatedAt,
            'deletedAt': s.deletedAt,
          },
      ],
      'containers': [
        for (final c in containers)
          {
            'id': c.id,
            'label': c.label,
            'volumeMl': c.volumeMl,
            'iconKey': c.iconKey,
            'sortOrder': c.sortOrder,
            'createdAt': c.createdAt,
            'updatedAt': c.updatedAt,
            'deletedAt': c.deletedAt,
          },
      ],
      'logs': [
        for (final l in logs)
          {
            'id': l.id,
            'containerId': l.containerId,
            'volumeMl': l.volumeMl,
            'loggedAt': l.loggedAt,
            'createdAt': l.createdAt,
            'updatedAt': l.updatedAt,
            'deletedAt': l.deletedAt,
          },
      ],
    };
  }

  Future<void> importModuleData(
    Map<String, Object?> data, {
    required BackupImportMode mode,
  }) async {
    if (mode == BackupImportMode.replace) {
      await db.delete(db.waterLogs).go();
      await db.delete(db.waterContainers).go();
      await db.delete(db.waterSettings).go();
    }

    final settingsRaw = (data['settings'] as List?) ?? const [];
    final containersRaw = (data['containers'] as List?) ?? const [];
    final logsRaw = (data['logs'] as List?) ?? const [];

    for (final item in settingsRaw) {
      if (item is! Map) continue;
      final m = item.map((k, v) => MapEntry(k.toString(), v));
      final id = m['id'] as String?;
      if (id == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.waterSettings,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) continue;
      }
      await db
          .into(db.waterSettings)
          .insertOnConflictUpdate(
            WaterSettingsCompanion.insert(
              id: Value(id),
              dailyGoalMl: Value((m['dailyGoalMl'] as num?)?.toInt() ?? 2000),
              wakeTimeMin: Value((m['wakeTimeMin'] as num?)?.toInt() ?? 480),
              sleepTimeMin: Value((m['sleepTimeMin'] as num?)?.toInt() ?? 1320),
              reminderIntervalMin: Value(
                (m['reminderIntervalMin'] as num?)?.toInt() ?? 120,
              ),
              silenceWhenGoalMet: Value(
                (m['silenceWhenGoalMet'] as bool?) ?? true,
              ),
              createdAt: Value(
                (m['createdAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              ),
              updatedAt: Value(
                incomingUpdated == 0 ? nowUtcEpochMs() : incomingUpdated,
              ),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
            ),
          );
    }

    for (final item in containersRaw) {
      if (item is! Map) continue;
      final m = item.map((k, v) => MapEntry(k.toString(), v));
      final id = m['id'] as String?;
      if (id == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.waterContainers,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) continue;
      }
      await db
          .into(db.waterContainers)
          .insertOnConflictUpdate(
            WaterContainersCompanion.insert(
              id: Value(id),
              label: (m['label'] as String?) ?? 'Copo',
              volumeMl: (m['volumeMl'] as num?)?.toInt() ?? 200,
              iconKey: Value((m['iconKey'] as String?) ?? 'glass'),
              sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
              createdAt: Value(
                (m['createdAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              ),
              updatedAt: Value(
                incomingUpdated == 0 ? nowUtcEpochMs() : incomingUpdated,
              ),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
            ),
          );
    }

    for (final item in logsRaw) {
      if (item is! Map) continue;
      final m = item.map((k, v) => MapEntry(k.toString(), v));
      final id = m['id'] as String?;
      if (id == null) continue;
      final incomingUpdated = (m['updatedAt'] as num?)?.toInt() ?? 0;
      if (mode == BackupImportMode.mergeLastWriteWins) {
        final current = await (db.select(
          db.waterLogs,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (current != null && current.updatedAt >= incomingUpdated) continue;
      }
      await db
          .into(db.waterLogs)
          .insertOnConflictUpdate(
            WaterLogsCompanion.insert(
              id: Value(id),
              containerId: Value(m['containerId'] as String?),
              volumeMl: (m['volumeMl'] as num?)?.toInt() ?? 200,
              loggedAt: (m['loggedAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              createdAt: Value(
                (m['createdAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
              ),
              updatedAt: Value(
                incomingUpdated == 0 ? nowUtcEpochMs() : incomingUpdated,
              ),
              deletedAt: Value((m['deletedAt'] as num?)?.toInt()),
            ),
          );
    }
  }
}
