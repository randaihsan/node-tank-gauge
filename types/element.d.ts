import type {
    TankGauge, TankGaugeConfig, TankGaugeState,
    UpdateEvent, AlarmEvent, AlarmChangeEvent, LevelEvent,
} from './index';

export * from './index';

type ElementConfig = Omit<TankGaugeConfig, 'id' | 'title' | 'onClick' | 'maxCapacity'> & { maxCapacity?: number; title: string };

export interface TankGaugeElementEventMap extends HTMLElementEventMap {
    update: CustomEvent<UpdateEvent>;
    alarm: CustomEvent<AlarmEvent>;
    alarmchange: CustomEvent<AlarmChangeEvent>;
    full: CustomEvent<LevelEvent>;
    empty: CustomEvent<LevelEvent>;
    gaugeerror: CustomEvent<{ message: string }>;
}

export interface TankGaugeElement extends ElementConfig {}
export class TankGaugeElement extends HTMLElement {
    readonly instance: TankGauge | null;
    update(patch: Partial<TankGaugeConfig>): void;
    getState(): TankGaugeState | null;
    setAlarmSound(enabled: boolean): void;
    addEventListener<K extends keyof TankGaugeElementEventMap>(type: K, listener: (this: TankGaugeElement, event: TankGaugeElementEventMap[K]) => void, options?: boolean | AddEventListenerOptions): void;
    addEventListener(type: string, listener: EventListenerOrEventListenerObject, options?: boolean | AddEventListenerOptions): void;
}

export function defineTankGaugeElement(tagName?: string): CustomElementConstructor | null;
export default TankGaugeElement;

declare global {
    interface HTMLElementTagNameMap {
        'tank-gauge': TankGaugeElement;
    }
}
