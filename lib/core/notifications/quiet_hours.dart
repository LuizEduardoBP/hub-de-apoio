import '../modules/app_module.dart';

/// Configuração do Horário de Silêncio do Hub de Apoio.
///
/// Padrão: `22:00 – 07:00` (1320 a 420 minutos a partir da meia-noite).
/// Notificações de perfil `critical` furam o silêncio quando
/// [allowCriticalOverride] está habilitado (padrão `true`).
class QuietHoursConfig {
  static const String settingKey = 'quiet_hours';

  final bool enabled;

  /// Minuto do dia em que o silêncio inicia (`0..1439`). Padrão: `22:00` (`1320`).
  final int startMin;

  /// Minuto do dia em que o silêncio termina (`0..1439`). Padrão: `07:00` (`420`).
  final int endMin;

  /// Quando `true`, lembretes de perfil `critical` (ex.: Remédios) disparam
  /// normalmente mesmo durante o Horário de Silêncio.
  final bool allowCriticalOverride;

  const QuietHoursConfig({
    this.enabled = true,
    this.startMin = 22 * 60,
    this.endMin = 7 * 60,
    this.allowCriticalOverride = true,
  });

  factory QuietHoursConfig.fromJson(Map<String, Object?>? json) {
    if (json == null) return const QuietHoursConfig();
    return QuietHoursConfig(
      enabled: (json['enabled'] as bool?) ?? true,
      startMin: (json['startMin'] as num?)?.toInt() ?? 22 * 60,
      endMin: (json['endMin'] as num?)?.toInt() ?? 7 * 60,
      allowCriticalOverride: (json['allowCriticalOverride'] as bool?) ?? true,
    );
  }

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'startMin': startMin,
    'endMin': endMin,
    'allowCriticalOverride': allowCriticalOverride,
  };

  QuietHoursConfig copyWith({
    bool? enabled,
    int? startMin,
    int? endMin,
    bool? allowCriticalOverride,
  }) {
    return QuietHoursConfig(
      enabled: enabled ?? this.enabled,
      startMin: startMin ?? this.startMin,
      endMin: endMin ?? this.endMin,
      allowCriticalOverride:
          allowCriticalOverride ?? this.allowCriticalOverride,
    );
  }

  /// Verifica se o horário local de [dateTime] cai dentro da janela de silêncio.
  bool isWithinQuietHours(DateTime dateTime) {
    if (!enabled) return false;
    if (startMin == endMin) return false;

    final minuteOfDay = dateTime.hour * 60 + dateTime.minute;
    if (startMin < endMin) {
      // Janela no mesmo dia (ex.: 13:00 – 15:00)
      return minuteOfDay >= startMin && minuteOfDay < endMin;
    }
    // Janela que cruza a meia-noite (ex.: 22:00 – 07:00)
    return minuteOfDay >= startMin || minuteOfDay < endMin;
  }

  /// Decide se uma notificação com [profile] pode ser entregue em [dateTime].
  bool shouldAllow(NotificationProfile profile, DateTime dateTime) {
    if (!enabled) return true;
    if (profile == NotificationProfile.critical && allowCriticalOverride) {
      return true;
    }
    return !isWithinQuietHours(dateTime);
  }

  /// Formata um minuto do dia (`0..1439`) como `HH:mm`.
  static String formatMinutes(int minutes) {
    final normalized = ((minutes % 1440) + 1440) % 1440;
    final h = (normalized ~/ 60).toString().padLeft(2, '0');
    final m = (normalized % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get formattedRange =>
      '${formatMinutes(startMin)} – ${formatMinutes(endMin)}';

  @override
  bool operator ==(Object other) {
    return other is QuietHoursConfig &&
        other.enabled == enabled &&
        other.startMin == startMin &&
        other.endMin == endMin &&
        other.allowCriticalOverride == allowCriticalOverride;
  }

  @override
  int get hashCode =>
      Object.hash(enabled, startMin, endMin, allowCriticalOverride);
}
