@Tags(['screenshots'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tank_gauge/tank_gauge.dart';

const _lightBackground = Color(0xFFF1F5F9);
const _darkBackground = Color(0xFF020617);
const _history = <double>[4200, 4350, 4300, 4700, 5100, 5050, 5600, 6100, 6400];
const _extra = <TankExtraInfo>[
  TankExtraInfo(label: 'Temp', value: '31.4 °C'),
  TankExtraInfo(label: 'Density', value: '0.845'),
  TankExtraInfo(label: 'Water', value: '12 mm'),
  TankExtraInfo(label: 'Ullage', value: '3,600'),
  TankExtraInfo(label: 'Flow', value: '85 L/m'),
];

File? _font(String name) {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return null;
  final file = File('$root/bin/cache/artifacts/material_fonts/$name.ttf');
  return file.existsSync() ? file : null;
}

Future<bool> _loadFonts() async {
  final files = [
    'roboto-regular',
    'roboto-medium',
    'roboto-bold',
    'roboto-black',
  ].map(_font).toList();
  if (files.contains(null)) return false;
  final loader = FontLoader('Roboto');
  for (final file in files) {
    loader.addFont(
      file!.readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  }
  await loader.load();
  return true;
}

Future<void> _capture(
  WidgetTester tester,
  String name,
  Size size,
  List<Widget> gauges, {
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);

  debugDisableShadows = false;
  try {
    await _render(tester, name, gauges, dark);
  } finally {
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  }
}

Future<void> _render(
  WidgetTester tester,
  String name,
  List<Widget> gauges,
  bool dark,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTextStyle(
        style: const TextStyle(fontFamily: 'Roboto', color: Color(0xFF000000)),
        child: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: dark ? _darkBackground : _lightBackground,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: gauges,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    final context = tester.element(find.byKey(key));
    for (final asset in ['roof', 'base', 'stairs']) {
      await precacheImage(
        AssetImage('assets/$asset.webp', package: 'tank_gauge'),
        context,
      );
    }
  });
  await tester.pump(const Duration(milliseconds: 1700));
  await expectLater(
    find.byKey(key),
    matchesGoldenFile('../screenshots/$name.png'),
  );
}

List<Widget> _themeRow(TankTheme theme, {bool dark = false}) => [
  TankGauge(
    title: 'Tank 01',
    product: 'Diesel',
    maxCapacity: 10000,
    value: 6400,
    theme: theme,
    darkMode: dark,
    color: const Color(0xFF38BDF8),
    showLevelValue: true,
    hhAlarmValue: 9500,
    hAlarmValue: 9000,
    lAlarmValue: 1500,
    llAlarmValue: 800,
  ),
  TankGauge(
    title: 'Tank 02',
    product: 'Gasoline',
    maxCapacity: 10000,
    value: 4300,
    theme: theme,
    darkMode: dark,
    color: const Color(0xFFF59E0B),
    status: TankStatus.filling,
    showLevelValue: true,
  ),
  TankGauge(
    title: 'Tank 03',
    product: 'Crude palm oil',
    maxCapacity: 10000,
    value: 7800,
    theme: theme,
    darkMode: dark,
    color: const Color(0xFFA855F7),
    status: TankStatus.distribution,
    showLevelValue: true,
  ),
];

void main() {
  var fontsReady = false;

  setUpAll(() async {
    fontsReady = await _loadFonts();
  });

  void screenshot(
    String name,
    Size size,
    List<Widget> Function() gauges, {
    bool dark = false,
  }) {
    testWidgets(name, (tester) async {
      if (!fontsReady) {
        markTestSkipped('Flutter SDK fonts not found');
        return;
      }
      await _capture(tester, name, size, gauges(), dark: dark);
    });
  }

  const themeSize = Size(1120, 480);

  screenshot('theme_2d', themeSize, () => _themeRow(TankTheme.flat2d));
  screenshot('theme_cylinder', themeSize, () => _themeRow(TankTheme.cylinder));
  screenshot(
    'theme_industrial',
    themeSize,
    () => _themeRow(TankTheme.industrial),
  );
  screenshot(
    'industrial_dark',
    themeSize,
    () => _themeRow(TankTheme.industrial, dark: true),
    dark: true,
  );

  screenshot(
    'states',
    const Size(1560, 420),
    () => const [
      TankGauge(
        title: 'Filling',
        product: 'Diesel',
        maxCapacity: 10000,
        value: 5200,
        width: 140,
        height: 132,
        status: TankStatus.filling,
      ),
      TankGauge(
        title: 'Discharging',
        product: 'Diesel',
        maxCapacity: 10000,
        value: 6800,
        width: 140,
        height: 132,
        color: Color(0xFFF59E0B),
        status: TankStatus.distribution,
      ),
      TankGauge(
        title: 'Alarm',
        product: 'Diesel',
        maxCapacity: 10000,
        value: 9650,
        width: 140,
        height: 132,
        color: Color(0xFFEF4444),
        status: TankStatus.filling,
        hhAlarmValue: 9500,
        hAlarmValue: 9000,
        lAlarmValue: 1500,
        llAlarmValue: 800,
      ),
      TankGauge(
        title: 'Out of service',
        product: 'Diesel',
        maxCapacity: 10000,
        value: 3000,
        width: 140,
        height: 132,
        status: TankStatus.outOfService,
      ),
      TankGauge(
        title: 'Restricted',
        product: 'Diesel',
        maxCapacity: 10000,
        value: 4500,
        width: 140,
        height: 132,
        color: Color(0xFF22C55E),
        status: TankStatus.restricted,
      ),
    ],
  );

  screenshot(
    'layout_options',
    const Size(1400, 520),
    () => const [
      TankGauge(
        title: 'Ruler left',
        product: 'Water',
        maxCapacity: 5000,
        value: 3100,
        theme: TankTheme.cylinder,
        rulerPosition: RulerPosition.left,
        hAlarmValue: 4500,
        lAlarmValue: 500,
      ),
      TankGauge(
        title: 'Ruler inside',
        product: 'Water',
        maxCapacity: 5000,
        value: 2200,
        theme: TankTheme.flat2d,
        rulerPosition: RulerPosition.inside,
        color: Color(0xFF22C55E),
      ),
      TankGauge(
        title: 'Pipes + bit alarms',
        product: 'Diesel',
        maxCapacity: 10000,
        value: 5600,
        theme: TankTheme.cylinder,
        status: TankStatus.filling,
        showInlet: true,
        showOutlet: true,
        inletStatus: PipeStatus.flowing,
        outletStatus: PipeStatus.closed,
        inletLabel: 'IN',
        outletLabel: 'OUT',
        alarmMode: AlarmMode.bit,
        hAlarm: true,
      ),
      TankGauge(
        title: 'Extra info',
        product: 'Diesel',
        maxCapacity: 10000,
        value: 6400,
        showLevelValue: true,
        history: _history,
        showExtraInfo: true,
        extraData: _extra,
      ),
    ],
  );
}
