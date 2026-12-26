import 'package:flutter/widgets.dart';

import 'enums.dart';
import 'logic.dart';
import 'models.dart';
import 'painters/cylinder_tank_painter.dart';
import 'painters/decor_painters.dart';
import 'painters/flat_tank_painter.dart';
import 'painters/industrial_tank_painter.dart';
import 'painters/ruler_painter.dart';
import 'painters/tank_painting.dart';
import 'parts.dart';

const Color _green = Color(0xFF22C55E);
const Color _orange = Color(0xFFF97316);
const Color _red = Color(0xFFEF4444);
const Color _amber = Color(0xFFF59E0B);

class TankGauge extends StatefulWidget {
  const TankGauge({
    super.key,
    required this.maxCapacity,
    this.value = 0,
    this.title = 'STORAGE',
    this.product = 'FLUID',
    this.unit = 'L',
    this.theme = TankTheme.industrial,
    this.color = const Color(0xFF38BDF8),
    this.status = TankStatus.idle,
    this.width,
    this.height,
    this.rulerPosition = RulerPosition.right,
    this.rulerTicks = 10,
    this.showCard = true,
    this.cardPadding = const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
    this.showWave = true,
    this.showStairs = true,
    this.darkMode = false,
    this.palette,
    this.showInlet = false,
    this.showOutlet = false,
    this.inletStatus = PipeStatus.idle,
    this.outletStatus = PipeStatus.idle,
    this.inletColor,
    this.outletColor,
    this.inletLabel = '',
    this.outletLabel = '',
    this.pipeFlowDuration = const Duration(seconds: 1),
    this.alarmMode = AlarmMode.value,
    this.hhAlarmValue,
    this.hAlarmValue,
    this.lAlarmValue,
    this.llAlarmValue,
    this.hhAlarm = false,
    this.hAlarm = false,
    this.lAlarm = false,
    this.llAlarm = false,
    this.deadband = 0,
    this.maskBody = false,
    this.showPercentage = true,
    this.showLevelValue = false,
    this.surface3D = true,
    this.waveDuration = const Duration(seconds: 3),
    this.pulseDuration = const Duration(milliseconds: 2500),
    this.breathDuration = const Duration(seconds: 2),
    this.history = const <double>[],
    this.showExtraInfo = false,
    this.extraData = const <TankExtraInfo>[],
    this.labels = const TankGaugeLabels(),
    this.valueFormatter,
    this.semanticLabel,
    this.onTap,
    this.onAlarm,
    this.onStatusChanged,
  }) : assert(maxCapacity > 0, 'maxCapacity must be greater than zero'),
       assert(rulerTicks > 0, 'rulerTicks must be greater than zero'),
       assert(
         (width == null || width > 0) && (height == null || height > 0),
         'width and height must be positive',
       ),
       assert(deadband >= 0, 'deadband cannot be negative');

  final double maxCapacity;

  final double value;

  final String title;

  final String product;

  final String unit;

  final TankTheme theme;

  final Color color;

  final TankStatus status;

  final double? width;

  final double? height;

  double get effectiveWidth => width ?? 180;

  double get effectiveHeight =>
      height ?? (theme == TankTheme.industrial ? 170 : 250);

  final RulerPosition rulerPosition;

  final int rulerTicks;

  final bool showCard;

  final EdgeInsets cardPadding;

  final bool showWave;

  final bool showStairs;

  final bool darkMode;

  final TankGaugePalette? palette;

  final bool showInlet;

  final bool showOutlet;

  final PipeStatus inletStatus;

  final PipeStatus outletStatus;

  final Color? inletColor;

  final Color? outletColor;

  final String inletLabel;

  final String outletLabel;

  final Duration pipeFlowDuration;

  final AlarmMode alarmMode;

  final double? hhAlarmValue;

  final double? hAlarmValue;

  final double? lAlarmValue;

  final double? llAlarmValue;

  final bool hhAlarm;

  final bool hAlarm;

  final bool lAlarm;

  final bool llAlarm;

  final double deadband;

  final bool maskBody;

  final bool showPercentage;

  final bool showLevelValue;

  final bool surface3D;

  final Duration waveDuration;

  final Duration pulseDuration;

  final Duration breathDuration;

  final List<double> history;

  final bool showExtraInfo;

  final List<TankExtraInfo> extraData;

  final TankGaugeLabels labels;

  final String Function(double value)? valueFormatter;

  final String? semanticLabel;

