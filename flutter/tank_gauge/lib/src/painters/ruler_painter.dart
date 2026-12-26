import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../logic.dart';
import '../models.dart';

@immutable
class RulerMarker {
  const RulerMarker({
    required this.fraction,
    required this.label,
    required this.color,
    required this.critical,
    required this.active,
  });

  final double fraction;

  final String label;

  final Color color;

  final bool critical;

  final bool active;

  @override
  bool operator ==(Object other) =>
      other is RulerMarker &&
      other.fraction == fraction &&
      other.label == label &&
      other.color == color &&
      other.critical == critical &&
      other.active == active;

  @override
  int get hashCode => Object.hash(fraction, label, color, critical, active);
}

const double _majorLine = 12;
const double _labelGap = 5;

bool isMajorTick(int index, int ticks) =>
    index == 0 || index == ticks || index == (ticks / 2).round();

class RulerPainter extends CustomPainter {
  RulerPainter({
    required this.ticks,
    required this.maxCapacity,
    required this.fillScale,
    required this.onLeft,
    required this.palette,
    required this.baseStyle,
    required this.markers,
    required this.blink,
  }) : super(repaint: blink);

  final int ticks;

  final double maxCapacity;

  final double fillScale;

  final bool onLeft;

  final TankGaugePalette palette;

  final TextStyle baseStyle;

  final List<RulerMarker> markers;

  final Animation<double> blink;

  static TextStyle _labelStyle(TextStyle base, TankGaugePalette palette) =>
      base.copyWith(
        fontSize: 10,
        height: 1.2,
        fontWeight: FontWeight.w800,
        color: palette.textMain,
        letterSpacing: 0,
      );

  static double measureWidth({
    required int ticks,
    required double maxCapacity,
    required TextStyle baseStyle,
    required TankGaugePalette palette,
  }) {
    var widest = 16.0;
    for (var i = 0; i <= ticks; i++) {
      if (!isMajorTick(i, ticks)) continue;
      final painter = TextPainter(
        text: TextSpan(
          text: formatRulerValue(maxCapacity / ticks * i),
          style: _labelStyle(baseStyle, palette),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return (_majorLine + _labelGap + widest).ceilToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final line = Paint()..color = palette.textSub;
    for (var i = 0; i <= ticks; i++) {
      if (!isMajorTick(i, ticks)) continue;
      final y = h - (i / ticks) * h * fillScale;
      final x0 = onLeft ? size.width - _majorLine : 0.0;
      canvas.drawRect(Rect.fromLTWH(x0, y - 1, _majorLine, 2), line);
      final painter = TextPainter(
        text: TextSpan(
          text: formatRulerValue(maxCapacity / ticks * i),
          style: _labelStyle(baseStyle, palette),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = onLeft
          ? size.width - _majorLine - _labelGap - painter.width
          : _majorLine + _labelGap;
      painter.paint(canvas, Offset(x, y - painter.height / 2));
      painter.dispose();
    }

    for (final marker in markers) {
      final y = h - marker.fraction.clamp(0.0, 1.0) * h * fillScale;
      final length = marker.critical ? 12.0 : 9.0;
      final baseX = onLeft ? size.width : 0.0;
      final tipX = onLeft ? size.width - length : length;
      final triangle = Path()
        ..moveTo(baseX, y - 4)
        ..lineTo(tipX, y)
        ..lineTo(baseX, y + 4)
        ..close();
      canvas.drawPath(triangle, Paint()..color = marker.color);

      final opacity = marker.active ? 0.4 + 0.6 * blink.value : 1.0;
      final painter = TextPainter(
        text: TextSpan(
          text: marker.label,
          style: baseStyle.copyWith(
            fontSize: 7.5,
            height: 1,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
            color: marker.color.withValues(alpha: opacity),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = onLeft ? tipX - 3 - painter.width : tipX + 3;
      painter.paint(canvas, Offset(x, y - painter.height / 2));
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(RulerPainter oldDelegate) =>
      oldDelegate.ticks != ticks ||
      oldDelegate.maxCapacity != maxCapacity ||
      oldDelegate.fillScale != fillScale ||
      oldDelegate.onLeft != onLeft ||
      oldDelegate.palette != palette ||
      oldDelegate.baseStyle != baseStyle ||
      !_sameMarkers(oldDelegate.markers, markers);

  static bool _sameMarkers(List<RulerMarker> a, List<RulerMarker> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class InnerRulerPainter extends CustomPainter {
  const InnerRulerPainter({
    required this.ticks,
    required this.maxCapacity,
    required this.fillScale,
    required this.baseStyle,
  });

  final int ticks;

  final double maxCapacity;

  final double fillScale;

  final TextStyle baseStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final minor = Paint()..color = const Color(0xE68E97AE);
    final major = Paint()..color = const Color(0xFF7A7F88);
    final style = baseStyle.copyWith(
      fontSize: 10,
      height: 1.2,
      fontWeight: FontWeight.w900,
      letterSpacing: 0,
    );
    for (var i = 0; i <= ticks; i++) {
      final isMajor = isMajorTick(i, ticks);
      final y = (h - (i / ticks) * h * fillScale).clamp(1.0, h - 1.0);
      if (!isMajor) {
        canvas.drawRect(Rect.fromLTWH(0, y - 0.5, 10, 1), minor);
        continue;
      }
      canvas.drawRect(Rect.fromLTWH(0, y - 1, 15, 2), major);
      final text = formatRulerValue(maxCapacity / ticks * i);
      final halo = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..strokeJoin = StrokeJoin.round
              ..color = const Color(0xE6FFFFFF),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final fill = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(color: const Color(0xFF0F172A)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final top = (y - fill.height / 2).clamp(0.0, h - fill.height);
      halo.paint(canvas, Offset(19, top));
      fill.paint(canvas, Offset(19, top));
      halo.dispose();
      fill.dispose();
    }
  }

  @override
  bool shouldRepaint(InnerRulerPainter oldDelegate) =>
      oldDelegate.ticks != ticks ||
      oldDelegate.maxCapacity != maxCapacity ||
      oldDelegate.fillScale != fillScale ||
      oldDelegate.baseStyle != baseStyle;
}
