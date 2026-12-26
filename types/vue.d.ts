import type { AllowedComponentProps, ComponentCustomProps, VNodeProps } from 'vue';
import type {
    TankGauge as TankGaugeCore, TankGaugeConfig, TankGaugeState,
    UpdateEvent, AlarmEvent, AlarmChangeEvent, LevelEvent,
} from './index';

export * from './index';

export interface TankGaugeProps extends Omit<TankGaugeConfig, 'onClick'> {
    onUpdate?: (event: UpdateEvent) => void;
    onAlarm?: (event: AlarmEvent) => void;
    onAlarmChange?: (event: AlarmChangeEvent) => void;
    onFull?: (event: LevelEvent) => void;
    onEmpty?: (event: LevelEvent) => void;
    onClick?: (config: TankGaugeConfig, event: MouseEvent) => void;
}

export interface TankGaugeExposed {
    readonly instance: TankGaugeCore | null;
    update(patch: Partial<TankGaugeConfig>): void;
    getState(): TankGaugeState | null;
    setAlarmSound(enabled: boolean): void;
}

export const TankGauge: new () => TankGaugeExposed & {
    $props: TankGaugeProps & AllowedComponentProps & ComponentCustomProps & VNodeProps;
};
export default TankGauge;
