import 'digital_wellbeing_platform.dart';

/// Implementação Nível 1 (Flutter puro): zero permissão especial.
///
/// Utilizada como fallback padrão em plataformas sem integração nativa ou
/// quando o usuário opta apenas por Pausas Conscientes via notificações locais.
class PureFlutterWellbeingPlatform implements DigitalWellbeingPlatform {
  const PureFlutterWellbeingPlatform();

  @override
  WellbeingCapabilityLevel get capabilityLevel =>
      WellbeingCapabilityLevel.pureFlutter;

  @override
  Future<bool> hasRequiredPermissions() async => true;

  @override
  Future<WellbeingPermissionStatus> getPermissionStatus() async =>
      const WellbeingPermissionStatus(
        usageAccessGranted: false,
        overlayGranted: false,
      );

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> openUsageAccessSettings() async {}

  @override
  Future<void> openOverlaySettings() async {}

  @override
  Future<List<AppUsageSnapshot>> queryDailyUsage(DateTime day) async =>
      const [];

  @override
  Future<List<InstalledAppInfo>> listInstalledUserApps() async => const [];

  @override
  Future<void> configurePauseShield(PauseShieldPolicy policy) async {}

  @override
  Future<void> stopPauseShield() async {}
}
