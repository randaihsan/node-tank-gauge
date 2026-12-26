import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tank_gauge/tank_gauge.dart';

Widget _host(Widget child, {bool disableAnimations = false}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Center(child: child),
    ),
  );
}

void main() {
  testWidgets('shows title, product, percentage and status', (tester) async {
    await tester.pumpWidget(
      _host(
        const TankGauge(
          title: 'Tank 01',
          product: 'Diesel',
          maxCapacity: 10000,
          value: 4550,
          theme: TankTheme.cylinder,
        ),
      ),
    );
    expect(find.text('TANK 01'), findsOneWidget);
    expect(find.text('DIESEL'), findsOneWidget);
    expect(find.text('45.5%'), findsOneWidget);
    expect(find.text('IN-SERVICE (IDLE)'), findsOneWidget);
  });

  testWidgets('clamps the value to the capacity', (tester) async {
    await tester.pumpWidget(
      _host(
        const TankGauge(
          maxCapacity: 1000,
          value: 2500,
          unit: 'm³',
          showLevelValue: true,
          theme: TankTheme.flat2d,
        ),
      ),
    );
    expect(find.text('100.0%'), findsOneWidget);
    expect(find.text('1,000 m³'), findsOneWidget);
    expect(find.text('FULL CAPACITY'), findsOneWidget);

    await tester.pumpWidget(
      _host(
        const TankGauge(
          maxCapacity: 1000,
          value: -40,
          unit: 'm³',
          showLevelValue: true,
          theme: TankTheme.flat2d,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('0.0%'), findsOneWidget);
    expect(find.text('0 m³'), findsOneWidget);
    expect(find.text('TANK EMPTY'), findsOneWidget);
  });

  testWidgets('percentage and level pills can be hidden', (tester) async {
    await tester.pumpWidget(
      _host(
        const TankGauge(
          maxCapacity: 100,
          value: 50,
          showPercentage: false,
          theme: TankTheme.flat2d,
        ),
      ),
    );
    expect(find.text('50.0%'), findsNothing);
    expect(find.text('50 L'), findsNothing);
  });

  testWidgets('uses custom labels and value formatter', (tester) async {
    await tester.pumpWidget(
      _host(
        TankGauge(
          maxCapacity: 100,
          value: 40,
          status: TankStatus.filling,
          theme: TankTheme.flat2d,
          showLevelValue: true,
          labels: const TankGaugeLabels(filling: 'Pengisian'),
          valueFormatter: (v) => v.toStringAsFixed(1),
        ),
      ),
    );
    expect(find.text('PENGISIAN'), findsOneWidget);
    expect(find.text('40.0 L'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('out of service shows the banner and ignores full/empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const TankGauge(
          maxCapacity: 100,
          value: 100,
          status: TankStatus.outOfService,
          theme: TankTheme.cylinder,
        ),
      ),
    );
    expect(find.text('OUT OF SERVICE'), findsNWidgets(2));
    expect(find.text('FULL CAPACITY'), findsNothing);
  });

  testWidgets('onAlarm fires only when the active set changes', (tester) async {
    final events = <TankAlarmState>[];
    Widget build(double value) => _host(
      TankGauge(
        maxCapacity: 1000,
        value: value,
        hAlarmValue: 800,
        hhAlarmValue: 950,
        deadband: 50,
        theme: TankTheme.flat2d,
        onAlarm: events.add,
      ),
    );

    await tester.pumpWidget(build(500));
    await tester.pump();
    expect(events, isEmpty);

    await tester.pumpWidget(build(820));
    await tester.pump();
    expect(events, [const TankAlarmState(h: true)]);

    await tester.pumpWidget(build(840));
    await tester.pump();
    expect(events, hasLength(1), reason: 'same alarms, no new event');

    await tester.pumpWidget(build(770));
    await tester.pump();
    expect(events, hasLength(1), reason: 'held by the deadband');

    await tester.pumpWidget(build(960));
    await tester.pump();
    expect(events.last, const TankAlarmState(hh: true, h: true));

    await tester.pumpWidget(build(700));
    await tester.pump();
    expect(events.last, TankAlarmState.none);
    expect(events, hasLength(3));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bit mode shows the alarm strip and reports bits', (
    tester,
  ) async {
    final events = <TankAlarmState>[];
    await tester.pumpWidget(
      _host(
        TankGauge(
          maxCapacity: 1000,
          value: 500,
          alarmMode: AlarmMode.bit,
          llAlarm: true,
          theme: TankTheme.flat2d,
          onAlarm: events.add,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('HH'), findsOneWidget);
    expect(find.text('LL'), findsOneWidget);
    expect(events, [const TankAlarmState(ll: true)]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('onStatusChanged reports automatic full and empty', (
    tester,
  ) async {
    final events = <TankStatus>[];
    Widget build(double value) => _host(
      TankGauge(
        maxCapacity: 100,
        value: value,
        status: TankStatus.filling,
        theme: TankTheme.cylinder,
        onStatusChanged: events.add,
      ),
    );
    await tester.pumpWidget(build(50));
    await tester.pump();
    expect(events, isEmpty, reason: 'the initial status is not a change');

    await tester.pumpWidget(build(100));
    await tester.pump();
    expect(events, [TankStatus.full]);

    await tester.pumpWidget(build(0));
    await tester.pump();
    expect(events, [TankStatus.full, TankStatus.empty]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('onTap is called', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        TankGauge(
          maxCapacity: 100,
          value: 30,
          theme: TankTheme.flat2d,
          onTap: () => taps++,
        ),
      ),
    );
    await tester.tap(find.byType(TankGauge));
    expect(taps, 1);
  });

  testWidgets('idle gauges do not keep a ticker running', (tester) async {
    await tester.pumpWidget(
      _host(
        const TankGauge(maxCapacity: 100, value: 50, theme: TankTheme.cylinder),
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('disableAnimations stops all motion', (tester) async {
    await tester.pumpWidget(
      _host(
        const TankGauge(
          maxCapacity: 100,
          value: 50,
          status: TankStatus.filling,
          hhAlarmValue: 40,
          showInlet: true,
          inletStatus: PipeStatus.flowing,
          theme: TankTheme.cylinder,
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('scales down instead of overflowing a narrow parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 160,
          child: TankGauge(
            maxCapacity: 100,
            value: 50,
            theme: TankTheme.cylinder,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(TankGauge)).width,
      lessThanOrEqualTo(160),
    );
  });

  testWidgets('semantics describe the gauge', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        const TankGauge(
          title: 'T-1',
          product: 'Water',
          maxCapacity: 200,
          value: 50,
          theme: TankTheme.flat2d,
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp(r'T-1, Water, 25\.0 percent, 50 L')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
