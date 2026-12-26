# node-tank-gauge

Animated tank level gauges for industrial dashboards, SCADA/HMI screens and IoT monitoring.
Zero dependencies, three visual models, alarms built in.

Works with plain JavaScript, React, Vue, Angular, Svelte and React Native.
A native Flutter version is published separately as [`tank_gauge`](https://pub.dev/packages/tank_gauge).

![Industrial model](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/docs/screenshots/theme-industrial.png)

## Features

- **Three models**: `industrial` (storage tank with roof, staircase and foundation), `cylinder` and `2d`, each in light and dark mode.
- **Live updates**: change the level, status, colour, theme or any other option at runtime. Level changes are animated.
- **Process states**: idle, filling, discharging, full, empty, restricted and out of service, with wave animation, flow arrows and card glow.
- **Alarms**: HH / H / L / LL from thresholds (with deadband) or from PLC bits, with markers, badges, events and an optional alarm tone.
- **Extras**: ruler on the left, right or inside the tank, inlet and outlet pipes, trend sparkline, extra-info grid, tooltip.
- **Small**: about 190 kB, 120 kB gzipped, artwork included. Styles are injected automatically.
- **Typed**: TypeScript declarations for every entry point.

## Models

| `theme: 'industrial'` | `theme: 'cylinder'` | `theme: '2d'` |
| --- | --- | --- |
| ![industrial](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/docs/screenshots/theme-industrial.png) | ![cylinder](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/docs/screenshots/theme-cylinder.png) | ![2d](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/docs/screenshots/theme-2d.png) |

**Dark mode** (`darkMode: true`)

![Industrial model in dark mode](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/docs/screenshots/industrial-dark.png)

**States**: filling, discharging, alarm, out of service, restricted

![States](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/docs/screenshots/states.png)

**Layout options**: ruler inside, bit alarms, extra info with sparkline and pipes, no card

![Layout options](https://raw.githubusercontent.com/randaihsan/node-tank-gauge/main/docs/screenshots/layout-options.png)

## Installation

```bash
npm install node-tank-gauge
```

Or straight from a CDN, no build step:

```html
<script src="https://unpkg.com/node-tank-gauge/dist/tank-gauge.min.js"></script>
```

## Which entry point do I need?

| Environment | Import | Notes |
| --- | --- | --- |
| Browser | `node-tank-gauge` | ESM and CommonJS |
| `<script>` tag | `dist/tank-gauge.min.js` | global `TankGauge` |
| React (web), Next.js | `node-tank-gauge/react` | component |
| Vue 3, Nuxt | `node-tank-gauge/vue` | component |
| Svelte, SvelteKit | `node-tank-gauge/svelte` | action |
| Angular, plain HTML, any framework | `node-tank-gauge/element` | `<tank-gauge>` custom element |
| React Native, Expo | `node-tank-gauge/react-native` | component, needs `react-native-webview` |
| Flutter | [`tank_gauge`](https://pub.dev/packages/tank_gauge) on pub.dev | native widget |
| Node.js / SSR | `node-tank-gauge` | safe to import; create the gauge in the browser |

## Quick start

### Vanilla JavaScript

```html
<div id="tank" style="width: 300px"></div>

<script type="module">
  import TankGauge from 'node-tank-gauge';

  const gauge = new TankGauge('#tank', {
    title: 'Tank 01',
    product: 'Diesel',
    maxCapacity: 5000,
    value: 3250,
    unit: 'L',
    theme: 'industrial',
    showLevelValue: true,
  });

  // Later, when new data arrives:
  gauge.update({ value: 3400, status: 'filling' });
</script>
```

The gauge fills the width of its container, up to the `width` option, so give the container a width.

### React

```jsx
import { useEffect, useState } from 'react';
import { TankGauge } from 'node-tank-gauge/react';

export default function Tank() {
  const [level, setLevel] = useState(3250);

  useEffect(() => {
    const timer = setInterval(() => setLevel((v) => Math.min(5000, v + 25)), 1000);
    return () => clearInterval(timer);
  }, []);

  return (
    <TankGauge
      style={{ width: 300 }}
      title="Tank 01"
      product="Diesel"
      maxCapacity={5000}
      value={level}
      status="filling"
      hhAlarmValue={4750}
      onAlarmChange={(alarm) => console.log('alarm', alarm)}
    />
  );
}
```

Every option below is a prop. Events are `onUpdate`, `onAlarm`, `onAlarmChange`, `onFull`, `onEmpty` and `onClick`.
A `ref` exposes `update()`, `getState()`, `setAlarmSound()` and `instance`.
In Next.js, use it inside a client component (`'use client'`).

### React Native

```bash
npm install node-tank-gauge react-native-webview
```

```jsx
import { TankGauge } from 'node-tank-gauge/react-native';

export default function TankScreen({ level }) {
  return (
    <TankGauge
      title="Tank 01"
      product="Diesel"
      maxCapacity={5000}
      value={level}
      status="filling"
      darkMode
      hhAlarmValue={4750}
      onAlarmChange={(alarm) => console.log('alarm', alarm)}
      onPress={() => console.log('pressed')}
    />
  );
}
```

The component renders the same gauge inside a WebView, so Android and iOS look exactly like the web version.
It takes the full width of its parent and sets its own height. Additional props:

| Prop | Default | Description |
| --- | --- | --- |
| `style` | | Style of the WebView |
| `containerHeight` | auto | Fixed height instead of automatic sizing |
| `backgroundColor` | `'transparent'` | Background behind the gauge |
| `padding` | `8` | Space around the gauge, leaves room for the glow |
| `webViewProps` | | Extra props for the WebView |
| `onPress` | | Called when the gauge is tapped |
| `onError` | | Called if the gauge rejects a configuration |

With Expo, install the WebView with `npx expo install react-native-webview`.
If your Metro version does not read the package `exports` field (React Native older than 0.79), the import above still works through the fallback file shipped at the package root.

### Vue

```vue
<script setup>
import { ref } from 'vue';
import { TankGauge } from 'node-tank-gauge/vue';

const level = ref(3250);
</script>

<template>
  <TankGauge
    style="width: 300px"
    title="Tank 01"
    product="Diesel"
    :max-capacity="5000"
    :value="level"
    status="filling"
    :hh-alarm-value="4750"
    @alarm-change="(alarm) => console.log('alarm', alarm)"
  />
</template>
```

Every option below is a prop. Events are `@update`, `@alarm`, `@alarm-change`, `@full`, `@empty` and `@click`.
A template ref exposes `update()`, `getState()`, `setAlarmSound()` and `instance`.
Requires Vue 3.2 or newer. In Nuxt, wrap it in `<ClientOnly>`.

### Svelte

```svelte
<script>
  import { tankGauge } from 'node-tank-gauge/svelte';

  let level = 3250;
</script>

<div
  style="width: 300px"
  use:tankGauge={{ title: 'Tank 01', maxCapacity: 5000, value: level, status: 'filling' }}
  on:alarmchange={(event) => console.log('alarm', event.detail)}
/>
```

The action updates the gauge whenever its parameter changes and removes it with the element.
Events `update`, `alarm`, `alarmchange`, `full` and `empty` are dispatched on the element, with the payload in `event.detail`.
It is plain JavaScript, so it works with Svelte 3, 4 and 5 and is safe in SvelteKit.

### Web Component (Angular and plain HTML)

```html
<script type="module">
  import 'node-tank-gauge/element';
</script>

<tank-gauge
  style="width: 300px"
  title="Tank 01"
  max-capacity="5000"
  value="3250"
  status="filling"
  show-level-value
></tank-gauge>
```

Every option is available as a kebab-case attribute and as a camelCase property (`element.value = 3400`).
Boolean attributes are on when present and off with `="false"`. Arrays such as `extraData` and `history` are best set as properties.
Events `update`, `alarm`, `alarmchange`, `full` and `empty` bubble from the element, with the payload in `event.detail`.
Without a bundler, load `dist/tank-gauge-element.min.js` with a `<script>` tag instead.

In Angular, import the element once and allow custom elements in the component:

```ts
import { Component, CUSTOM_ELEMENTS_SCHEMA } from '@angular/core';
import 'node-tank-gauge/element';

@Component({
  selector: 'app-tank',
  standalone: true,
  schemas: [CUSTOM_ELEMENTS_SCHEMA],
  template: `
    <tank-gauge
      style="width: 300px"
      title="Tank 01"
      [maxCapacity]="5000"
      [value]="level"
      (alarmchange)="onAlarm($event.detail)"
    ></tank-gauge>
  `,
})
export class TankComponent {
  level = 3250;
  onAlarm(alarm: unknown) { console.log(alarm); }
}
```

## API

### `new TankGauge(container, options)`

`container` is an element, an element id or a CSS selector. `maxCapacity` is the only required option.

| Method | Description |
| --- | --- |
| `update(options)` | Applies a partial set of options and repaints. Returns the gauge. |
| `setValue(value)` | Shortcut for `update({ value })`. |
| `getState()` | `{ value, percentage, status, statusLabel, alarms, anyAlarm, critical, wave }` |
| `on(event, callback)` / `off(event, callback)` | Subscribe to or unsubscribe from an event. |
| `setAlarmSound(enabled)` | Enables or mutes the alarm tone. |
| `destroy()` | Removes the gauge and releases its resources. |

### Events

| Event | Payload | Fires |
| --- | --- | --- |
| `update` | `{ id, value, percentage, status, alarms }` | after every repaint |
| `alarm` | `{ id, value, hh, h, l, ll }` | after every repaint while an alarm is active |
| `alarmchange` | `{ id, value, hh, h, l, ll, active }` | only when an alarm turns on or off |
| `full` / `empty` | `{ id, value }` | when the level reaches 100% / 0% |
| `click` | `{ id, config, event }` | when the gauge is clicked |

```js
gauge.on('alarmchange', ({ hh, ll, active }) => {
  if (active) notifyOperator({ hh, ll });
});
```

### Options

**Data**

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `maxCapacity` | `number` | required | Maximum capacity |
| `value` | `number` | `0` | Current level, clamped to `0..maxCapacity` |
| `unit` | `string` | `'L'` | Unit shown next to the value |
| `title` | `string` | `'STORAGE'` | Heading |
| `product` | `string` | `'FLUID'` | Sub heading |
| `id` | `string` | auto | Used for the element id and event payloads |
| `locale` | `string` | browser | Locale for number formatting |

**Appearance**

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `theme` | `'industrial' \| 'cylinder' \| '2d'` | `'industrial'` | Visual model |
| `color` | `string` | `'#38bdf8'` | Liquid colour |
| `darkMode` | `boolean` | `false` | Dark palette |
| `width` / `height` | `number \| string` | `180` / `250` (`180` / `170` for `industrial`) | Tank size, numbers are pixels |
| `showCard` | `boolean` | `true` | Card with status and alarm badges |
| `cardPadding` | `string` | `'24px 32px'` | Card padding |
| `showStairs` | `boolean` | `true` | Staircase on the industrial model |
| `surface3D` | `boolean` | `true` | Shaded liquid surface on the industrial model |
| `maskBody` | `boolean` | `false` | Greys out the tank structure |

**Readouts**

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `showPercentage` | `boolean` | `true` | Percentage pill on the tank |
| `showLevelValue` | `boolean` | `false` | Value and unit under the tank |
| `showTooltip` | `boolean` | `true` | Hover tooltip |
| `rulerPosition` | `'left' \| 'right' \| 'inside'` | `'right'` | Ruler placement |
| `rulerTicks` | `number` | `10` | Ruler divisions |
| `history` | `number[]` | `[]` | Recent values, drawn as a sparkline |
| `showExtraInfo` | `boolean` | `false` | Shows the `extraData` grid |
| `extraData` | `{ label, value }[]` | `[]` | Up to five cells per row |

**Process**

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `status` | `'idle' \| 'in-service' \| 'filling' \| 'distribution' \| 'restricted' \| 'out-service'` | `'idle'` | `full` and `empty` are derived from the level |
| `showWave` | `boolean` | `true` | Liquid animation while filling or discharging |
| `waveSpeed` / `pulseSpeed` / `breathSpeed` | `number` | `3` / `2.5` / `2` | Animation cycles in seconds |
| `showInlet` / `showOutlet` | `boolean` | `false` | Pipes |
| `inletStatus` / `outletStatus` | `'idle' \| 'flowing' \| 'closed'` | `'idle'` | Pipe state |
| `inletColor` / `outletColor` | `string` | liquid colour | Flow colour |
| `inletLabel` / `outletLabel` | `string` | `''` | Pipe caption |
| `pipeFlowSpeed` | `number` | `1` | Flow cycle in seconds |

**Alarms**

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `alarmMode` | `'value' \| 'bit'` | `'value'` | Thresholds, or flags from your PLC |
| `hhAlarmValue` `hAlarmValue` `lAlarmValue` `llAlarmValue` | `number \| null` | `null` | Thresholds for `value` mode, shown as markers on the ruler |
| `hhAlarm` `hAlarm` `lAlarm` `llAlarm` | `boolean` | `false` | Flags for `bit` mode, shown as badges on the card |
| `deadband` | `number` | `0` | Hysteresis before an active value alarm clears |
| `alarmSound` | `boolean` | `true` | Tone while an alarm is active |
| `useExternalAlarm` | `boolean` | `false` | Set when your app plays its own sound |

Browsers only allow sound after the user has interacted with the page.

**Labels**: `labelIdle`, `labelFilling`, `labelDistribution`, `labelEmpty`, `labelFull`, `labelOOS`, `labelRestricted`, `labelUnknown`, `tooltipVol`, `tooltipLvl`, `tooltipSts`. Use them to translate the gauge:

```js
new TankGauge('#tank', {
  maxCapacity: 5000,
  labelFilling: 'PENGISIAN',
  labelDistribution: 'PENYALURAN',
  labelOOS: 'TIDAK BEROPERASI',
});
```

## Styling

Styles are added to the page the first time a gauge is created. If you prefer a stylesheet file, for example under a strict Content Security Policy, import it yourself:

```js
import 'node-tank-gauge/tank-gauge.css';
```

The industrial artwork is set through CSS custom properties, so you can replace it with your own images:

```css
.tank-widget-container {
  --tank-img-roof: url('/img/my-roof.webp');
  --tank-img-base: url('/img/my-base.webp');
  --tank-img-stairs: url('/img/my-stairs.webp');
}
```

## Migrating from the pre-release class

`ProTankMeter` is still exported and takes the same arguments, so existing code keeps working:

```js
import ProTankMeter from 'node-tank-gauge';
const meter = new ProTankMeter('container-id', { id: 'T1', maxCapacity: 5000 });
```

`id` is now optional, and text options are escaped instead of being inserted as HTML.

## Browser support

Current versions of Chrome, Edge, Firefox and Safari (Safari 16 or newer for responsive text sizing).
React Native uses the system WebView on Android and WKWebView on iOS.

## Development

```bash
npm install
npm run build          # dist/
npm test               # logic tests
npm run test:browser   # end-to-end tests in headless Chrome or Edge
npm run screenshots    # regenerates docs/screenshots
npm run assets         # re-optimizes the artwork in assets-src/
```

Open `examples/index.html` after building for a live demo.

## License

[MIT](./LICENSE) © Randa Ihsan
