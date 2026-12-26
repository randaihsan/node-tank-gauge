## 1.0.0

Initial release.

- `TankGauge` widget with three themes: `flat2d`, `cylinder` and `industrial`.
- Animated level changes, wave (2D) and slosh (cylinder, industrial) motion.
- Status handling: idle, in service, filling, discharging, out of service,
  restricted, with automatic full and empty detection.
- HH / H / L / LL alarms from set points (with deadband) or from external bits.
- Ruler on the left, on the right or inside the tank, with alarm markers.
- Optional card with status badge and glow, inlet and outlet pipes, level
  value, sparkline and extra information grid.
- Light and dark palettes, or a custom `TankGaugePalette`.
- `onTap`, `onAlarm` and `onStatusChanged` callbacks.
