import { TankGauge as TankGaugeCore } from '../index.js';

const EVENTS = ['update', 'alarm', 'alarmchange', 'full', 'empty'];

export function tankGauge(node, config) {
    const gauge = new TankGaugeCore(node, config);
    for (const name of EVENTS) {
        gauge.on(name, (detail) => node.dispatchEvent(new CustomEvent(name, { detail })));
    }
    return {
        gauge,
        update(next) {
            if (next) gauge.update(next);
        },
        destroy() {
            gauge.destroy();
        },
    };
}

export default tankGauge;
