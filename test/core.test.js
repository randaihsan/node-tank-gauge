import test from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import TankGauge, { ProTankMeter, DEFAULTS, deriveState, evaluateAlarms, TANK_GAUGE_CSS, injectStyles } from '../dist/index.js';

const config = (overrides) => ({ ...DEFAULTS, maxCapacity: 1000, ...overrides });

test('importing the package does not need a DOM', () => {
    assert.equal(typeof TankGauge, 'function');
    assert.equal(ProTankMeter, TankGauge);
    assert.doesNotThrow(() => injectStyles());
    assert.throws(() => new TankGauge('tank', { maxCapacity: 100 }), /DOM is required/);
});

test('CommonJS build exposes the same API', () => {
    const cjs = createRequire(import.meta.url)('../dist/index.cjs');
    assert.equal(typeof cjs.TankGauge, 'function');
    assert.equal(cjs.default, cjs.TankGauge);
    assert.equal(cjs.ProTankMeter, cjs.TankGauge);
});

test('stylesheet ships all three themes with compact artwork', () => {
    for (const theme of ['.theme-2d', '.theme-cylinder', '.theme-industrial']) assert.ok(TANK_GAUGE_CSS.includes(theme), theme);
    assert.ok(TANK_GAUGE_CSS.includes('data:image/webp;base64,'));
    assert.ok(!TANK_GAUGE_CSS.includes('data:image/png'));
    assert.ok(TANK_GAUGE_CSS.length < 200 * 1024, `stylesheet is ${TANK_GAUGE_CSS.length} bytes`);
});

test('value is clamped and converted to a percentage', () => {
    assert.equal(deriveState(config({ value: 250 })).percentage, 25);
    assert.equal(deriveState(config({ value: -50 })).value, 0);
    assert.equal(deriveState(config({ value: 5000 })).value, 1000);
});

test('status becomes full or empty from the level, except when out of service', () => {
    assert.equal(deriveState(config({ value: 1000, status: 'filling' })).status, 'full');
    assert.equal(deriveState(config({ value: 0, status: 'distribution' })).status, 'empty');
    assert.equal(deriveState(config({ value: 0, status: 'out-service' })).status, 'out-service');
    assert.equal(deriveState(config({ value: 500, status: 'filling' })).statusLabel, 'FILLING');
    assert.equal(deriveState(config({ value: 500, status: 'something-else' })).statusLabel, 'UNKNOWN');
});

test('wave only runs while liquid is moving and the tank is partly filled', () => {
    assert.equal(deriveState(config({ value: 500, status: 'filling' })).wave, true);
    assert.equal(deriveState(config({ value: 500, status: 'idle' })).wave, false);
    assert.equal(deriveState(config({ value: 980, status: 'filling' })).wave, false);
    assert.equal(deriveState(config({ value: 500, status: 'filling', showWave: false })).wave, false);
});

test('value alarms follow the thresholds', () => {
    const cfg = config({ hhAlarmValue: 900, hAlarmValue: 800, lAlarmValue: 200, llAlarmValue: 100 });
    assert.deepEqual(evaluateAlarms(cfg, 950), { hh: true, h: true, l: false, ll: false });
    assert.deepEqual(evaluateAlarms(cfg, 850), { hh: false, h: true, l: false, ll: false });
    assert.deepEqual(evaluateAlarms(cfg, 500), { hh: false, h: false, l: false, ll: false });
    assert.deepEqual(evaluateAlarms(cfg, 50), { hh: false, h: false, l: true, ll: true });
    assert.equal(deriveState({ ...cfg, value: 950 }).critical, true);
    assert.equal(deriveState({ ...cfg, value: 850 }).critical, false);
});

test('deadband keeps an active alarm on until the level clears the band', () => {
    const cfg = config({ hAlarmValue: 800, lAlarmValue: 200, deadband: 20 });
    const active = evaluateAlarms(cfg, 810);
    assert.equal(active.h, true);
    assert.equal(evaluateAlarms(cfg, 790, active).h, true, 'still inside the band');
    assert.equal(evaluateAlarms(cfg, 775, active).h, false, 'cleared');
    assert.equal(evaluateAlarms(cfg, 790).h, false, 'does not trigger early');
    const low = evaluateAlarms(cfg, 190);
    assert.equal(evaluateAlarms(cfg, 215, low).l, true);
    assert.equal(evaluateAlarms(cfg, 225, low).l, false);
});

test('bit alarms ignore thresholds and use the flags', () => {
    const cfg = config({ alarmMode: 'bit', hhAlarmValue: 900, hAlarm: true, llAlarm: true });
    assert.deepEqual(evaluateAlarms(cfg, 950), { hh: false, h: true, l: false, ll: true });
    assert.equal(deriveState({ ...cfg, value: 500 }).critical, true);
});
