# Changelog

## 1.1.0

- Vue 3 component at `node-tank-gauge/vue`.
- Svelte action at `node-tank-gauge/svelte`.
- `<tank-gauge>` custom element at `node-tank-gauge/element`, usable from Angular and plain HTML.

## 1.0.0

First public release.

- Three models: `industrial`, `cylinder` and `2d`, each with light and dark mode.
- Vanilla JS class (`TankGauge`, also exported as `ProTankMeter`) with ESM, CommonJS and browser builds.
- React component at `node-tank-gauge/react`.
- React Native component at `node-tank-gauge/react-native` (WebView based).
- TypeScript declarations for every entry point.
- Value and bit alarm modes with deadband, alarm tone, and `update`, `alarm`, `alarmchange`, `full`, `empty` and `click` events.
- Industrial artwork shipped as optimized WebP: the bundle is about 190 kB instead of 1.27 MB.
- Every option can be changed at runtime with `update()`, including theme and ruler position.
- Text options are escaped before rendering.
