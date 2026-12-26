import { defineComponent, h, onBeforeUnmount, onMounted, ref, watch } from 'vue';
import { TankGauge as TankGaugeCore, DEFAULTS } from '../index.js';

const EVENTS = {
    update: 'update',
    alarm: 'alarm',
    alarmchange: 'alarmChange',
    full: 'full',
    empty: 'empty',
};

const props = {};
for (const key of Object.keys(DEFAULTS)) {
    if (key === 'onClick') continue;
    props[key] = { type: typeof DEFAULTS[key] === 'boolean' ? Boolean : null, default: undefined };
}

export const TankGauge = defineComponent({
    name: 'TankGauge',
    props,
    emits: [...Object.values(EVENTS), 'click'],
    setup(componentProps, { emit, expose }) {
        const host = ref(null);
        let gauge = null;
        let applied = '';

        const toConfig = () => {
            const config = {};
            for (const key of Object.keys(props)) {
                if (componentProps[key] !== undefined) config[key] = componentProps[key];
            }
            return config;
        };

        onMounted(() => {
            const config = toConfig();
            gauge = new TankGaugeCore(host.value, {
                ...config,
                onClick: (cfg, event) => emit('click', cfg, event),
            });
            for (const [eventName, emitted] of Object.entries(EVENTS)) {
                gauge.on(eventName, (payload) => emit(emitted, payload));
            }
            applied = JSON.stringify(config);
            const state = gauge.getState();
            emit('update', { id: gauge.cfg.id, value: state.value, percentage: state.percentage, status: state.status, alarms: state.alarms });
            if (state.anyAlarm) emit('alarmChange', { id: gauge.cfg.id, ...state.alarms, value: state.value, active: true });
        });

        watch(() => JSON.stringify(toConfig()), (signature) => {
            if (!gauge || signature === applied) return;
            applied = signature;
            gauge.update(toConfig());
        });

        onBeforeUnmount(() => {
            if (gauge) gauge.destroy();
            gauge = null;
        });

        expose({
            get instance() { return gauge; },
            update: (patch) => gauge && gauge.update(patch),
            getState: () => (gauge ? gauge.getState() : null),
            setAlarmSound: (enabled) => gauge && gauge.setAlarmSound(enabled),
        });

        return () => h('div', { ref: host });
    },
});

export default TankGauge;
