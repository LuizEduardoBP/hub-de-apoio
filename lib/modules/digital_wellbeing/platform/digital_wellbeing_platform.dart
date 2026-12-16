import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'android_wellbeing_platform.dart';
import 'ios_wellbeing_platform.dart';
import 'pure_flutter_wellbeing_platform.dart';

/// Nível de capacidade de Saúde Digital disponível no dispositivo atual.
enum WellbeingCapabilityLevel {
  /// Nível 1: Flutter puro (pausas conscientes + notificações contextuais).
  pureFlutter,

  /// Nível 2 (Android): UsageStatsManager + overlay gentil sobre outros apps.
  androidUsageOverlay,

  /// Nível 3 (iOS): FamilyControls / DeviceActivity / ManagedSettings (futuro).
  iosScreenTime,
}

/// Estado granular das permissões nativas do Nível 2 (Android).
class WellbeingPermissionStatus {
  final bool usageAccessGranted;
  final bool overlayGranted;

  const WellbeingPermissionStatus({
    required this.usageAccessGranted,
    required this.overlayGranted,
  });

  bool get allGranted => usageAccessGranted && overlayGranted;
}

/// Metadados de um app instalado elegível para monitoramento gentil.
class InstalledAppInfo {
  final String packageName;
  final String appLabel;

  const InstalledAppInfo({required this.packageName, required this.appLabel});

  factory InstalledAppInfo.fromMap(Map<Object?, Object?> map) {
    return InstalledAppInfo(
      packageName: (map['packageName'] as String?) ?? '',
      appLabel: (map['appLabel'] as String?) ?? '',
    );
  }
}

/// Resumo de tempo de uso de um app em um determinado dia.
class AppUsageSnapshot {
  final String packageName;
  final String appLabel;
  final int usageMinutes;
  final int? lastUsedEpochMs;

  const AppUsageSnapshot({
    required this.packageName,
    required this.appLabel,
    required this.usageMinutes,
    this.lastUsedEpochMs,
  });

  factory AppUsageSnapshot.fromMap(Map<Object?, Object?> map) {
    return AppUsageSnapshot(
      packageName: (map['packageName'] as String?) ?? '',
      appLabel: (map['appLabel'] as String?) ?? '',
      usageMinutes: (map['usageMinutes'] as num?)?.toInt() ?? 0,
      lastUsedEpochMs: (map['lastUsedEpochMs'] as num?)?.toInt(),
    );
  }
}

/// Regra de monitoramento de um app enviada ao serviço nativo.
class MonitoredAppRule {
  final String packageName;
  final String appLabel;
  final int? dailyLimitMin;
  final int? sessionLimitMin;

  const MonitoredAppRule({
    required this.packageName,
    required this.appLabel,
    this.dailyLimitMin,
    this.sessionLimitMin,
  });

  Map<String, Object?> toMap() => {
    'packageName': packageName,
    'appLabel': appLabel,
    'dailyLimitMin': dailyLimitMin,
    'sessionLimitMin': sessionLimitMin,
  };
}

/// Política completa enviada ao escudo/overlay gentil de pausa.
class PauseShieldPolicy {
  final bool enabled;
  final int pauseDurationSec;
  final List<MonitoredAppRule> rules;

  const PauseShieldPolicy({
    required this.enabled,
    required this.pauseDurationSec,
    required this.rules,
  });

  Map<String, Object?> toMap() => {
    'enabled': enabled,
    'pauseDurationSec': pauseDurationSec,
    'rules': [for (final r in rules) r.toMap()],
  };
}

/// Porta abstrata entre o módulo Saúde Digital e recursos nativos (Android/iOS).
///
/// O Core nunca importa código nativo; esta interface permite fallback
/// gracioso para o Nível 1 e injeção de fakes em testes unitários/widget.
abstract interface class DigitalWellbeingPlatform {
  WellbeingCapabilityLevel get capabilityLevel;

  /// Retorna `true` quando todas as permissões necessárias ao nível atual
  /// estão concedidas (sempre `true` no Nível 1).
  Future<bool> hasRequiredPermissions();

  /// Retorna o estado detalhado das permissões nativas (ex.: Uso + Overlay).
  Future<WellbeingPermissionStatus> getPermissionStatus();

  /// Solicita/abre a tela de permissões pendentes no sistema operacional.
  Future<void> requestPermissions();

  /// Abre diretamente as configurações de Acesso de Uso (Android).
  Future<void> openUsageAccessSettings();

  /// Abre diretamente as configurações de Exibir sobre outros apps (Android).
  Future<void> openOverlaySettings();

  /// Consulta o tempo de uso diário por app (vazio no Nível 1 ou sem permissão).
  Future<List<AppUsageSnapshot>> queryDailyUsage(DateTime day);

  /// Lista apps de usuário instalados para escolha de monitoramento.
  Future<List<InstalledAppInfo>> listInstalledUserApps();

  /// Configura e ativa (ou pausa) o escudo de pausa nativo.
  Future<void> configurePauseShield(PauseShieldPolicy policy);

  /// Interrompe imediatamente o serviço nativo de monitoramento/overlay.
  Future<void> stopPauseShield();
}

/// Cria a implementação adequada à plataforma em tempo de execução.
DigitalWellbeingPlatform createDefaultWellbeingPlatform() {
  if (kIsWeb) return const PureFlutterWellbeingPlatform();
  if (Platform.isAndroid) return const AndroidWellbeingPlatform();
  if (Platform.isIOS) return const IosWellbeingPlatform();
  return const PureFlutterWellbeingPlatform();
}
