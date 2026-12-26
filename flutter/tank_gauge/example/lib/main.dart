import 'package:material_ui/material_ui.dart';
import 'package:tank_gauge/tank_gauge.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'tank_gauge example',
      debugShowCheckedModeBanner: false,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0EA5E9),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF0EA5E9),
        scaffoldBackgroundColor: const Color(0xFF020617),
      ),
      home: GalleryPage(
        dark: _dark,
        onDarkChanged: (value) => setState(() => _dark = value),
      ),
    );
  }
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.dark,
    required this.onDarkChanged,
  });

  final bool dark;

  final ValueChanged<bool> onDarkChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  static const double _capacity = 10000;

  double _value = 6400;
  String _lastEvent = 'Move the slider past 9,000 L to raise an alarm.';

  Widget _section(String title, List<Widget> gauges) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(spacing: 24, runSpacing: 24, children: gauges),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;

    TankGauge gauge({
      required String title,
      TankTheme theme = TankTheme.industrial,
      TankStatus status = TankStatus.idle,
      Color color = const Color(0xFF38BDF8),
      RulerPosition ruler = RulerPosition.right,
      bool alarms = false,
    }) {
      return TankGauge(
        title: title,
        product: 'Diesel',
        maxCapacity: _capacity,
        value: _value,
        theme: theme,
        status: status,
        color: color,
        darkMode: dark,
        rulerPosition: ruler,
        showLevelValue: true,
        hhAlarmValue: alarms ? 9500 : null,
        hAlarmValue: alarms ? 9000 : null,
        lAlarmValue: alarms ? 1500 : null,
        llAlarmValue: alarms ? 800 : null,
        deadband: 100,
        onAlarm: alarms
            ? (state) => setState(() {
                _lastEvent = state.any
                    ? 'Alarm changed: $state'
                    : 'All alarms cleared.';
              })
            : null,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('tank_gauge'),
        actions: [
          const Center(child: Text('Dark')),
          Switch(value: dark, onChanged: widget.onDarkChanged),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Row(
              children: [
                SizedBox(width: 96, child: Text('${_value.round()} L')),
                Expanded(
                  child: Slider(
                    max: _capacity,
                    value: _value,
                    onChanged: (value) => setState(() => _value = value),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _lastEvent,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _section('Themes', [
                    gauge(title: 'Industrial', alarms: true),
                    gauge(
                      title: 'Cylinder',
                      theme: TankTheme.cylinder,
                      color: const Color(0xFFF59E0B),
                    ),
                    gauge(
                      title: 'Flat 2D',
                      theme: TankTheme.flat2d,
                      color: const Color(0xFFA855F7),
                      status: TankStatus.inService,
                    ),
                  ]),
                  _section('States', [
                    gauge(title: 'Filling', status: TankStatus.filling),
                    gauge(
                      title: 'Discharging',
                      status: TankStatus.distribution,
                      color: const Color(0xFFF59E0B),
                    ),
                    gauge(
                      title: 'Out of service',
                      status: TankStatus.outOfService,
                    ),
                    gauge(
                      title: 'Restricted',
                      status: TankStatus.restricted,
                      color: const Color(0xFF22C55E),
                    ),
                  ]),
                  _section('Layout options', [
                    gauge(
                      title: 'Ruler left',
                      theme: TankTheme.cylinder,
                      ruler: RulerPosition.left,
                    ),
                    gauge(
                      title: 'Ruler inside',
                      theme: TankTheme.flat2d,
                      ruler: RulerPosition.inside,
                      color: const Color(0xFF22C55E),
                    ),
                    TankGauge(
                      title: 'Pipes + bit alarms',
                      product: 'Diesel',
                      maxCapacity: _capacity,
                      value: _value,
                      theme: TankTheme.cylinder,
                      darkMode: dark,
                      status: TankStatus.filling,
                      showInlet: true,
                      showOutlet: true,
                      inletStatus: PipeStatus.flowing,
                      outletStatus: PipeStatus.closed,
                      inletLabel: 'IN',
                      outletLabel: 'OUT',
                      alarmMode: AlarmMode.bit,
                      hAlarm: _value >= 9000,
                      hhAlarm: _value >= 9500,
                    ),
                    TankGauge(
                      title: 'Extra info',
                      product: 'Diesel',
                      maxCapacity: _capacity,
                      value: _value,
                      darkMode: dark,
                      showLevelValue: true,
                      history: const [
                        4200,
                        4350,
                        4300,
                        4700,
                        5100,
                        5050,
                        5600,
                        6100,
                        6400,
                      ],
                      showExtraInfo: true,
                      extraData: const [
                        TankExtraInfo(label: 'Temp', value: '31.4 °C'),
                        TankExtraInfo(label: 'Density', value: '0.845'),
                        TankExtraInfo(label: 'Water', value: '12 mm'),
                        TankExtraInfo(label: 'Ullage', value: '3,600'),
                        TankExtraInfo(label: 'Flow', value: '85 L/m'),
                      ],
                    ),
                    TankGauge(
                      title: 'No card',
                      product: 'Diesel',
                      maxCapacity: _capacity,
                      value: _value,
                      darkMode: dark,
                      showCard: false,
                      width: 120,
                      height: 114,
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
