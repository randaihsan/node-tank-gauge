import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'enums.dart';

@immutable
class TankGaugeLabels {
  const TankGaugeLabels({
    this.idle = 'IN-SERVICE (IDLE)',
    this.filling = 'FILLING',
    this.distribution = 'DISCHARGING',
    this.empty = 'TANK EMPTY',
    this.full = 'FULL CAPACITY',
    this.outOfService = 'OUT OF SERVICE',
    this.restricted = 'RESTRICTED',
  });

  final String idle;

  final String filling;

  final String distribution;

  final String empty;

  final String full;

  final String outOfService;

  final String restricted;

  String forStatus(TankStatus status) {
    switch (status) {
      case TankStatus.idle:
      case TankStatus.inService:
        return idle;
      case TankStatus.filling:
        return filling;
      case TankStatus.distribution:
        return distribution;
      case TankStatus.outOfService:
        return outOfService;
      case TankStatus.restricted:
        return restricted;
      case TankStatus.full:
        return full;
      case TankStatus.empty:
        return empty;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is TankGaugeLabels &&
      other.idle == idle &&
      other.filling == filling &&
      other.distribution == distribution &&
      other.empty == empty &&
      other.full == full &&
      other.outOfService == outOfService &&
      other.restricted == restricted;

  @override
  int get hashCode => Object.hash(
    idle,
    filling,
    distribution,
    empty,
    full,
    outOfService,
    restricted,
  );
}

@immutable
class TankExtraInfo {
  const TankExtraInfo({required this.label, required this.value});

  final String label;

  final String value;

  @override
  bool operator ==(Object other) =>
      other is TankExtraInfo && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);
}

@immutable
class TankAlarmState {
  const TankAlarmState({
    this.hh = false,
    this.h = false,
    this.l = false,
    this.ll = false,
  });

  static const TankAlarmState none = TankAlarmState();

  final bool hh;

  final bool h;

  final bool l;

  final bool ll;

  bool get any => hh || h || l || ll;

  bool get critical => hh || ll;

  @override
  bool operator ==(Object other) =>
      other is TankAlarmState &&
      other.hh == hh &&
      other.h == h &&
      other.l == l &&
      other.ll == ll;

  @override
  int get hashCode => Object.hash(hh, h, l, ll);

  @override
  String toString() => 'TankAlarmState(hh: $hh, h: $h, l: $l, ll: $ll)';
}

@immutable
class TankGaugePalette {
  const TankGaugePalette({
    required this.card,
    required this.textMain,
    required this.textSub,
    required this.border,
    required this.surface,
    required this.extraLabel,
    required this.extraValue,
    required this.isDark,
  });

  static const TankGaugePalette light = TankGaugePalette(
    card: Color(0xFFFFFFFF),
    textMain: Color(0xFF0F172A),
    textSub: Color(0xFF64748B),
    border: Color(0xFFE2E8F0),
    surface: Color(0xFFF1F5F9),
    extraLabel: Color(0xFF475569),
    extraValue: Color(0xFFB45309),
    isDark: false,
  );

  static const TankGaugePalette dark = TankGaugePalette(
    card: Color(0xFF0F172A),
    textMain: Color(0xFFF8FAFC),
    textSub: Color(0xFF94A3B8),
    border: Color(0xFF334155),
    surface: Color(0xFF1E293B),
    extraLabel: Color(0xFFF8FAFC),
    extraValue: Color(0xFFFDE047),
    isDark: true,
  );

  final Color card;

  final Color textMain;

  final Color textSub;

  final Color border;

  final Color surface;

  final Color extraLabel;

  final Color extraValue;

  final bool isDark;

  @override
  bool operator ==(Object other) =>
      other is TankGaugePalette &&
      other.card == card &&
      other.textMain == textMain &&
      other.textSub == textSub &&
      other.border == border &&
      other.surface == surface &&
      other.extraLabel == extraLabel &&
      other.extraValue == extraValue &&
      other.isDark == isDark;

  @override
  int get hashCode => Object.hash(
    card,
    textMain,
    textSub,
    border,
    surface,
    extraLabel,
    extraValue,
    isDark,
  );
}
