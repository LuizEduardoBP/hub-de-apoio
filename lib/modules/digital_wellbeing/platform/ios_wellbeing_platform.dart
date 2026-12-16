import 'digital_wellbeing_platform.dart';

/// Stub Nível 3 (iOS) com fallback automático e seguro para o Nível 1.
///
/// Integração futura no Xcode (Nível 3 — Screen Time & Shield):
/// - Requer aprovação do entitlement `com.apple.developer.family-controls`
///   na Apple Developer Account.
/// - Frameworks nativos: `FamilyControls` (autorização e `FamilyActivityPicker`),
///   `DeviceActivity` (`DeviceActivityMonitor` Extension para limites) e
///   `ManagedSettings` + `ShieldConfiguration` (tela de pausa gentil).
///
/// Enquanto as App Extensions Swift não estiverem configuradas no Xcode,
/// reporta [WellbeingCapabilityLevel.pureFlutter] para manter 100% do Nível 1
/// funcional sem permissões invasivas.
class IosWellbeingPlatform implements DigitalWellbeingPlatform {
  const IosWellbeingPlatform();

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
