# tank_gauge

Animated tank level gauges for Flutter. Built for industrial dashboards, SCADA
screens, fuel terminals and IoT monitoring apps.

`tank_gauge` is written in pure Dart on top of `CustomPainter`. It has no
third-party dependencies and no platform code, so the same widget runs on
Android, iOS, web, Windows, macOS and Linux.

![Industrial theme](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/flutter/tank_gauge/screenshots/theme_industrial.png)

## Features

- **Three themes**: flat 2D, outlined cylinder, and a rendered industrial
  storage tank with roof, base and spiral stairs.
- **Live level**: change `value` and the liquid animates to the new level.
  Waves and sloshing start automatically while product is moving.
- **Tank status**: idle, filling, discharging, out of service and restricted,
  plus automatic *full* and *empty* detection.
- **Alarms**: HH / H / L / LL from set points with deadband, or from external
  bits such as PLC tags. Alarm changes are reported through a callback.
- **Flexible layout**: ruler on the left, right or inside the tank, optional
  card, inlet and outlet pipes, level value, sparkline and an extra
  information grid.
- **Light and dark mode**, or your own palette.
- **Well behaved**: no running tickers while nothing moves, honours the
  system "reduce motion" setting, scales down in narrow layouts, exposes a
  semantic label.

## Screenshots

| Theme | Preview |
| --- | --- |
| `TankTheme.industrial` | ![Industrial theme](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/flutter/tank_gauge/screenshots/theme_industrial.png) |
| `TankTheme.cylinder` | ![Cylinder theme](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/flutter/tank_gauge/screenshots/theme_cylinder.png) |
| `TankTheme.flat2d` | ![Flat 2D theme](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/flutter/tank_gauge/screenshots/theme_2d.png) |
| Industrial, `darkMode: true` | ![Industrial theme in dark mode](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/flutter/tank_gauge/screenshots/industrial_dark.png) |

**States**: filling, discharging, alarm, out of service, restricted.

![States](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/flutter/tank_gauge/screenshots/states.png)

**Layout options**: ruler left, ruler inside, pipes with bit alarms, extra
information with sparkline.

![Layout options](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/flutter/tank_gauge/screenshots/layout_options.png)

## Installation

```sh
flutter pub add tank_gauge
```

```dart
import 'package:tank_gauge/tank_gauge.dart';
```

No extra setup is needed. The artwork of the industrial theme ships with the
package.

## Quick start

```dart
TankGauge(
  title: 'Tank 01',
  product: 'Diesel',
  unit: 'L',
  maxCapacity: 10000,
  value: 6400,
)
```

Only `maxCapacity` is required. Everything else has a sensible default.

## Live updates

`TankGauge` is a regular widget: rebuild it with new data. The level
transition, the wave and the status glow are animated for you.

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:tank_gauge/tank_gauge.dart';

class TankPanel extends StatefulWidget {
  const TankPanel({super.key, required this.levels});

  /// For example a stream of readings from MQTT, a REST poll or a PLC.
  final Stream<double> levels;

  @override
  State<TankPanel> createState() => _TankPanelState();
}

class _TankPanelState extends State<TankPanel> {
  late final StreamSubscription<double> _subscription;
  double _value = 0;
  double _previous = 0;

