import 'package:flutter/services.dart';

import 'digital_wellbeing_platform.dart';

/// Implementação Nível 2 (Android) via `MethodChannel` + código Kotlin nativo.
///
/// Usa `UsageStatsManager` (`PACKAGE_USAGE_STATS`), `SYSTEM_ALERT_WINDOW`
/// (overlay gentil anti-culpa) e `ForegroundService` leve. Em caso de erro de
/// canal ou permissão negada/revogada, degrada graciosamente para Nível 1
/// sem lançar exceções não tratadas.
class AndroidWellbeingPlatform implements DigitalWellbeingPlatform {
  static const String channelName = 'hub_de_apoio/digital_wellbeing';
  static const MethodChannel _defaultChannel = MethodChannel(channelName);

  final MethodChannel _channel;

  const AndroidWellbeingPlatform({MethodChannel? channel})
    : _channel = channel ?? _defaultChannel;

  @override
  WellbeingCapabilityLevel get capabilityLevel =>
      WellbeingCapabilityLevel.androidUsageOverlay;

  @override
  Future<WellbeingPermissionStatus> getPermissionStatus() async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'getPermissionStatus',
      );
      if (raw == null) {
        return const WellbeingPermissionStatus(
          usageAccessGranted: false,
          overlayGranted: false,
        );
      }
      return WellbeingPermissionStatus(
        usageAccessGranted: (raw['usageAccessGranted'] as bool?) ?? false,
        overlayGranted: (raw['overlayGranted'] as bool?) ?? false,
      );
    } on PlatformException {
      return const WellbeingPermissionStatus(
        usageAccessGranted: false,
        overlayGranted: false,
      );
    } on MissingPluginException {
      return const WellbeingPermissionStatus(
        usageAccessGranted: false,
        overlayGranted: false,
      );
    }
  }

  @override
  Future<bool> hasRequiredPermissions() async {
    final status = await getPermissionStatus();
    return status.allGranted;
  }

  @override
  Future<void> requestPermissions() async {
    try {
      await _channel.invokeMethod<void>('requestPermissions');
    } on PlatformException {
      // Fallback gracioso: mantém Nível 1.
    } on MissingPluginException {
      // Ambiente sem canal nativo.
    }
  }

  @override
  Future<void> openUsageAccessSettings() async {
    try {
      await _channel.invokeMethod<void>('openUsageAccessSettings');
    } on PlatformException {
      // Ignora silenciosamente se o fabricante não expor a tela.
    } on MissingPluginException {
      // Ambiente sem canal nativo.
    }
  }

  @override
  Future<void> openOverlaySettings() async {
    try {
      await _channel.invokeMethod<void>('openOverlaySettings');
    } on PlatformException {
      // Ignora silenciosamente.
    } on MissingPluginException {
      // Ambiente sem canal nativo.
    }
  }

  @override
  Future<List<AppUsageSnapshot>> queryDailyUsage(DateTime day) async {
    try {
      final startOfDay = DateTime(day.year, day.month, day.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final raw = await _channel.invokeListMethod<Object?>('queryDailyUsage', {
        'startEpochMs': startOfDay.millisecondsSinceEpoch,
        'endEpochMs': endOfDay.millisecondsSinceEpoch,
      });
      if (raw == null) return const [];
      return [
        for (final entry in raw)
          if (entry is Map<Object?, Object?>) AppUsageSnapshot.fromMap(entry),
      ]..sort((a, b) => b.usageMinutes.compareTo(a.usageMinutes));
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Future<List<InstalledAppInfo>> listInstalledUserApps() async {
    try {
      final raw = await _channel.invokeListMethod<Object?>(
        'listInstalledUserApps',
      );
      if (raw == null) return const [];
      return [
        for (final entry in raw)
          if (entry is Map<Object?, Object?>) InstalledAppInfo.fromMap(entry),
      ]..sort(
        (a, b) => a.appLabel.toLowerCase().compareTo(b.appLabel.toLowerCase()),
      );
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Future<void> configurePauseShield(PauseShieldPolicy policy) async {
    try {
      if (!policy.enabled || policy.rules.isEmpty) {
        await stopPauseShield();
        return;
      }
      final hasPerms = await hasRequiredPermissions();
      if (!hasPerms) {
        await stopPauseShield();
        return;
      }
      await _channel.invokeMethod<void>('configurePauseShield', policy.toMap());
    } on PlatformException {
      // Degrada graciosamente para Nível 1 sem travar o app.
    } on MissingPluginException {
      // Ambiente sem canal nativo.
    }
  }

  @override
  Future<void> stopPauseShield() async {
    try {
      await _channel.invokeMethod<void>('stopPauseShield');
    } on PlatformException {
      // Sem impacto na experiência do usuário.
    } on MissingPluginException {
      // Ambiente sem canal nativo.
    }
  }
}
