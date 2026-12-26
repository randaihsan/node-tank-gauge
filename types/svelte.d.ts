import type { TankGauge, TankGaugeConfig } from './index';

export * from './index';

export interface TankGaugeActionReturn {
    readonly gauge: TankGauge;
    update(config: Partial<TankGaugeConfig>): void;
    destroy(): void;
}

export function tankGauge(node: HTMLElement, config: TankGaugeConfig): TankGaugeActionReturn;
export default tankGauge;
