import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class SparklinePainter extends CustomPainter {
  const SparklinePainter({required this.history, required this.color});

  final List<double> history;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (history.length < 2) return;
    final maxV = history.reduce(math.max);
    final minV = history.reduce(math.min);
    final range = (maxV - minV) == 0 ? 1.0 : maxV - minV;
    final path = Path();
    for (var i = 0; i < history.length; i++) {
      final x = i / (history.length - 1) * size.width;
      final y = size.height * (1 - (((history[i] - minV) / range) * 0.8 + 0.1));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(SparklinePainter oldDelegate) =>
      oldDelegate.color != color || !_same(oldDelegate.history, history);

  static bool _same(List<double> a, List<double> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class StripesPainter extends CustomPainter {
  const StripesPainter({
    required this.first,
    required this.second,
    this.radius = 0,
  });

  final Color first;

  final Color second;

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas.drawRect(rect, Paint()..color = first);
    const step = 14.142;
    final stripe = Paint()..color = second;
    for (double x = -size.height; x < size.width + step; x += step * 2) {
      canvas.drawPath(
        Path()
          ..moveTo(x + step, size.height)
          ..lineTo(x + step * 2, size.height)
          ..lineTo(x + step * 2 + size.height, 0)
          ..lineTo(x + step + size.height, 0)
          ..close(),
        stripe,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(StripesPainter oldDelegate) =>
      oldDelegate.first != first ||
      oldDelegate.second != second ||
      oldDelegate.radius != radius;
}

class ArrowPainter extends CustomPainter {
  const ArrowPainter({required this.up, required this.color});

  final bool up;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.save();
    canvas.scale(s, s);
    final path = up
        ? (Path()
            ..moveTo(12, 20)
            ..lineTo(12, 4)
            ..moveTo(5, 11)
            ..lineTo(12, 4)
            ..lineTo(19, 11))
        : (Path()
            ..moveTo(12, 4)
            ..lineTo(12, 20)
            ..moveTo(19, 13)
            ..lineTo(12, 20)
            ..lineTo(5, 13));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..color = color.withValues(alpha: 0.4),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(ArrowPainter oldDelegate) =>
      oldDelegate.up != up || oldDelegate.color != color;
}
