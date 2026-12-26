import type { ForwardRefExoticComponent, RefAttributes } from 'react';
import type { StyleProp, ViewStyle } from 'react-native';
import type { WebViewProps } from 'react-native-webview';
import type {
    TankGaugeConfig, UpdateEvent, AlarmEvent, AlarmChangeEvent, LevelEvent,
} from './index';

export type {
    TankGaugeConfig, TankGaugeState, TankTheme, TankStatus, TankResolvedStatus, RulerPosition,
    PipeStatus, AlarmMode, AlarmFlags, ExtraInfoItem, UpdateEvent, AlarmEvent, AlarmChangeEvent, LevelEvent,
} from './index';

export interface TankGaugeProps extends Omit<TankGaugeConfig, 'onClick'> {
    style?: StyleProp<ViewStyle>;
    containerHeight?: number;
    backgroundColor?: string;
    padding?: number;
    webViewProps?: Partial<WebViewProps>;
    onPress?: (event: { id: string | number }) => void;
    onUpdate?: (event: UpdateEvent) => void;
    onAlarm?: (event: AlarmEvent) => void;
    onAlarmChange?: (event: AlarmChangeEvent) => void;
    onFull?: (event: LevelEvent) => void;
    onEmpty?: (event: LevelEvent) => void;
    onError?: (event: { message: string }) => void;
}

export interface TankGaugeHandle {
    update(patch: Partial<TankGaugeConfig>): void;
}

export const TankGauge: ForwardRefExoticComponent<TankGaugeProps & RefAttributes<TankGaugeHandle>>;
export default TankGauge;

export function createGaugeHtml(options?: { backgroundColor?: string; padding?: number }): string;
