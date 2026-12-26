export type TankTheme = '2d' | 'cylinder' | 'industrial';
export type TankStatus = 'idle' | 'in-service' | 'filling' | 'distribution' | 'out-service' | 'restricted';
export type TankResolvedStatus = TankStatus | 'full' | 'empty';
export type RulerPosition = 'left' | 'right' | 'inside';
export type PipeStatus = 'idle' | 'flowing' | 'closed';
export type AlarmMode = 'value' | 'bit';
export type CssSize = number | string;

export interface ExtraInfoItem {
    label: string;
    value: string | number;
}

export interface AlarmFlags {
    hh: boolean;
    h: boolean;
    l: boolean;
    ll: boolean;
}

export interface TankGaugeConfig {
    maxCapacity: number;
    value?: number;
    id?: string | number;
    title?: string;
    product?: string;
    unit?: string;
    locale?: string | string[];

    theme?: TankTheme;
    color?: string;
    darkMode?: boolean;
    width?: CssSize | null;
    height?: CssSize | null;
    showCard?: boolean;
    cardWidth?: CssSize;
    cardHeight?: CssSize;
    cardPadding?: CssSize;
    showStairs?: boolean;
    surface3D?: boolean;
    maskBody?: boolean;

    showPercentage?: boolean;
    showLevelValue?: boolean;
    showTooltip?: boolean;
    showExtraInfo?: boolean;
    extraData?: ExtraInfoItem[];
    history?: number[];

    rulerPosition?: RulerPosition;
    rulerTicks?: number;

    status?: TankStatus;
    showWave?: boolean;
    waveSpeed?: number;
    pulseSpeed?: number;
    breathSpeed?: number;

    showInlet?: boolean;
    showOutlet?: boolean;
    inletStatus?: PipeStatus;
    outletStatus?: PipeStatus;
    inletColor?: string | null;
    outletColor?: string | null;
    inletLabel?: string;
    outletLabel?: string;
    pipeFlowSpeed?: number;

    alarmMode?: AlarmMode;
    hhAlarmValue?: number | null;
    hAlarmValue?: number | null;
    lAlarmValue?: number | null;
    llAlarmValue?: number | null;
    hhAlarm?: boolean;
    hAlarm?: boolean;
    lAlarm?: boolean;
    llAlarm?: boolean;
    deadband?: number;
    alarmSound?: boolean;
    useExternalAlarm?: boolean;

    labelIdle?: string;
    labelFilling?: string;
    labelDistribution?: string;
    labelEmpty?: string;
    labelFull?: string;
    labelOOS?: string;
    labelRestricted?: string;
    labelUnknown?: string;
    tooltipVol?: string;
    tooltipLvl?: string;
    tooltipSts?: string;

    onClick?: ((config: Required<TankGaugeConfig>, event: MouseEvent) => void) | null;
}

export interface TankGaugeState {
    value: number;
    percentage: number;
    status: TankResolvedStatus;
    statusLabel: string;
    alarms: AlarmFlags;
    anyAlarm: boolean;
    critical: boolean;
    wave: boolean;
}

export interface UpdateEvent {
    id: string | number;
    value: number;
    percentage: number;
    status: TankResolvedStatus;
    alarms: AlarmFlags;
}

export interface AlarmEvent extends AlarmFlags {
    id: string | number;
    value: number;
}

export interface AlarmChangeEvent extends AlarmEvent {
    active: boolean;
}

export interface LevelEvent {
    id: string | number;
    value: number;
}

export interface ClickEvent {
    id: string | number;
    config: Required<TankGaugeConfig>;
    event: MouseEvent;
}

export interface TankGaugeEventMap {
    update: UpdateEvent;
    alarm: AlarmEvent;
    alarmchange: AlarmChangeEvent;
    full: LevelEvent;
    empty: LevelEvent;
    click: ClickEvent;
}

export class TankGauge {
    static readonly defaults: Readonly<Required<TankGaugeConfig>>;

    constructor(container: string | HTMLElement, config: TankGaugeConfig);

    readonly container: HTMLElement;
    readonly widget: HTMLDivElement | null;
    readonly cfg: Required<TankGaugeConfig>;

    update(patch?: Partial<TankGaugeConfig>): this;
    setValue(value: number): this;
    getState(): TankGaugeState | null;
    setAlarmSound(enabled: boolean): this;
    on<K extends keyof TankGaugeEventMap>(event: K, callback: (payload: TankGaugeEventMap[K]) => void): this;
    off<K extends keyof TankGaugeEventMap>(event: K, callback?: (payload: TankGaugeEventMap[K]) => void): this;
    destroy(): void;
}

export { TankGauge as ProTankMeter };

export const DEFAULTS: Readonly<Required<TankGaugeConfig>>;
export const THEMES: readonly TankTheme[];
export const THEME_SIZES: Readonly<Record<TankTheme, Readonly<{ width: number; height: number }>>>;
export const RULER_POSITIONS: readonly RulerPosition[];
export const STYLE_ELEMENT_ID: string;
export const TANK_GAUGE_CSS: string;

export function injectStyles(root?: Document | ShadowRoot): void;
export function deriveState(config: Required<TankGaugeConfig>, previousAlarms?: AlarmFlags): TankGaugeState;
export function evaluateAlarms(config: Required<TankGaugeConfig>, value: number, previousAlarms?: AlarmFlags): AlarmFlags;

export default TankGauge;
