import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models.dart';
import 'tank_painting.dart';

class FlatTankBackPainter extends CustomPainter {
  const FlatTankBackPainter({required this.palette});

  final TankGaugePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final outer = RRect.fromRectAndRadius(
      Rect.fromLTRB(-12, h - 13, w + 12, h + 17),
      const Radius.circular(8),
    );
    final inner = RRect.fromRectAndRadius(
      Rect.fromLTRB(-2, h - 13, w + 2, h + 2),
      const Radius.circular(1),
    );
    canvas.drawDRRect(outer, inner, Paint()..color = palette.border);

    final body = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );
    canvas.drawRRect(body, Paint()..color = palette.surface);
  }

  @override
  bool shouldRepaint(FlatTankBackPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

class FlatTankLiquidPainter extends CustomPainter {
  FlatTankLiquidPainter({required this.config})
    : super(repaint: Listenable.merge([config.level, config.wave]));

  final TankLiquidConfig config;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fraction = config.level.value.clamp(0.0, 1.0);

    if (config.hasLiquid && fraction > 0) {
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(2),
          const Radius.circular(4),
        ),
      );
      final levelY = h - fraction * h;
      if (config.waving) {
        final t = config.wave.value;
        _wave(canvas, w, h, levelY, t * 2, config.color.withValues(alpha: 0.5));
        _wave(canvas, w, h, levelY, -t * 3, config.color);
      } else {
        canvas.drawRect(
          Rect.fromLTRB(0, levelY, w, h + 1),
          Paint()..color = config.color,
        );
      }
      canvas.restore();
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(1),
        const Radius.circular(5),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = config.palette.textSub,
    );
  }

  void _wave(
    Canvas canvas,
    double w,
    double h,
    double levelY,
    double phase,
    Color color,
  ) {
    final path = Path()..moveTo(0, h + 1);
    for (double x = 0; x <= w + 2; x += 2) {
      final a = 2 * math.pi * (x / w + phase);
      path.lineTo(x, levelY - 11 + 3.65 * (1 - math.cos(a)));
    }
    path
      ..lineTo(w, h + 1)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(FlatTankLiquidPainter oldDelegate) =>
      config.differsFrom(oldDelegate.config);
}