  final VoidCallback? onTap;

  final ValueChanged<TankAlarmState>? onAlarm;

  final ValueChanged<TankStatus>? onStatusChanged;

  @override
  State<TankGauge> createState() => _TankGaugeState();
}

class _TankGaugeState extends State<TankGauge> with TickerProviderStateMixin {
  static const Curve _levelCurve = Cubic(0.2, 0.8, 0.2, 1);
  static const double _arrowBox = 26;
  static const double _gap = 8;

  late final AnimationController _level;
  late final AnimationController _wave;
  late final AnimationController _pulse;
  late final AnimationController _breath;
  late final AnimationController _flow;
  late final AnimationController _blink;

  TankAlarmState _alarms = TankAlarmState.none;
  late TankStatus _status;
  bool _critical = false;
  bool _reduceMotion = false;
  bool _waveReversing = false;

  double get _clamped => widget.value.clamp(0.0, widget.maxCapacity).toDouble();
  double get _percentage => _clamped / widget.maxCapacity * 100;

  bool get _alarmGlow => _critical && _status != TankStatus.outOfService;

  bool get _waving {
    final pct = _percentage;
    return widget.showWave &&
        _status != TankStatus.outOfService &&
        _status != TankStatus.idle &&
        pct > 4 &&
        pct < 95;
  }

