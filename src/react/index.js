import { createElement, forwardRef, useEffect, useImperativeHandle, useRef } from 'react';
import { TankGauge as TankGaugeCore } from '../index.js';

const EVENT_PROPS = {
    onUpdate: 'update',
    onAlarm: 'alarm',
    onAlarmChange: 'alarmchange',
    onFull: 'full',
    onEmpty: 'empty',
};

function toConfig(props) {
    const config = {};
    for (const key of Object.keys(props)) {
        if (key in EVENT_PROPS || key === 'onClick') continue;
        config[key] = props[key];
    }
    return config;
}

export const TankGauge = forwardRef(function TankGauge({ className, style, ...props }, ref) {
    const hostRef = useRef(null);
    const gaugeRef = useRef(null);
    const propsRef = useRef(props);
    const appliedRef = useRef('');
    propsRef.current = props;

    const config = toConfig(props);
    const signature = JSON.stringify(config);

    useEffect(() => {
        const gauge = new TankGaugeCore(hostRef.current, {
            ...toConfig(propsRef.current),
            onClick: (cfg, event) => {
                if (typeof propsRef.current.onClick === 'function') propsRef.current.onClick(cfg, event);
            },
        });
        for (const [prop, eventName] of Object.entries(EVENT_PROPS)) {
            gauge.on(eventName, (payload) => {
                if (typeof propsRef.current[prop] === 'function') propsRef.current[prop](payload);
            });
        }
        const state = gauge.getState();
        const emit = (prop, payload) => {
            if (typeof propsRef.current[prop] === 'function') propsRef.current[prop](payload);
        };
        emit('onUpdate', { id: gauge.cfg.id, value: state.value, percentage: state.percentage, status: state.status, alarms: state.alarms });
        if (state.anyAlarm) emit('onAlarmChange', { id: gauge.cfg.id, ...state.alarms, value: state.value, active: true });
        gaugeRef.current = gauge;
        appliedRef.current = JSON.stringify(toConfig(propsRef.current));
        return () => {
            gauge.destroy();
            gaugeRef.current = null;
        };
    }, []);

    useEffect(() => {
        if (!gaugeRef.current || appliedRef.current === signature) return;
        appliedRef.current = signature;
        gaugeRef.current.update(config);
    });

    useImperativeHandle(ref, () => ({
        get instance() { return gaugeRef.current; },
        update: (patch) => gaugeRef.current && gaugeRef.current.update(patch),
        getState: () => (gaugeRef.current ? gaugeRef.current.getState() : null),
        setAlarmSound: (enabled) => gaugeRef.current && gaugeRef.current.setAlarmSound(enabled),
    }), []);

    return createElement('div', { ref: hostRef, className, style });
});

export default TankGauge;
