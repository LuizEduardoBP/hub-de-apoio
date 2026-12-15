import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/uuid_v7.dart';
import '../modules/app_module.dart';
import '../modules/module_registry.dart';

/// Versão atual do envelope JSON de backup local.
const int kBackupFormatVersion = 1;
const String kAppVersion = '0.1.0';

/// Resultado da importação de um backup JSON.
class BackupImportSummary {
  final int settingsImported;
  final int modulesImported;
  final DateTime exportedAt;

  const BackupImportSummary({
    required this.settingsImported,
    required this.modulesImported,
    required this.exportedAt,
  });
}

/// Serviço de exportação e restauração local em JSON versionado por módulo.
class BackupService {
  final AppDatabase db;
  final ModuleRegistry registry;

  const BackupService({required this.db, required this.registry});

  /// Exporta todas as configurações do Core e os dados de cada módulo registrado.
  Future<Map<String, Object?>> exportToMap() async {
    final settingsRows = await db.getAllSettings();
    final installedRows = await db.getAllInstalledModules();

    final settingsMap = <String, Object?>{};
    for (final row in settingsRows) {
      settingsMap[row.key] = jsonDecode(row.valueJson);
    }

    final installedList = [
      for (final row in installedRows)
        {
          'moduleId': row.moduleId,
          'enabled': row.enabled,
          'sortOrder': row.sortOrder,
          'configJson': row.configJson,
          'enabledAt': row.enabledAt,
          'updatedAt': row.updatedAt,
        },
    ];

    final modulesPayload = <String, Object?>{};
    for (final module in registry.allModules) {
      modulesPayload[module.id] = await module.exportData(db);
    }

    final nowIso = DateTime.now().toUtc().toIso8601String();
    await db.putSettingJson('last_backup_at', {'iso': nowIso});

    return {
      'formatVersion': kBackupFormatVersion,
      'exportedAt': nowIso,
      'appVersion': kAppVersion,
      'core': {'settings': settingsMap, 'installedModules': installedList},
      'modules': modulesPayload,
    };
  }

  /// Exporta o backup completo como string JSON formatada.
  Future<String> exportToJsonString() async {
    final map = await exportToMap();
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Restaura o backup JSON em uma transação atômica única.
  Future<BackupImportSummary> importFromJsonString(
    String rawJson, {
    BackupImportMode mode = BackupImportMode.replace,
  }) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('Arquivo de backup inválido: JSON esperado.');
    }

    final root = decoded.map((k, v) => MapEntry(k.toString(), v));
    final version = (root['formatVersion'] as num?)?.toInt();
    if (version == null || version > kBackupFormatVersion) {
      throw FormatException(
        'Versão de backup não suportada: ${version ?? "desconhecida"}.',
      );
    }

    final exportedAtRaw = root['exportedAt'] as String?;
    final exportedAt = exportedAtRaw != null
        ? (DateTime.tryParse(exportedAtRaw) ?? DateTime.now().toUtc())
        : DateTime.now().toUtc();

    final core = _asMap(root['core']);
    final settings = _asMap(core['settings']);
    final installedRaw = (core['installedModules'] as List?) ?? const [];
    final modulesMap = _asMap(root['modules']);

    var settingsCount = 0;
    var modulesCount = 0;

    await db.transaction(() async {
      if (mode == BackupImportMode.replace) {
        await db.delete(db.appSettings).go();
      }

      for (final entry in settings.entries) {
        final value = entry.value;
        final mapValue = value is Map
            ? value.map((k, v) => MapEntry(k.toString(), v))
            : <String, Object?>{'value': value};
        await db.putSettingJson(entry.key, mapValue);
        settingsCount++;
      }

      for (final item in installedRaw) {
        if (item is! Map) continue;
        final m = item.map((k, v) => MapEntry(k.toString(), v));
        final moduleId = m['moduleId'] as String?;
        if (moduleId == null) continue;
        await db.upsertInstalledModule(
          InstalledModulesCompanion.insert(
            moduleId: moduleId,
            enabled: Value((m['enabled'] as bool?) ?? false),
            sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
            configJson: Value((m['configJson'] as String?) ?? '{}'),
            enabledAt: Value((m['enabledAt'] as num?)?.toInt()),
            updatedAt: Value(
              (m['updatedAt'] as num?)?.toInt() ?? nowUtcEpochMs(),
            ),
          ),
        );
      }

      for (final module in registry.allModules) {
        final moduleData = _asMap(modulesMap[module.id]);
        if (moduleData.isEmpty && mode == BackupImportMode.mergeLastWriteWins) {
          continue;
        }
        await module.importData(db, moduleData, mode: mode);
        modulesCount++;
      }
    });

    return BackupImportSummary(
      settingsImported: settingsCount,
      modulesImported: modulesCount,
      exportedAt: exportedAt,
    );
  }

  static Map<String, Object?> _asMap(Object? value) {
    if (value is Map<String, Object?>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }
}
