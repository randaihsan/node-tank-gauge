import 'package:flutter/widgets.dart';

import '../models.dart';
import 'tank_painting.dart';

class CylinderTankBackPainter extends CustomPainter {
  const CylinderTankBackPainter({required this.palette});

  final TankGaugePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final foundation = Rect.fromLTRB(-12, h - 18, w + 12, h + 18);
    canvas.drawOval(
      foundation.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x26000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawOval(foundation, Paint()..color = palette.surface);
    canvas.drawOval(
      foundation.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.border,
    );

    final body = roundBottomPath(Offset.zero & size, 12);
    canvas.drawPath(body, Paint()..color = palette.surface);
  }

  @override
  bool shouldRepaint(CylinderTankBackPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

class CylinderTankLiquidPainter extends CustomPainter {
  CylinderTankLiquidPainter({required this.config})
    : super(repaint: Listenable.merge([config.level, config.wave]));

  final TankLiquidConfig config;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fraction = config.level.value.clamp(0.0, 1.0);
    final palette = config.palette;
    final angle = config.sloshAngle;

    if (config.hasLiquid && fraction > 0) {
      final levelY = h - fraction * h;
      canvas.save();
      canvas.clipPath(roundBottomPath((Offset.zero & size).deflate(1), 10));
      canvas.drawPath(
        sloshedLiquidPath(Rect.fromLTRB(-1, levelY - 2, w + 2, h), angle),
        Paint()..color = config.color,
      );
      canvas.restore();

      if (config.showSurface) {
        final surface = Rect.fromLTWH(0, levelY - 16, w, 27);
        canvas.save();
        canvas.translate(surface.center.dx, surface.center.dy);
        canvas.rotate(angle);
        canvas.translate(-surface.center.dx, -surface.center.dy);
        canvas.drawOval(
          surface,
          Paint()
            ..color = config.muted
                ? config.color
                : brighten(config.color, 1.12),
        );
        canvas.restore();
      }
    }

    final outline = Path()
      ..moveTo(1, 0)
      ..lineTo(1, h - 12)
      ..arcTo(
        Rect.fromLTRB(1, h - 24, w - 1, h - 1),
        3.14159265,
        -3.14159265,
        false,
      )
      ..lineTo(w - 1, 0);
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.border,
    );

    final cap = Rect.fromLTRB(-2, -12, w + 2, 12);
    canvas.drawOval(cap, Paint()..color = palette.card);
    canvas.drawOval(
      cap.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.border,
    );

    final rim = Rect.fromLTRB(-12, h - 18, w + 12, h + 18);
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(rim),
      Path()..addOval(rim.shift(const Offset(0, -5))),
    );
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(-14, h, w + 14, h + 22));
    canvas.drawPath(
      crescent,
      Paint()..color = palette.border.withValues(alpha: 0.8),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(CylinderTankLiquidPainter oldDelegate) =>
      config.differsFrom(oldDelegate.config);
}
