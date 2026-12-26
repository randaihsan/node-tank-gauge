export const DEFAULTS = Object.freeze({
    id: null,
    maxCapacity: null,
    value: 0,
    title: 'STORAGE',
    product: 'FLUID',
    unit: 'L',
    locale: undefined,

    theme: 'industrial',
    color: '#38bdf8',
    darkMode: false,
    width: null,
    height: null,
    showCard: true,
    cardWidth: 'max-content',
    cardHeight: 'max-content',
    cardPadding: '24px 32px',
    showStairs: true,
    surface3D: true,
    maskBody: false,

    showPercentage: true,
    showLevelValue: false,
    showTooltip: true,
    showExtraInfo: false,
    extraData: [],
    history: [],

    rulerPosition: 'right',
    rulerTicks: 10,

    status: 'idle',
    showWave: true,
    waveSpeed: 3,
    pulseSpeed: 2.5,
    breathSpeed: 2,

    showInlet: false,
    showOutlet: false,
    inletStatus: 'idle',
    outletStatus: 'idle',
    inletColor: null,
    outletColor: null,
    inletLabel: '',
    outletLabel: '',
    pipeFlowSpeed: 1,

    alarmMode: 'value',
    hhAlarmValue: null,
    hAlarmValue: null,
    lAlarmValue: null,
    llAlarmValue: null,
    hhAlarm: false,
    hAlarm: false,
    lAlarm: false,
    llAlarm: false,
    deadband: 0,
    alarmSound: true,
    useExternalAlarm: false,

    labelIdle: 'IN-SERVICE (IDLE)',
    labelFilling: 'FILLING',
    labelDistribution: 'DISCHARGING',
    labelEmpty: 'TANK EMPTY',
    labelFull: 'FULL CAPACITY',
    labelOOS: 'OUT OF SERVICE',
    labelRestricted: 'RESTRICTED',
    labelUnknown: 'UNKNOWN',
    tooltipVol: 'VOL:',
    tooltipLvl: 'LVL:',
    tooltipSts: 'STS:',

    onClick: null,
});

export const THEMES = Object.freeze(['2d', 'cylinder', 'industrial']);
export const THEME_SIZES = Object.freeze({
    '2d': Object.freeze({ width: 180, height: 250 }),
    cylinder: Object.freeze({ width: 180, height: 250 }),
    industrial: Object.freeze({ width: 180, height: 170 }),
});

export function resolveSize(cfg) {
    const fallback = THEME_SIZES[cfg.theme] || THEME_SIZES.industrial;
    return {
        width: toCssSize(cfg.width == null ? fallback.width : cfg.width),
        height: toCssSize(cfg.height == null ? fallback.height : cfg.height),
    };
}

export const RULER_POSITIONS = Object.freeze(['left', 'right', 'inside']);

const STRUCTURAL_KEYS = [
    'maxCapacity', 'rulerPosition', 'rulerTicks', 'showCard', 'showInlet', 'showOutlet', 'showTooltip',
    'hhAlarmValue', 'hAlarmValue', 'lAlarmValue', 'llAlarmValue',
];

let autoId = 0;

function defined(input) {
    const out = {};
    if (!input) return out;
    for (const key of Object.keys(input)) {
        if (input[key] !== undefined) out[key] = input[key];
    }
    return out;
}

function validate(cfg) {
    if (!Number.isFinite(cfg.maxCapacity) || cfg.maxCapacity <= 0) {
        throw new Error(`TankGauge: 'maxCapacity' is required and must be a number greater than 0.`);
    }
    if (!THEMES.includes(cfg.theme)) {
        throw new Error(`TankGauge: unknown theme '${cfg.theme}'. Use one of: ${THEMES.join(', ')}.`);
    }
    if (!RULER_POSITIONS.includes(cfg.rulerPosition)) {
        throw new Error(`TankGauge: unknown rulerPosition '${cfg.rulerPosition}'. Use one of: ${RULER_POSITIONS.join(', ')}.`);
    }
    cfg.rulerTicks = Math.max(1, Math.round(Number(cfg.rulerTicks) || DEFAULTS.rulerTicks));
    cfg.value = Number(cfg.value) || 0;
    cfg.deadband = Number(cfg.deadband) || 0;
    if (!Array.isArray(cfg.history)) cfg.history = [];
    if (!Array.isArray(cfg.extraData)) cfg.extraData = [];
    return cfg;
}

export function createConfig(input) {
    const cfg = { ...DEFAULTS, ...defined(input) };
    if (cfg.id === null || cfg.id === '') cfg.id = `tank-${++autoId}`;
    return validate(cfg);
}

export function mergeConfig(current, patch) {
    return validate({ ...current, ...defined(patch) });
}

export function needsRebuild(previous, next) {
    return STRUCTURAL_KEYS.some((key) => previous[key] !== next[key]);
}

export function toCssSize(value) {
    return typeof value === 'number' ? `${value}px` : String(value);
}
