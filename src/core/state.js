const NO_ALARMS = Object.freeze({ hh: false, h: false, l: false, ll: false });

function isSet(value) {
    return value !== null && value !== undefined;
}

export function evaluateAlarms(cfg, value, previous = NO_ALARMS) {
    if (cfg.alarmMode === 'bit') {
        return { hh: cfg.hhAlarm === true, h: cfg.hAlarm === true, l: cfg.lAlarm === true, ll: cfg.llAlarm === true };
    }
    const band = cfg.deadband;
    const high = (limit, wasActive) => isSet(limit) && value >= limit - (wasActive ? band : 0);
    const low = (limit, wasActive) => isSet(limit) && value <= limit + (wasActive ? band : 0);
    return {
        hh: high(cfg.hhAlarmValue, previous.hh),
        h: high(cfg.hAlarmValue, previous.h),
        l: low(cfg.lAlarmValue, previous.l),
        ll: low(cfg.llAlarmValue, previous.ll),
    };
}

function isCritical(cfg, value) {
    if (cfg.alarmMode === 'bit') return cfg.llAlarm === true || cfg.hhAlarm === true;
    return (isSet(cfg.llAlarmValue) && value <= cfg.llAlarmValue) || (isSet(cfg.hhAlarmValue) && value >= cfg.hhAlarmValue);
}

function statusLabel(cfg, status) {
    switch (status) {
        case 'out-service': return cfg.labelOOS;
        case 'restricted': return cfg.labelRestricted;
        case 'full': return cfg.labelFull;
        case 'empty': return cfg.labelEmpty;
        case 'filling': return cfg.labelFilling;
        case 'distribution': return cfg.labelDistribution;
        case 'in-service':
        case 'idle': return cfg.labelIdle;
        default: return cfg.labelUnknown;
    }
}

export function deriveState(cfg, previousAlarms) {
    const value = Math.max(0, Math.min(cfg.maxCapacity, cfg.value));
    const percentage = (value / cfg.maxCapacity) * 100;

    let status = cfg.status;
    if (status !== 'out-service') {
        if (percentage >= 100) status = 'full';
        else if (percentage <= 0) status = 'empty';
    }

    const alarms = evaluateAlarms(cfg, value, previousAlarms);
    const anyAlarm = alarms.hh || alarms.h || alarms.l || alarms.ll;
    const wave = cfg.showWave && status !== 'out-service' && status !== 'idle' && percentage > 4 && percentage < 95;

    return {
        value,
        percentage,
        status,
        statusLabel: statusLabel(cfg, status),
        alarms,
        anyAlarm,
        critical: isCritical(cfg, value) && status !== 'out-service',
        wave,
    };
}