  @override
  void initState() {
    super.initState();
    _subscription = widget.levels.listen((reading) {
      setState(() {
        _previous = _value;
        _value = reading;
      });
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TankGauge(
      title: 'Tank 01',
      product: 'Diesel',
      maxCapacity: 10000,
      value: _value,
      status: _value > _previous
          ? TankStatus.filling
          : _value < _previous
              ? TankStatus.distribution
              : TankStatus.idle,
      showLevelValue: true,
      hhAlarmValue: 9500,
      hAlarmValue: 9000,
      lAlarmValue: 1500,
      llAlarmValue: 800,
      deadband: 100,
      onAlarm: (alarms) {
        if (alarms.critical) {
          // Play a sound, show a notification, write a log entry...
        }
      },
    );
  }
}
```

## Themes

```dart
TankGauge(maxCapacity: 100, value: 60, theme: TankTheme.industrial); // default
TankGauge(maxCapacity: 100, value: 60, theme: TankTheme.cylinder);
TankGauge(maxCapacity: 100, value: 60, theme: TankTheme.flat2d);
```

Dark mode and custom colours:

```dart
TankGauge(
  maxCapacity: 100,
  value: 60,
  color: const Color(0xFFF59E0B), // liquid
  darkMode: true,
);

TankGauge(
  maxCapacity: 100,
  value: 60,
  palette: const TankGaugePalette(
    card: Color(0xFF111827),
    textMain: Color(0xFFF9FAFB),
    textSub: Color(0xFF9CA3AF),
    border: Color(0xFF374151),
    surface: Color(0xFF1F2937),
    extraLabel: Color(0xFFE5E7EB),
    extraValue: Color(0xFFFACC15),
    isDark: true,
  ),
);
```

Texts inherit the ambient `DefaultTextStyle`, so the gauge uses your app font.

## Status

| `TankStatus` | Appearance |
| --- | --- |
| `idle`, `inService` | Neutral card. `inService` keeps the liquid moving, `idle` keeps it still. |
| `filling` | Green arrow, green card glow, liquid in motion. |
| `distribution` | Orange arrow, orange card glow, liquid in motion. |
| `outOfService` | Greyed out body with a hazard banner. |
| `restricted` | Greyed out roof, base and stairs with a red banner. |
| `full`, `empty` | Applied automatically at 100 % and 0 % (unless out of service). |

`onStatusChanged` reports the effective status, including the automatic
`full` and `empty`.

## Alarms

**Set points** (`AlarmMode.value`, the default). The gauge compares the level
with the set points and draws them as markers on the ruler.

```dart
TankGauge(
  maxCapacity: 10000,
  value: level,
  hhAlarmValue: 9500,
  hAlarmValue: 9000,
  lAlarmValue: 1500,
  llAlarmValue: 800,
  deadband: 100, // an active alarm clears 100 units past its set point
  onAlarm: (alarms) => debugPrint('$alarms'),
);
```

**External bits** (`AlarmMode.bit`). Use this when the alarms are decided
elsewhere, for example by a PLC. A HH / H / L / LL strip is shown in the corner
of the card.

```dart
TankGauge(
  maxCapacity: 10000,
  value: level,
  alarmMode: AlarmMode.bit,
  hhAlarm: plc.hh,
  hAlarm: plc.h,
  lAlarm: plc.l,
  llAlarm: plc.ll,
);
```

A critical alarm (HH or LL) turns the card glow red. `onAlarm` fires only when
the set of active alarms changes, including when the last one clears.

The package does not play sounds, which keeps it free of plugins. To sound an
alarm, call your audio package of choice from `onAlarm`.

## Properties

### Data

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `maxCapacity` | `double` | required | Capacity of the tank, the top of the scale. |
| `value` | `double` | `0` | Current content, clamped to `0..maxCapacity`. |
| `title` | `String` | `'STORAGE'` | Heading, shown in upper case. |
| `product` | `String` | `'FLUID'` | Sub heading, shown in upper case. |
| `unit` | `String` | `'L'` | Unit of the level value. |
| `status` | `TankStatus` | `idle` | Operating state. |
| `history` | `List<double>` | `[]` | Two or more samples draw a sparkline. |
| `showExtraInfo` | `bool` | `false` | Shows `extraData` below the tank. |
| `extraData` | `List<TankExtraInfo>` | `[]` | Label / value cells, five per row. |
| `labels` | `TankGaugeLabels` | English | Status and banner texts. |
| `valueFormatter` | `String Function(double)?` | `12,500.5` style | Formats the level value. |

### Appearance

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `theme` | `TankTheme` | `industrial` | `flat2d`, `cylinder` or `industrial`. |
| `color` | `Color` | `0xFF38BDF8` | Liquid colour. |
| `width` | `double?` | `180` | Width of the tank body. |
| `height` | `double?` | `250` (`170` for `industrial`) | Height of the tank body. |
| `darkMode` | `bool` | `false` | Uses the dark palette. |
| `palette` | `TankGaugePalette?` | `null` | Custom chrome colours, overrides `darkMode`. |
| `showCard` | `bool` | `true` | Card with status badge and glow. |
| `cardPadding` | `EdgeInsets` | `24 / 32` | Top and side padding of the card. |
| `rulerPosition` | `RulerPosition` | `right` | `left`, `right` or `inside`. |
| `rulerTicks` | `int` | `10` | Intervals on the scale. |
| `showPercentage` | `bool` | `true` | Percentage pill on the tank. |
| `showLevelValue` | `bool` | `false` | Value and unit below the tank. |
| `showStairs` | `bool` | `true` | Stairs of the industrial theme. |
| `surface3D` | `bool` | `true` | Glossy liquid surface (industrial). |
| `maskBody` | `bool` | `false` | Greys out roof, base and stairs. |

### Pipes

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `showInlet` / `showOutlet` | `bool` | `false` | Draws the pipe. |
| `inletStatus` / `outletStatus` | `PipeStatus` | `idle` | `idle`, `flowing` or `closed`. |
| `inletColor` / `outletColor` | `Color?` | `color` | Flow indicator colour. |
| `inletLabel` / `outletLabel` | `String` | `''` | Caption above the pipe. |
| `pipeFlowDuration` | `Duration` | `1 s` | Travel time of the flow indicator. |

### Alarms

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `alarmMode` | `AlarmMode` | `value` | `value` (set points) or `bit` (booleans). |
| `hhAlarmValue`, `hAlarmValue`, `lAlarmValue`, `llAlarmValue` | `double?` | `null` | Set points for `AlarmMode.value`. |
| `hhAlarm`, `hAlarm`, `lAlarm`, `llAlarm` | `bool` | `false` | Bits for `AlarmMode.bit`. |
| `deadband` | `double` | `0` | Hysteresis for set point alarms. |

### Motion

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `showWave` | `bool` | `true` | Wave / slosh while the tank is active and between 4 % and 95 %. |
| `waveDuration` | `Duration` | `3 s` | Wave period, or one slosh swing. |
| `pulseDuration` | `Duration` | `2.5 s` | Card glow period. |
| `breathDuration` | `Duration` | `2 s` | Direction arrow period. |

Animations are switched off when the platform asks for reduced motion
(`MediaQuery.disableAnimations`).

### Callbacks and accessibility

| Property | Type | Description |
| --- | --- | --- |
| `onTap` | `VoidCallback?` | The gauge was tapped. |
| `onAlarm` | `ValueChanged<TankAlarmState>?` | The set of active alarms changed. |
| `onStatusChanged` | `ValueChanged<TankStatus>?` | The effective status changed. |
| `semanticLabel` | `String?` | Replaces the generated screen reader description. |

## Sizing

`width` and `height` describe the tank body. The ruler, the arrow column and
the card are added around it, so a default gauge is roughly 340 x 400 logical
pixels. When the parent is narrower, the whole gauge scales down instead of
overflowing. Put gauges in a `Wrap` or a `GridView` for a tank farm overview.

## Platform support

| Android | iOS | Web | Windows | macOS | Linux |
| :---: | :---: | :---: | :---: | :---: | :---: |
| ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

## Also available for the web

The same gauge exists as a JavaScript package for plain HTML, React, Vue and
other web frameworks:
[`node-tank-gauge` on npm](https://www.npmjs.com/package/node-tank-gauge).

## License

MIT
