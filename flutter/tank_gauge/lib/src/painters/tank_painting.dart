import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../models.dart';

@immutable
class TankLiquidConfig {
  const TankLiquidConfig({
    required this.level,
    required this.wave,
    required this.waving,
    required this.color,
    required this.palette,
    required this.hasLiquid,
    required this.showSurface,
    required this.surface3D,
    required this.lowLevel,
    required this.muted,
  });

  final Animation<double> level;

  final Animation<double> wave;

  final bool waving;

  final Color color;

  final TankGaugePalette palette;

  final bool hasLiquid;

  final bool showSurface;

  final bool surface3D;

  final bool lowLevel;

  final bool muted;

  double get sloshAngle {
    if (!waving) return 0;
    final t = Curves.easeInOut.transform(wave.value.clamp(0.0, 1.0));
    return (-1.2 + 2.4 * t) * math.pi / 180;
  }

  bool differsFrom(TankLiquidConfig old) =>
      old.level != level ||
      old.wave != wave ||
      old.waving != waving ||
      old.color != color ||
      old.palette != palette ||
      old.hasLiquid != hasLiquid ||
      old.showSurface != showSurface ||
      old.surface3D != surface3D ||
      old.lowLevel != lowLevel ||
      old.muted != muted;
}

Path roundBottomPath(Rect rect, double bottomRadius) {
  final ry = math.min(bottomRadius, rect.height / 2);
  return Path()
    ..moveTo(rect.left, rect.top)
    ..lineTo(rect.left, rect.bottom - ry)
    ..arcTo(
      Rect.fromLTRB(rect.left, rect.bottom - 2 * ry, rect.right, rect.bottom),
      math.pi,
      -math.pi,
      false,
    )
    ..lineTo(rect.right, rect.top)
    ..close();
}

Path sloshedLiquidPath(Rect rect, double angle) {
  final dy = math.tan(angle) * rect.width / 2;
  return Path()
    ..moveTo(rect.left, rect.top - dy)
    ..lineTo(rect.right, rect.top + dy)
    ..lineTo(rect.right, rect.bottom + 40)
    ..lineTo(rect.left, rect.bottom + 40)
    ..close();
}

Color brighten(Color color, double factor) => Color.from(
  alpha: color.a,
  red: (color.r * factor).clamp(0.0, 1.0),
  green: (color.g * factor).clamp(0.0, 1.0),
  blue: (color.b * factor).clamp(0.0, 1.0),
);

List<double> greyscaleMatrix({double amount = 1, double brightness = 1}) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  final inv = 1 - amount;
  final b = brightness;
  return <double>[
    (lr * amount + inv) * b, lg * amount * b, lb * amount * b, 0, 0, //
    lr * amount * b, (lg * amount + inv) * b, lb * amount * b, 0, 0, //
    lr * amount * b, lg * amount * b, (lb * amount + inv) * b, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}