  @override
  void initState() {
    super.initState();
    _status = resolveStatus(widget.status, _percentage);
    _level = AnimationController(vsync: this, value: _percentage / 100);
    _wave = AnimationController(vsync: this);
    _pulse = AnimationController(vsync: this, value: 1);
    _breath = AnimationController(vsync: this, value: 1);
    _flow = AnimationController(vsync: this);
    _blink = AnimationController(vsync: this, value: 1);
    _evaluate(initial: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _syncAnimations(jumpLevel: true);
  }

  @override
  void didUpdateWidget(TankGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _evaluate(initial: false);
    _syncAnimations(jumpLevel: false);
  }

  @override
  void dispose() {
    _level.dispose();
    _wave.dispose();
    _pulse.dispose();
    _breath.dispose();
    _flow.dispose();
    _blink.dispose();
    super.dispose();
  }

  void _evaluate({required bool initial}) {
    final w = widget;
    final alarms = evaluateAlarms(
      mode: w.alarmMode,
      value: _clamped,
      hhValue: w.hhAlarmValue,
      hValue: w.hAlarmValue,
      lValue: w.lAlarmValue,
      llValue: w.llAlarmValue,
      hhBit: w.hhAlarm,
      hBit: w.hAlarm,
      lBit: w.lAlarm,
      llBit: w.llAlarm,
      deadband: w.deadband,
      previous: _alarms,
    );
    final status = resolveStatus(w.status, _percentage);
    _critical = isCriticalLevel(
      mode: w.alarmMode,
      value: _clamped,
      hhValue: w.hhAlarmValue,
      llValue: w.llAlarmValue,
      hhBit: w.hhAlarm,
      llBit: w.llAlarm,
    );

    final alarmsChanged = alarms != _alarms;
    final statusChanged = !initial && status != _status;
    _alarms = alarms;
    _status = status;

    if (!alarmsChanged && !statusChanged) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (alarmsChanged) widget.onAlarm?.call(alarms);
      if (statusChanged) widget.onStatusChanged?.call(status);
    });
  }

  void _syncAnimations({required bool jumpLevel}) {
    final w = widget;
    final target = _percentage / 100;
    if (jumpLevel || _reduceMotion) {
      if (_level.value != target || _level.isAnimating) _level.value = target;
    } else if (_level.value != target) {
      _level.animateTo(
        target,
        duration: const Duration(seconds: 1),
        curve: _levelCurve,
      );
    }

    final flat = w.theme == TankTheme.flat2d;
    final waveDuration = flat ? w.waveDuration * 3 : w.waveDuration;
    if (_waving && !_reduceMotion) {
      final reverse = !flat;
      if (!_wave.isAnimating ||
          _wave.duration != waveDuration ||
          _waveReversing != reverse) {
        _wave.duration = waveDuration;
        _waveReversing = reverse;
        _wave.repeat(reverse: reverse);
      }
    } else if (_wave.isAnimating) {
      _wave.stop();
    }

    final moving =
        _status == TankStatus.filling || _status == TankStatus.distribution;
    _loop(
      _pulse,
      active: w.showCard && (_alarmGlow || moving),
      duration: _alarmGlow
          ? const Duration(milliseconds: 500)
          : w.pulseDuration ~/ 2,
    );
    _loop(_breath, active: moving, duration: w.breathDuration ~/ 2);
    _loop(
      _blink,
      active: _alarms.any && _status != TankStatus.outOfService,
      duration: const Duration(milliseconds: 600),
    );

    final flowing =
        (w.showInlet && w.inletStatus == PipeStatus.flowing) ||
        (w.showOutlet && w.outletStatus == PipeStatus.flowing);
    if (flowing && !_reduceMotion) {
      if (!_flow.isAnimating || _flow.duration != w.pipeFlowDuration) {
        _flow.duration = w.pipeFlowDuration;
        _flow.repeat();
      }
    } else if (_flow.isAnimating) {
      _flow.stop();
      _flow.value = 0.5;
    }
  }

  void _loop(
    AnimationController controller, {
    required bool active,
    required Duration duration,
  }) {
    if (active && !_reduceMotion && duration > Duration.zero) {
      if (!controller.isAnimating || controller.duration != duration) {
        controller.duration = duration;
        controller.repeat(reverse: true);
      }
    } else {
      if (controller.isAnimating) controller.stop();
      if (controller.value != 1) controller.value = 1;
    }
  }

  String _formatValue(double value) =>
      widget.valueFormatter?.call(value) ?? formatQuantity(value);

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final palette =
        w.palette ??
        (w.darkMode ? TankGaugePalette.dark : TankGaugePalette.light);
    final base = DefaultTextStyle.of(
      context,
    ).style.copyWith(decoration: TextDecoration.none, letterSpacing: 0);
    final percentage = _percentage;
    final statusText = w.labels.forStatus(_status);
    final industrial = w.theme == TankTheme.industrial;
    final artScale = industrial ? w.effectiveWidth / 180 : 1.0;
    final fillScale = industrial ? IndustrialTankLiquidPainter.fillScale : 1.0;
    final inside = w.rulerPosition == RulerPosition.inside;

    final rulerWidth = inside
        ? 0.0
        : RulerPainter.measureWidth(
            ticks: w.rulerTicks,
            maxCapacity: w.maxCapacity,
            baseStyle: base,
            palette: palette,
          );
    final contentWidth =
        _arrowBox + _gap + w.effectiveWidth + (inside ? 0 : _gap + rulerWidth);

    final tank = SizedBox(
      width: w.effectiveWidth,
      height: w.effectiveHeight,
      child: _buildTank(palette, base, percentage, artScale, fillScale),
    );
    final arrow = SizedBox(
      width: _arrowBox,
      height: w.effectiveHeight,
      child: Center(child: _buildArrow()),
    );
    const gap = SizedBox(width: _gap);
    final List<Widget> row;
    switch (w.rulerPosition) {
      case RulerPosition.right:
        row = [arrow, gap, tank, gap, _buildRuler(palette, base, fillScale)];
      case RulerPosition.left:
        row = [_buildRuler(palette, base, fillScale), gap, tank, gap, arrow];
      case RulerPosition.inside:
        row = [tank, gap, arrow];
    }

    final banner = switch (_status) {
      TankStatus.outOfService => StatusBanner(
        text: w.labels.outOfService,
        hazard: true,
        baseStyle: base,
      ),
      TankStatus.restricted => StatusBanner(
        text: w.labels.restricted,
        hazard: false,
        baseStyle: base,
      ),
      _ => null,
    };

    final topGap = switch (w.theme) {
      TankTheme.industrial => 35.0 * artScale,
      TankTheme.cylinder => 16.0,
      TankTheme.flat2d => 8.0,
    };
    final bottomGap = industrial && artScale > 1 ? 20.0 * artScale : 20.0;

    final hasSparkline = w.history.length > 1;
    final hasGrid = w.showExtraInfo && w.extraData.isNotEmpty;

    final content = SizedBox(
      width: contentWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            w.title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: base.copyWith(
              fontSize: 15,
              height: 1.25,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              color: palette.textMain,
            ),
          ),
          Text(
            w.product.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: base.copyWith(
              fontSize: 11,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: palette.textSub,
            ),
          ),
          SizedBox(height: topGap),
          SizedBox(
            height: w.effectiveHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: row,
                ),
                if (banner != null) Positioned.fill(child: banner),
              ],
            ),
          ),
          SizedBox(height: bottomGap),
          if (w.showLevelValue)
            _pill(
              '${_formatValue(_clamped)} ${w.unit}',
              style: base.copyWith(
                fontSize: 13,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: palette.textMain,
              ),
              background: palette.card,
              border: palette.border,
              radius: 8,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            ),
          if (!w.showCard && (hasSparkline || hasGrid)) ...[
            const SizedBox(height: 4),
            _buildExtras(palette, base, hasSparkline, hasGrid, inCard: false),
          ],
        ],
      ),
    );

    Widget gauge = w.showCard
        ? _buildCard(
            palette,
            base,
            content,
            contentWidth,
            statusText,
            hasSparkline,
            hasGrid,
          )
        : content;

    gauge = MediaQuery.withNoTextScaling(
      child: FittedBox(fit: BoxFit.scaleDown, child: gauge),
    );

    if (w.onTap != null) {
      gauge = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: w.onTap,
          child: gauge,
        ),
      );
    }

    return Semantics(
      container: true,
      button: w.onTap != null,
      label:
          w.semanticLabel ??
          '${w.title}, ${w.product}, '
              '${percentage.toStringAsFixed(1)} percent, '
              '${_formatValue(_clamped)} ${w.unit}, $statusText',
      child: ExcludeSemantics(child: gauge),
    );
  }

  Widget _buildCard(
    TankGaugePalette palette,
    TextStyle base,
    Widget content,
    double contentWidth,
    String statusText,
    bool hasSparkline,
    bool hasGrid,
  ) {
    final w = widget;
    final moving =
        _status == TankStatus.filling || _status == TankStatus.distribution;
    final filling = _status == TankStatus.filling;

    final Color badgeText;
    final Color badgeFill;
    if (_alarmGlow ||
        _status == TankStatus.outOfService ||
        _status == TankStatus.restricted) {
      badgeText = const Color(0xFFDC2626);
      badgeFill = const Color(0x0DEF4444);
    } else if (filling) {
      badgeText = const Color(0xFF16A34A);
      badgeFill = const Color(0x0D22C55E);
    } else if (_status == TankStatus.distribution) {
      badgeText = const Color(0xFFEA580C);
      badgeFill = const Color(0x0DF97316);
    } else {
      badgeText = palette.textSub;
      badgeFill = const Color(0x2664748B);
    }
    final line = BorderSide(color: palette.border);

    final inner = Stack(
      children: [
        SizedBox(
          width: contentWidth + w.cardPadding.horizontal,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: w.cardPadding.left,
                  right: w.cardPadding.right,
                  top: w.cardPadding.top,
                ),
                child: content,
              ),
              const SizedBox(height: 15),
              if (hasSparkline || hasGrid)
                _buildExtras(
                  palette,
                  base,
                  hasSparkline,
                  hasGrid,
                  inCard: true,
                ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomRight: Radius.circular(6),
            ),
            child: Container(
              height: 22,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: badgeFill,
                border: Border(right: line, bottom: line),
              ),
              child: Text(
                statusText.toUpperCase(),
                softWrap: false,
                style: base.copyWith(
                  fontSize: 9,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: badgeText,
                ),
              ),
            ),
          ),
        ),
        if (w.alarmMode == AlarmMode.bit)
          Positioned(top: 0, right: 0, child: _buildAlarmStrip(palette, base)),
      ],
    );

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_pulse.value);
        Color border = palette.border;
        BoxShadow? glow;
        if (_alarmGlow) {
          border = Color.lerp(
            const Color(0xFFFCA5A5),
            const Color(0xFFEF4444),
            t,
          )!;
          glow = BoxShadow(
            color: _red.withValues(alpha: 0.8 + 0.1 * t),
            blurRadius: 8 + 22 * t,
          );
        } else if (moving) {
          border = filling ? const Color(0xFF86EFAC) : const Color(0xFFFDBA74);
          glow = BoxShadow(
            color: filling ? const Color(0x664ADE80) : const Color(0x66FB923C),
            blurRadius: 4 + 16 * t,
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
            boxShadow: [
              const BoxShadow(
                color: Color(0x14000000),
                blurRadius: 15,
                offset: Offset(0, 4),
              ),
              ?glow,
            ],
          ),
          child: child,
        );
      },
      child: ClipRRect(borderRadius: BorderRadius.circular(14), child: inner),
    );
  }

  Widget _buildAlarmStrip(TankGaugePalette palette, TextStyle base) {
    final line = BorderSide(color: palette.border);
    final entries = <(String, bool, bool)>[
      ('HH', _alarms.hh, true),
      ('H', _alarms.h, false),
      ('L', _alarms.l, false),
      ('LL', _alarms.ll, true),
    ];
    return ClipRRect(
      borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(6)),
      child: AnimatedBuilder(
        animation: _blink,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_blink.value);
          return Container(
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0x0D64748B),
              border: Border(left: line, bottom: line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < entries.length; i++)
                  Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: !entries[i].$2
                          ? null
                          : entries[i].$3
                          ? Color.lerp(const Color(0xFFB91C1C), _red, t)
                          : Color.lerp(const Color(0xFFB45309), _amber, t),
                      border: i == entries.length - 1
                          ? null
                          : Border(right: line),
                    ),
                    child: Text(
                      entries[i].$1,
                      style: base.copyWith(
                        fontSize: 9,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                        color: entries[i].$2
                            ? const Color(0xFFFFFFFF)
                            : palette.textSub.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildExtras(
    TankGaugePalette palette,
    TextStyle base,
    bool hasSparkline,
    bool hasGrid, {
    required bool inCard,
  }) {
    final w = widget;
    return ColoredBox(
      color: inCard ? palette.surface : const Color(0x00000000),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasSparkline)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: SizedBox(
                height: 28,
                child: CustomPaint(
                  painter: SparklinePainter(history: w.history, color: w.color),
                ),
              ),
            ),
          if (hasSparkline && hasGrid) const SizedBox(height: 2),
          if (hasGrid)
            ExtraInfoGrid(
              items: w.extraData,
              palette: palette,
              baseStyle: base,
              inCard: inCard,
            ),
        ],
      ),
    );
  }

  Widget _buildArrow() {
    final Color color;
    final bool up;
    switch (_status) {
      case TankStatus.filling:
        color = _green;
        up = true;
      case TankStatus.distribution:
        color = _orange;
        up = false;
      default:
        return const SizedBox.shrink();
    }
    return AnimatedBuilder(
      animation: _breath,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_breath.value);
        return Opacity(
          opacity: 0.2 + 0.8 * t,
          child: Transform.scale(scale: 0.9 + 0.2 * t, child: child),
        );
      },
      child: CustomPaint(
        size: const Size.square(22),
        painter: ArrowPainter(up: up, color: color),
      ),
    );
  }

  Widget _buildRuler(
    TankGaugePalette palette,
    TextStyle base,
    double fillScale,
  ) {
    final w = widget;
    final markers = <RulerMarker>[];
    if (w.alarmMode == AlarmMode.value) {
      void add(double? value, String label, bool critical, bool active) {
        if (value == null) return;
        markers.add(
          RulerMarker(
            fraction: value / w.maxCapacity,
            label: label,
            color: critical ? _red : _amber,
            critical: critical,
            active: active,
          ),
        );
      }

      add(w.hhAlarmValue, 'HH', true, _alarms.hh);
      add(w.hAlarmValue, 'H', false, _alarms.h);
      add(w.lAlarmValue, 'L', false, _alarms.l);
      add(w.llAlarmValue, 'LL', true, _alarms.ll);
    }
    final width = RulerPainter.measureWidth(
      ticks: w.rulerTicks,
      maxCapacity: w.maxCapacity,
      baseStyle: base,
      palette: palette,
    );
    return CustomPaint(
      size: Size(width, w.effectiveHeight),
      painter: RulerPainter(
        ticks: w.rulerTicks,
        maxCapacity: w.maxCapacity,
        fillScale: fillScale,
        onLeft: w.rulerPosition == RulerPosition.left,
        palette: palette,
        baseStyle: base,
        markers: markers,
        blink: _blink,
      ),
    );
  }

  Widget _buildTank(
    TankGaugePalette palette,
    TextStyle base,
    double percentage,
    double artScale,
    double fillScale,
  ) {
    final w = widget;
    final outOfService = _status == TankStatus.outOfService;
    final masked = w.maskBody || _status == TankStatus.restricted;
    final industrial = w.theme == TankTheme.industrial;

    final config = TankLiquidConfig(
      level: _level,
      wave: _wave,
      waving: _waving && !_reduceMotion,
      color: outOfService ? palette.border : w.color,
      palette: palette,
      hasLiquid: percentage > 0,
      showSurface: percentage >= 5,
      surface3D: w.surface3D,
      lowLevel: percentage < 20,
      muted: outOfService,
    );

    final CustomPainter back;
    final CustomPainter liquid;
    switch (w.theme) {
      case TankTheme.flat2d:
        back = FlatTankBackPainter(palette: palette);
        liquid = FlatTankLiquidPainter(config: config);
      case TankTheme.cylinder:
        back = CylinderTankBackPainter(palette: palette);
        liquid = CylinderTankLiquidPainter(config: config);
      case TankTheme.industrial:
        back = IndustrialTankBackPainter(palette: palette);
        liquid = IndustrialTankLiquidPainter(
          config: config,
          artScale: artScale,
        );
    }

    final pipeLabel = base.copyWith(
      fontSize: 9,
      height: 1.2,
      fontWeight: FontWeight.w800,
      color: palette.textSub,
    );

    Widget body = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: CustomPaint(painter: back)),
        if (w.showInlet)
          Positioned(
            left: -TankPipe.width,
            top: w.effectiveHeight * 0.15,
            child: TankPipe(
              isInlet: true,
              status: w.inletStatus,
              color: w.inletColor ?? w.color,
              label: w.inletLabel,
              palette: palette,
              labelStyle: pipeLabel,
              flow: _flow,
            ),
          ),
        if (w.showOutlet)
          Positioned(
            left: w.effectiveWidth,
            bottom: w.effectiveHeight * 0.10,
            child: TankPipe(
              isInlet: false,
              status: w.outletStatus,
              color: w.outletColor ?? w.color,
              label: w.outletLabel,
              palette: palette,
              labelStyle: pipeLabel,
              flow: _flow,
            ),
          ),
        if (industrial)
          Positioned(
            left: -0.24 * w.effectiveWidth,
            right: -0.24 * w.effectiveWidth,
            bottom: -25 * artScale,
            height: 80 * artScale,
            child: _art(
              'base',
              matrix: masked ? greyscaleMatrix() : null,
              opacity: masked ? 0.5 : 1,
            ),
          ),
        Positioned.fill(
          child: RepaintBoundary(child: CustomPaint(painter: liquid)),
        ),
        if (industrial)
          Positioned(
            left: -0.02 * w.effectiveWidth,
            right: -0.02 * w.effectiveWidth,
            top: -28 * artScale,
            height: 45 * artScale,
            child: _art(
              'roof',
              matrix: masked
                  ? greyscaleMatrix(amount: 0.8, brightness: 0.9)
                  : null,
            ),
          ),
        if (w.rulerPosition == RulerPosition.inside)
          Positioned.fill(
            child: CustomPaint(
              painter: InnerRulerPainter(
                ticks: w.rulerTicks,
                maxCapacity: w.maxCapacity,
                fillScale: fillScale,
                baseStyle: base,
              ),
            ),
          ),
        if (w.showPercentage)
          Center(
            child: _pill(
              '${percentage.toStringAsFixed(1)}%',
              style: base.copyWith(
                fontSize: 10.5,
                height: 1.2,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
                color: const Color(0xFFFFFFFF),
                shadows: const [
                  Shadow(
                    color: Color(0xCC000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              background: const Color(0x8C000000),
              border: const Color(0x4DFFFFFF),
              radius: 4,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            ),
          ),
      ],
    );

    if (outOfService) {
      body = Opacity(
        opacity: 0.5,
        child: ColorFiltered(
          colorFilter: ColorFilter.matrix(greyscaleMatrix()),
          child: body,
        ),
      );
    }

    if (!industrial || !w.showStairs) return body;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: body),
        Positioned(
          left: (palette.isDark ? -0.032 : -0.042) * w.effectiveWidth,
          top: -0.5,
          width: 1.1 * w.effectiveWidth,
          height: w.effectiveHeight,
          child: IgnorePointer(
            child: _art(
              'stairs',
              matrix: masked ? greyscaleMatrix() : null,
              opacity: masked ? 0.4 : 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _art(String name, {List<double>? matrix, double opacity = 1}) {
    Widget image = Image(
      image: AssetImage('assets/$name.webp', package: 'tank_gauge'),
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    if (matrix != null) {
      image = ColorFiltered(
        colorFilter: ColorFilter.matrix(matrix),
        child: image,
      );
    }
    if (opacity < 1) image = Opacity(opacity: opacity, child: image);
    return image;
  }

  Widget _pill(
    String text, {
    required TextStyle style,
    required Color background,
    required Color border,
    required double radius,
    required EdgeInsets padding,
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: Text(text, softWrap: false, style: style),
    );
  }
}
