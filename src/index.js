import { TankGauge } from './core/TankGauge.js';

export { TankGauge };
export { TankGauge as ProTankMeter };
export { DEFAULTS, THEMES, THEME_SIZES, RULER_POSITIONS } from './core/config.js';
export { deriveState, evaluateAlarms } from './core/state.js';
export { injectStyles, TANK_GAUGE_CSS, STYLE_ELEMENT_ID } from './styles/index.js';

export default TankGauge;
