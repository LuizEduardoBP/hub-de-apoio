import 'package:flutter/material.dart';

/// Unidades de dosagem suportadas no cadastro de medicamentos.
enum DosageUnit {
  mg('mg', 'mg'),
  ml('ml', 'ml'),
  drops('drops', 'gotas'),
  tablet('tablet', 'comp.'),
  capsule('capsule', 'cáps.'),
  puff('puff', 'jatos'),
  other('other', 'outro');

  final String code;
  final String label;

  const DosageUnit(this.code, this.label);

  static DosageUnit fromCode(String code) {
    return DosageUnit.values.firstWhere(
      (e) => e.code == code,
      orElse: () => DosageUnit.other,
    );
  }
}

/// Instrução de uso associada ao medicamento.
enum MedicationInstruction {
  fasting('fasting', 'Em jejum'),
  withFood('with_food', 'Com comida'),
  free('free', 'Horário livre');

  final String code;
  final String label;

  const MedicationInstruction(this.code, this.label);

  static MedicationInstruction fromCode(String code) {
    return MedicationInstruction.values.firstWhere(
      (e) => e.code == code,
      orElse: () => MedicationInstruction.free,
    );
  }
}

/// Os 5 formatos de agenda suportados na Fase 1.
enum MedicationScheduleKind {
  fixedTimes(
    'fixed_times',
    'Horários fixos',
    'Todos os dias nos horários escolhidos (ex.: 08:00 e 20:00)',
  ),
  intervalHours(
    'interval_hours',
    'A cada X horas',
    'Repete em intervalos regulares (ex.: a cada 8 horas)',
  ),
  specificWeekdays(
    'specific_weekdays',
    'Dias específicos',
    'Somente nos dias da semana marcados (ex.: Seg, Qua e Sex)',
  ),
  tempCycleDays(
    'temp_cycle_days',
    'Ciclo temporário',
    'Tratamento com duração definida (ex.: 7 dias) e encerramento automático',
  ),
  asNeeded(
    'as_needed',
    'Se necessário',
    'Sem alarme fixo — registre em 1 toque sempre que precisar',
  );

  final String code;
  final String label;
  final String description;

  const MedicationScheduleKind(this.code, this.label, this.description);

  static MedicationScheduleKind fromCode(String code) {
    return MedicationScheduleKind.values.firstWhere(
      (e) => e.code == code,
      orElse: () => MedicationScheduleKind.fixedTimes,
    );
  }
}

/// Status de um registro de dose em `medication_doses_log`.
enum DoseLogStatus {
  taken('taken', 'Tomada'),
  skipped('skipped', 'Pulada'),
  snoozed('snoozed', 'Adiada');

  final String code;
  final String label;

  const DoseLogStatus(this.code, this.label);

  static DoseLogStatus fromCode(String code) {
    return DoseLogStatus.values.firstWhere(
      (e) => e.code == code,
      orElse: () => DoseLogStatus.taken,
    );
  }
}

/// Helpers para bitmask de dias da semana (`DateTime.monday == 1 .. sunday == 7`).
///
/// Seg=1, Ter=2, Qua=4, Qui=8, Sex=16, Sáb=32, Dom=64.
abstract final class WeekdayMask {
  static const int monday = 1 << 0;
  static const int tuesday = 1 << 1;
  static const int wednesday = 1 << 2;
  static const int thursday = 1 << 3;
  static const int friday = 1 << 4;
  static const int saturday = 1 << 5;
  static const int sunday = 1 << 6;
  static const int all = 127;

  static int bitForWeekday(int weekday) {
    assert(weekday >= 1 && weekday <= 7);
    return 1 << (weekday - 1);
  }

  static bool containsWeekday(int mask, int weekday) {
    return (mask & bitForWeekday(weekday)) != 0;
  }

  static int toggleWeekday(int mask, int weekday) {
    return mask ^ bitForWeekday(weekday);
  }

  static int fromWeekdays(Iterable<int> weekdays) {
    var mask = 0;
    for (final day in weekdays) {
      if (day >= 1 && day <= 7) {
        mask |= bitForWeekday(day);
      }
    }
    return mask;
  }

  static const Map<int, String> shortLabels = {
    DateTime.monday: 'Seg',
    DateTime.tuesday: 'Ter',
    DateTime.wednesday: 'Qua',
    DateTime.thursday: 'Qui',
    DateTime.friday: 'Sex',
    DateTime.saturday: 'Sáb',
    DateTime.sunday: 'Dom',
  };

  static String describe(int mask) {
    if (mask == all) return 'Todos os dias';
    final parts = <String>[];
    for (var d = 1; d <= 7; d++) {
      if (containsWeekday(mask, d)) {
        parts.add(shortLabels[d]!);
      }
    }
    return parts.isEmpty ? 'Nenhum dia' : parts.join(', ');
  }
}

/// Paleta acolhedora de tokens de cor para diferenciar medicamentos.
abstract final class MedicationColors {
  static const Map<String, Color> palette = {
    'sage': Color(0xFF4F8A6E),
    'terracotta': Color(0xFFC97B59),
    'ocean': Color(0xFF4C7F99),
    'lavender': Color(0xFF7B6EA6),
    'ochre': Color(0xFFB88A44),
    'rose': Color(0xFFB86B77),
  };

  static Color resolve(String token) => palette[token] ?? palette['sage']!;
}

/// Formata número removendo `.0` desnecessário (ex.: `500.0` -> `500`).
String formatAmount(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(1).replaceAll('.', ',');
}

/// Formata data local como `YYYY-MM-DD`.
String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Faz parse de `YYYY-MM-DD` para DateTime local à meia-noite.
DateTime parseIsoDate(String isoDate) {
  final parts = isoDate.split('-');
  if (parts.length != 3) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// Formata `DateTime` como `HH:mm`.
String formatTimeHm(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
