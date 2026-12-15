import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../database/uuid_v7.dart';
import 'app_module.dart';

/// Módulos futuros exibidos no Catálogo com selo "Em breve".
const List<UpcomingModuleInfo> kUpcomingModules = [
  UpcomingModuleInfo(
    id: 'digital_wellbeing',
    name: 'Saúde Digital',
    shortDescription:
        'Pausas conscientes de tela, blocos de foco e descanso noturno no seu ritmo.',
    icon: Icons.self_improvement_rounded,
    accentColor: Color(0xFF7B6EA6),
    category: ModuleCategory.wellbeing,
    phaseLabel: 'Fase 3',
  ),
];

/// Registro central dos módulos plugáveis do Hub de Apoio.
///
/// Mantém o desacoplamento do Core: apenas [bootstrap.dart] conhece as
/// implementações concretas e as injeta aqui.
class ModuleRegistry {
  final List<AppModule> _modules;
  final Map<String, AppModule> _byId;

  ModuleRegistry(List<AppModule> modules)
    : _modules = List.unmodifiable(
        [...modules]
          ..sort((a, b) => a.defaultSortOrder.compareTo(b.defaultSortOrder)),
      ),
      _byId = {for (final m in modules) m.id: m};

  List<AppModule> get allModules => _modules;

  AppModule? getById(String moduleId) => _byId[moduleId];

  /// Garante que todo módulo registrado tenha uma linha em `installed_modules`.
  Future<void> seedInstalledModules(AppDatabase db) async {
    final existing = await db.getAllInstalledModules();
    final existingIds = existing.map((e) => e.moduleId).toSet();
    final now = nowUtcEpochMs();

    for (final module in _modules) {
      if (!existingIds.contains(module.id)) {
        await db.upsertInstalledModule(
          InstalledModulesCompanion.insert(
            moduleId: module.id,
            enabled: Value(module.defaultEnabled),
            sortOrder: Value(module.defaultSortOrder),
            enabledAt: module.defaultEnabled
                ? Value(now)
                : const Value.absent(),
            updatedAt: Value(now),
          ),
        );
      }
    }
  }

  /// Observa a lista de módulos ativos ordenados conforme `installed_modules`.
  Stream<List<AppModule>> watchEnabledModules(AppDatabase db) {
    return db.watchAllInstalledModules().map((rows) {
      final result = <AppModule>[];
      for (final row in rows) {
        if (!row.enabled) continue;
        final module = _byId[row.moduleId];
        if (module != null) {
          result.add(module);
        }
      }
      return result;
    });
  }

  /// Retorna os módulos atualmente ativos.
  Future<List<AppModule>> getEnabledModules(AppDatabase db) async {
    final rows = await db.getAllInstalledModules();
    return [
      for (final row in rows)
        if (row.enabled && _byId[row.moduleId] != null) _byId[row.moduleId]!,
    ];
  }

  /// Ativa ou desativa um módulo preservando 100% do seu histórico.
  Future<void> setModuleEnabled(
    AppDatabase db, {
    required String moduleId,
    required bool enabled,
    Future<void> Function()? onChanged,
  }) async {
    final module = _byId[moduleId];
    if (module == null) return;

    final existing = await db.getAllInstalledModules();
    final hasRow = existing.any((e) => e.moduleId == moduleId);
    final now = nowUtcEpochMs();

    if (!hasRow) {
      await db.upsertInstalledModule(
        InstalledModulesCompanion.insert(
          moduleId: moduleId,
          enabled: Value(enabled),
          sortOrder: Value(module.defaultSortOrder),
          enabledAt: enabled ? Value(now) : const Value.absent(),
          updatedAt: Value(now),
        ),
      );
    } else {
      await db.setInstalledModuleEnabled(moduleId, enabled);
    }

    if (onChanged != null) {
      await onChanged();
    }
  }
}
