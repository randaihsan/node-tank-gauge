import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'enums.dart';
import 'models.dart';
import 'painters/decor_painters.dart';

class TankPipe extends StatelessWidget {
  const TankPipe({
    super.key,
    required this.isInlet,
    required this.status,
    required this.color,
    required this.label,
    required this.palette,
    required this.labelStyle,
    required this.flow,
  });

  static const double width = 30;

  static const double height = 13;

  final bool isInlet;

  final PipeStatus status;

  final Color color;

  final String label;

  final TankGaugePalette palette;

  final TextStyle labelStyle;

  final Animation<double> flow;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: palette.border, width: 2);
    Widget pipe = ClipRRect(
      borderRadius: isInlet
          ? const BorderRadius.horizontal(left: Radius.circular(4))
          : const BorderRadius.horizontal(right: Radius.circular(4)),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(
            top: side,
            bottom: side,
            left: isInlet ? side : BorderSide.none,
            right: isInlet ? BorderSide.none : side,
          ),
        ),
        child: status == PipeStatus.flowing
            ? AnimatedBuilder(
                animation: flow,
                builder: (context, child) => Align(
                  alignment: Alignment(-1.6 + 3.2 * flow.value, 0),
                  child: child,
                ),
                child: Container(
                  width: 9,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              )
            : null,
      ),
    );
    if (status == PipeStatus.closed) pipe = Opacity(opacity: 0.5, child: pipe);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        pipe,
        if (label.isNotEmpty)
          Positioned(
            bottom: height * 1.2,
            left: isInlet ? null : 5,
            right: isInlet ? 5 : null,
            child: Text(label, softWrap: false, style: labelStyle),
          ),
      ],
    );
  }
}

class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.text,
    required this.hazard,
    required this.baseStyle,
  });

  final String text;

  final bool hazard;

  final TextStyle baseStyle;

  @override
  Widget build(BuildContext context) {
    const black = Color(0xFF000000);
    final style = hazard
        ? baseStyle.copyWith(
            fontSize: 16,
            height: 1.2,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            color: const Color(0xFFFFFFFF),
            shadows: const [
              Shadow(color: black, offset: Offset(1, 1)),
              Shadow(color: black, offset: Offset(-1, -1)),
              Shadow(color: black, offset: Offset(1, -1)),
              Shadow(color: black, offset: Offset(-1, 1)),
            ],
          )
        : baseStyle.copyWith(
            fontSize: 13.5,
            height: 1.2,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            color: const Color(0xFFFFFFFF),
            shadows: const [
              Shadow(color: Color(0x80000000), offset: Offset(1, 1)),
            ],
          );
    return IgnorePointer(
      child: OverflowBox(
        minWidth: 0,
        minHeight: 0,
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: Transform.translate(
          offset: const Offset(-15, 0),
          child: Transform.rotate(
            angle: -35 * math.pi / 180,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(hazard ? 0 : 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: hazard
                    ? const StripesPainter(
                        first: Color(0xFFFEF08A),
                        second: black,
                      )
                    : const StripesPainter(
                        first: Color(0xD9EF4444),
                        second: Color(0xE6B91C1C),
                        radius: 3,
                      ),
                child: Container(
                  padding: hazard
                      ? const EdgeInsets.symmetric(horizontal: 25, vertical: 8)
                      : const EdgeInsets.symmetric(horizontal: 50, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(hazard ? 0 : 3),
                    border: hazard
                        ? Border.all(color: black, width: 3)
                        : Border.all(color: const Color(0x99FFFFFF), width: 2),
                  ),
                  child: Text(text, softWrap: false, style: style),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ExtraInfoGrid extends StatelessWidget {
  const ExtraInfoGrid({
    super.key,
    required this.items,
    required this.palette,
    required this.baseStyle,
    required this.inCard,
  });

  static const int columns = 5;

  final List<TankExtraInfo> items;

  final TankGaugePalette palette;

  final TextStyle baseStyle;

  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: palette.border);
    final labelStyle = baseStyle.copyWith(
      fontSize: 7.5,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
      color: palette.extraLabel,
    );
    final valueStyle = baseStyle.copyWith(
      fontSize: 9,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      color: palette.extraValue,
    );

    final rows = <Widget>[];
    for (var start = 0; start < items.length; start += columns) {
      final cells = <Widget>[];
      for (var i = start; i < start + columns; i++) {
        if (i >= items.length) {
          cells.add(const Expanded(child: SizedBox.shrink()));
          continue;
        }
        final item = items[i];
        cells.add(
          Expanded(
            child: Container(
              padding: inCard
                  ? const EdgeInsets.symmetric(vertical: 6, horizontal: 4)
                  : const EdgeInsets.all(2),
              decoration: inCard
                  ? BoxDecoration(
                      border: Border(right: line, bottom: line),
                    )
                  : BoxDecoration(
                      color: palette.surface,
                      border: Border.all(color: palette.border),
                      borderRadius: BorderRadius.circular(2),
                    ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: labelStyle,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: valueStyle,
                  ),
                ],
              ),
            ),
          ),
        );
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cells,
          ),
        ),
      );
    }

    return Container(
      decoration: inCard ? BoxDecoration(border: Border(top: line)) : null,
      child: Column(mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}
