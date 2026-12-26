import 'package:flutter/widgets.dart';

import '../models.dart';
import 'tank_painting.dart';

class IndustrialTankBackPainter extends CustomPainter {
  const IndustrialTankBackPainter({required this.palette});

  final TankGaugePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final body = roundBottomPath(rect, 10);
    final dark = palette.isDark;

    final glass = LinearGradient(
      colors: dark
          ? const [
              Color(0xCC0F172A),
              Color(0x4D334155),
              Color(0x6694A3B8),
              Color(0x4D334155),
              Color(0xCC0F172A),
            ]
          : const [
              Color(0xF2F0F0F0),
              Color(0x4DC6C0C0),
              Color(0xE6FFFFFF),
              Color(0x4DC6C2C2),
              Color(0xF2F0F0F0),
            ],
      stops: const [0, 0.2, 0.5, 0.8, 1],
    );
    canvas.drawPath(body, Paint()..shader = glass.createShader(rect));

    final shade = Color.fromRGBO(0, 0, 0, dark ? 0.4 : 0.1);
    const clear = Color(0x00000000);
    canvas.save();
    canvas.clipPath(body);
    final left = Rect.fromLTWH(0, 0, 26, size.height);
    canvas.drawRect(
      left,
      Paint()
        ..shader = LinearGradient(colors: [shade, clear]).createShader(left),
    );
    final right = Rect.fromLTWH(size.width - 26, 0, 26, size.height);
    canvas.drawRect(
      right,
      Paint()
        ..shader = LinearGradient(colors: [clear, shade]).createShader(right),
    );
    canvas.restore();

    final wall = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = dark ? const Color(0x4D94A3B8) : const Color(0xCCFFFFFF);
    canvas.drawLine(const Offset(1, 0), Offset(1, size.height - 10), wall);
    canvas.drawLine(
      Offset(size.width - 1, 0),
      Offset(size.width - 1, size.height - 10),
      wall,
    );
  }

  @override
  bool shouldRepaint(IndustrialTankBackPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

class IndustrialTankLiquidPainter extends CustomPainter {
  IndustrialTankLiquidPainter({required this.config, this.artScale = 1})
    : super(repaint: Listenable.merge([config.level, config.wave]));

  static const double fillScale = 0.95;

  final TankLiquidConfig config;

  final double artScale;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fraction = config.level.value.clamp(0.0, 1.0) * fillScale;
    if (!config.hasLiquid || fraction <= 0) return;

    final dark = config.palette.isDark;
    final angle = config.sloshAngle;
    final levelY = h - fraction * h;
    final column = Rect.fromLTRB(-2, levelY - 4, w + 2, h);
    final liquid = sloshedLiquidPath(column, angle);

    canvas.save();
    canvas.clipPath(roundBottomPath(Offset.zero & size, 12));
    canvas.drawPath(liquid, Paint()..color = config.color);
    if (!config.muted) {
      final edge = Color.fromRGBO(0, 0, 0, dark ? 0.6 : 0.3);
      final core = Color.fromRGBO(255, 255, 255, dark ? 0.2 : 0.4);
      canvas.drawPath(
        liquid,
        Paint()
          ..shader = LinearGradient(
            colors: [edge, core, edge],
          ).createShader(Rect.fromLTWH(-2, 0, w + 4, h)),
      );
    }
    canvas.restore();

    if (!config.showSurface) return;
    final surface = config.lowLevel
        ? Rect.fromLTWH(0, levelY - 16 * artScale, w, 25 * artScale)
        : Rect.fromLTWH(0, levelY - 23 * artScale, w, 38 * artScale);
    canvas.save();
    canvas.translate(surface.center.dx, surface.center.dy);
    canvas.rotate(angle);
    canvas.translate(-surface.center.dx, -surface.center.dy);
    if (config.muted) {
      canvas.drawOval(surface, Paint()..color = config.color);
    } else if (!config.surface3D) {
      canvas.drawOval(surface, Paint()..color = brighten(config.color, 1.15));
    } else {
      canvas.drawOval(surface, Paint()..color = config.color);
      final gloss = dark
          ? const [Color(0x4D000000), Color(0x66FFFFFF), Color(0x4D000000)]
          : const [Color(0x1AFFFFFF), Color(0x99FFFFFF), Color(0x1AFFFFFF)];
      canvas.drawOval(
        surface,
        Paint()..shader = LinearGradient(colors: gloss).createShader(surface),
      );
      canvas.save();
      canvas.clipPath(Path()..addOval(surface));
      canvas.drawOval(
        surface.shift(const Offset(0, -3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
          ..color = Color.fromRGBO(0, 0, 0, dark ? 0.5 : 0.18),
      );
      canvas.drawOval(
        surface.shift(const Offset(0, 3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
          ..color = Color.fromRGBO(255, 255, 255, dark ? 0.2 : 0.4),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IndustrialTankLiquidPainter oldDelegate) =>
      oldDelegate.artScale != artScale ||
      config.differsFrom(oldDelegate.config);
}
