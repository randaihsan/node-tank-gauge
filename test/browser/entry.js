import { createElement, createRef, StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { flushSync } from 'react-dom';
import TankGauge, { ProTankMeter, STYLE_ELEMENT_ID } from '../../dist/index.js';
import { TankGauge as ReactGauge } from '../../dist/react.js';
import { TankGauge as NativeGauge } from '../../dist/react-native.js';
import { createApp, h, nextTick, reactive, ref as vueRef } from 'vue';
import { TankGauge as VueGauge } from '../../dist/vue.js';
import { tankGauge } from '../../dist/svelte.js';
import { TankGaugeElement } from '../../dist/element.js';

const results = [];
const check = (name, condition, detail = '') => results.push(`${condition ? 'PASS' : 'FAIL'} ${name}${condition ? '' : ` ${detail}`}`);
const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const host = (id) => {
    const element = document.createElement('div');
    element.id = id;
    element.style.width = '320px';
    document.body.appendChild(element);
    return element;
};

async function core() {
    host('core');
    const gauge = new ProTankMeter('core', { id: 'T1', maxCapacity: 1000, value: 500, title: '<b>Tank</b>', alarmSound: false, hhAlarmValue: 900, deadband: 20 });
    const widget = gauge.widget;
    check('legacy constructor signature works', gauge instanceof TankGauge && widget.id === 'widget-T1');
    check('styles injected once', document.querySelectorAll(`#${STYLE_ELEMENT_ID}`).length === 1);
    check('title is escaped, not parsed as HTML', widget.querySelector('.tank-title').textContent === '<b>Tank</b>' && !widget.querySelector('.tank-title b'));
    check('percentage text', widget.querySelector('.pct-display').textContent === '50.0%');
    check('industrial fill is scaled', widget.style.getPropertyValue('--fill-pct') === '47.5%');
    check('artwork resolves', getComputedStyle(widget.querySelector('.tank-body'), '::before').backgroundImage.startsWith('url("data:image/webp'));

    const events = [];
    gauge.on('alarmchange', (event) => events.push(event));
    gauge.update({ value: 950, status: 'filling' });
    check('alarm turns on', widget.classList.contains('level-alarm') && widget.querySelector('.scada-marker-hh').classList.contains('is-active'));
    gauge.update({ value: 890 });
    check('deadband holds the alarm', gauge.getState().alarms.hh === true);
    gauge.update({ value: 870 });
    check('alarm clears past the deadband', gauge.getState().alarms.hh === false);
    check('alarmchange fires only on transitions', events.length === 2 && events[0].active === true && events[1].active === false, JSON.stringify(events));

    gauge.update({ value: 400, status: 'filling' });
    check('wave while filling', widget.classList.contains('has-wave') && widget.classList.contains('is-filling') && !!widget.querySelector('.svg-up'));
    gauge.update({ theme: 'cylinder', darkMode: true });
    check('theme and dark mode switch live', widget.classList.contains('theme-cylinder') && !widget.classList.contains('theme-industrial') && widget.classList.contains('is-dark-mode'));
    gauge.update({ rulerPosition: 'inside', showInlet: true, inletStatus: 'flowing' });
    check('structural options rebuild the markup', !!widget.querySelector('.inner-ruler-container') && !widget.querySelector('.ruler-container') && widget.querySelector('.pipe-inlet').classList.contains('is-flowing'));
    gauge.update({ status: 'out-service' });
    check('out of service banner has its label', widget.classList.contains('is-oos') && getComputedStyle(widget.querySelector('.tank-core-wrapper'), '::after').content.includes('OUT OF SERVICE'));
    gauge.update({ status: 'idle', value: 1000 });
    check('full status is derived', gauge.getState().status === 'full' && widget.querySelector('.status-badge').textContent === 'FULL CAPACITY');
    gauge.update({ showExtraInfo: true, extraData: [{ label: 'Temp', value: '<i>30</i>' }], history: [1, 3, 2] });
    check('extra info and sparkline render', widget.querySelector('.extra-info-val').textContent === '<i>30</i>' && !!widget.querySelector('.sparkline-svg polyline'));
    let clicks = 0;
    gauge.on('click', () => { clicks += 1; });
    widget.click();
    check('click event', clicks === 1);
    let threw = false;
    try { gauge.update({ theme: 'nope' }); } catch (error) { threw = true; }
    check('invalid theme is rejected', threw);
    gauge.destroy();
    check('destroy removes the widget', !document.getElementById('widget-T1') && gauge.widget === null);
    widget.click();
    check('no listeners after destroy', clicks === 1);
}

async function react() {
    const root = createRoot(host('react'));
    const ref = createRef();
    const seen = { updates: 0, alarms: [] };
    const render = (props) => flushSync(() => root.render(createElement(StrictMode, null, createElement(ReactGauge, {
        ref, maxCapacity: 200, alarmSound: false, hAlarmValue: 150, theme: '2d',
        onUpdate: () => { seen.updates += 1; }, onAlarmChange: (event) => seen.alarms.push(event.active), ...props,
    }))));
    render({ value: 50 });
    await wait(50);
    const container = document.getElementById('react');
    check('react: one widget under StrictMode', container.querySelectorAll('.tank-widget-container').length === 1);
    check('react: initial value', container.querySelector('.pct-display').textContent === '25.0%');
    const before = seen.updates;
    render({ value: 50 });
    await wait(20);
    check('react: identical props do not repaint', seen.updates === before);
    render({ value: 160 });
    await wait(20);
    check('react: prop change updates the gauge', container.querySelector('.pct-display').textContent === '80.0%');
    check('react: onAlarmChange', seen.alarms.length === 1 && seen.alarms[0] === true, JSON.stringify(seen.alarms));
    check('react: ref handle', ref.current.getState().percentage === 80 && ref.current.instance instanceof TankGauge);
    flushSync(() => root.unmount());
    check('react: unmount cleans up', container.querySelectorAll('.tank-widget-container').length === 0);
}

async function reactNative() {
    const root = createRoot(host('native'));
    const seen = { updates: [], alarms: [], errors: [], presses: 0 };
    const render = (props) => flushSync(() => root.render(createElement(NativeGauge, {
        maxCapacity: 1000, alarmSound: false, llAlarmValue: 100, title: 'RN Tank',
        onUpdate: (event) => seen.updates.push(event), onAlarmChange: (event) => seen.alarms.push(event.active),
        onError: (event) => seen.errors.push(event.message), onPress: () => { seen.presses += 1; }, ...props,
    })));
    render({ value: 600 });
    await wait(400);
    const frame = document.querySelector('#native iframe');
    const inner = frame.contentDocument;
    check('rn: gauge renders inside the WebView document', inner.querySelectorAll('.tank-widget-container').length === 1 && inner.querySelector('.pct-display').textContent === '60.0%');
    check('rn: initial update reaches React Native', seen.updates.length >= 1 && seen.updates[0].percentage === 60, JSON.stringify(seen.updates[0]));
    check('rn: tooltip is off by default', !inner.querySelector('.tank-tooltip'));
    check('rn: height follows the content', Number(frame.dataset.height) > 300 && Number(frame.dataset.height) !== 360, frame.dataset.height);
    render({ value: 50, status: 'distribution' });
    await wait(200);
    check('rn: prop change is injected', inner.querySelector('.pct-display').textContent === '5.0%' && inner.querySelector('.tank-widget-container').classList.contains('is-distribution'));
    check('rn: alarm event crosses the bridge', seen.alarms.length === 1 && seen.alarms[0] === true, JSON.stringify(seen.alarms));
    inner.querySelector('.tank-widget-container').click();
    await wait(20);
    check('rn: onPress', seen.presses === 1);
    check('rn: no bridge errors', seen.errors.length === 0, seen.errors.join('; '));
    flushSync(() => root.unmount());
}

async function vue() {
    const container = host('vue');
    const state = reactive({ value: 50, show: true });
    const handle = vueRef(null);
    const seen = { updates: 0, alarms: [], clicks: 0 };
    const app = createApp({
        render: () => (state.show ? h(VueGauge, {
            ref: handle, class: 'from-parent', maxCapacity: 200, alarmSound: false, hAlarmValue: 150, theme: '2d', value: state.value,
            onUpdate: () => { seen.updates += 1; }, onAlarmChange: (event) => seen.alarms.push(event.active), onClick: () => { seen.clicks += 1; },
        }) : null),
    });
    app.mount(container);
    await nextTick();
    check('vue: one widget', container.querySelectorAll('.tank-widget-container').length === 1);
    check('vue: initial value', container.querySelector('.pct-display').textContent === '25.0%');
    check('vue: initial update is emitted', seen.updates === 1, String(seen.updates));
    check('vue: unset boolean props keep the defaults', !!container.querySelector('.tank-card') || handle.value.instance.cfg.showCard === true);
    check('vue: class falls through to the host', container.firstElementChild.classList.contains('from-parent'));
    state.value = 160;
    await nextTick();
    check('vue: prop change updates the gauge', container.querySelector('.pct-display').textContent === '80.0%');
    check('vue: alarm-change', seen.alarms.length === 1 && seen.alarms[0] === true, JSON.stringify(seen.alarms));
    check('vue: exposed handle', handle.value.getState().percentage === 80 && handle.value.instance instanceof TankGauge);
    container.querySelector('.tank-widget-container').click();
    check('vue: click', seen.clicks === 1, String(seen.clicks));
    state.show = false;
    await nextTick();
    check('vue: unmount cleans up', container.querySelectorAll('.tank-widget-container').length === 0);
    app.unmount();
}

async function svelte() {
    const node = host('svelte');
    const seen = [];
    node.addEventListener('alarmchange', (event) => seen.push(event.detail.active));
    const action = tankGauge(node, { maxCapacity: 400, value: 100, alarmSound: false, hAlarmValue: 300 });
    check('svelte: action renders', node.querySelector('.pct-display').textContent === '25.0%');
    action.update({ maxCapacity: 400, value: 320, alarmSound: false, hAlarmValue: 300 });
    check('svelte: update applies the new parameter', node.querySelector('.pct-display').textContent === '80.0%');
    check('svelte: events are dispatched on the node', seen.length === 1 && seen[0] === true, JSON.stringify(seen));
    action.destroy();
    check('svelte: destroy cleans up', node.querySelectorAll('.tank-widget-container').length === 0);
}

async function element() {
    const container = host('element');
    const seen = { updates: [], alarms: [] };
    container.addEventListener('update', (event) => seen.updates.push(event.detail.percentage));
    container.addEventListener('alarmchange', (event) => seen.alarms.push(event.detail.active));
    container.innerHTML = '<tank-gauge title="5000" max-capacity="1000" value="250" theme="cylinder" alarm-sound="false" show-level-value hh-alarm-value="900" history="[1,2,3]"></tank-gauge>';
    const el = container.querySelector('tank-gauge');
    await wait(10);
    check('element: registered and rendered', el instanceof TankGaugeElement && el.querySelector('.pct-display').textContent === '25.0%');
    check('element: attributes are typed', el.instance.cfg.maxCapacity === 1000 && el.instance.cfg.title === '5000' && el.instance.cfg.alarmSound === false && el.instance.cfg.showLevelValue === true && el.instance.cfg.history.length === 3, JSON.stringify([el.instance.cfg.maxCapacity, el.instance.cfg.title, el.instance.cfg.alarmSound, el.instance.cfg.showLevelValue]));
    check('element: theme attribute', el.querySelector('.tank-widget-container').classList.contains('theme-cylinder'));
    check('element: initial update event bubbles', seen.updates[0] === 25, JSON.stringify(seen.updates));
    el.setAttribute('value', '950');
    await wait(10);
    check('element: attribute change updates the gauge', el.querySelector('.pct-display').textContent === '95.0%');
    check('element: alarmchange event', seen.alarms.length === 1 && seen.alarms[0] === true, JSON.stringify(seen.alarms));
    el.value = 500;
    el.extraData = [{ label: 'Temp', value: '30' }];
    el.showExtraInfo = true;
    await wait(10);
    check('element: properties update the gauge', el.querySelector('.pct-display').textContent === '50.0%' && el.querySelector('.extra-info-val').textContent === '30');
    check('element: getState', el.getState().percentage === 50);
    const late = document.createElement('tank-gauge');
    late.maxCapacity = 100;
    late.value = 40;
    late.alarmSound = false;
    container.appendChild(late);
    await wait(10);
    check('element: created from script with properties', late.querySelector('.pct-display').textContent === '40.0%');
    el.remove();
    check('element: removal destroys the gauge', el.instance === null);
}

(async () => {
    for (const suite of [core, react, reactNative, vue, svelte, element]) {
        try { await suite(); } catch (error) { results.push(`FAIL ${suite.name} threw: ${error && error.stack || error}`); }
    }
    const failed = results.filter((line) => line.startsWith('FAIL')).length;
    const output = document.createElement('pre');
    output.id = 'result';
    output.textContent = `${results.join('\n')}\n${failed === 0 ? 'ALL PASSED' : `${failed} FAILED`} (${results.length} checks)`;
    document.body.appendChild(output);
})();
