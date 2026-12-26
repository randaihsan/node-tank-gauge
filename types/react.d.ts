import type { CSSProperties, ForwardRefExoticComponent, RefAttributes } from 'react';
import type {
    TankGauge as TankGaugeCore, TankGaugeConfig, TankGaugeState,
    UpdateEvent, AlarmEvent, AlarmChangeEvent, LevelEvent,
} from './index';

export * from './index';

export interface TankGaugeProps extends TankGaugeConfig {
    className?: string;
    style?: CSSProperties;
    onUpdate?: (event: UpdateEvent) => void;
    onAlarm?: (event: AlarmEvent) => void;
    onAlarmChange?: (event: AlarmChangeEvent) => void;
    onFull?: (event: LevelEvent) => void;
    onEmpty?: (event: LevelEvent) => void;
}

export interface TankGaugeHandle {
    readonly instance: TankGaugeCore | null;
    update(patch: Partial<TankGaugeConfig>): void;
    getState(): TankGaugeState | null;
    setAlarmSound(enabled: boolean): void;
}

export const TankGauge: ForwardRefExoticComponent<TankGaugeProps & RefAttributes<TankGaugeHandle>>;
export default TankGauge;
