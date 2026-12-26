import { createConfig, mergeConfig, needsRebuild, resolveSize, toCssSize, DEFAULTS } from './config.js';
import { deriveState } from './state.js';
import { AlarmSound } from './alarm-sound.js';
import { ARROW_UP, ARROW_DOWN, buildMarkup, sparklineMarkup, extraInfoMarkup, tooltipMarkup } from './template.js';
import { injectStyles } from '../styles/index.js';

const ALARM_TYPES = ['hh', 'h', 'l', 'll'];
const STATUS_CLASSES = ['theme-2d', 'theme-cylinder', 'theme-industrial', 'has-wave', 'is-filling', 'is-distribution', 'level-alarm', 'is-oos', 'is-restricted', 'is-masked'];

function resolveContainer(target) {
    if (typeof document === 'undefined') {
        throw new Error('TankGauge: a DOM is required. Create the gauge in the browser (for example inside useEffect or onMounted).');
    }
    const element = typeof target === 'string'
        ? (document.getElementById(target) || document.querySelector(target))
        : target;
    if (!element || element.nodeType !== 1) throw new Error('TankGauge: container element not found.');
    return element;
}

function pipeClass(side, status) {
    const state = status === 'flowing' ? 'is-flowing' : (status === 'closed' ? 'is-closed' : 'is-idle');
    return `pipe pipe-${side} ${state}`;
}

function setDisplay(element, visible, display = 'block') {
    if (element) element.style.display = visible ? display : 'none';
}

export class TankGauge {
    constructor(container, config) {
        this.container = resolveContainer(container);
        this.cfg = createConfig(config);

        this._listeners = {};
        this._alarms = undefined;
        this._state = null;
        this._sound = new AlarmSound();
        this._handleClick = (event) => {
            if (typeof this.cfg.onClick === 'function') this.cfg.onClick(this.cfg, event);
            this._emit('click', { id: this.cfg.id, config: this.cfg, event });
        };

        const root = this.container.getRootNode ? this.container.getRootNode() : document;
        injectStyles(root);

        this.widget = document.createElement('div');
        this.widget.className = 'tank-widget-container';
        this.widget.id = `widget-${this.cfg.id}`;
        this.widget.addEventListener('click', this._handleClick);
        this.container.appendChild(this.widget);

        this._build();
        this._paint();
    }

    update(patch = {}) {
        if (!this.widget) return this;
        const previous = this.cfg;
        this.cfg = mergeConfig(previous, patch);
        if (needsRebuild(previous, this.cfg)) this._build();
        this._paint();
        return this;
    }

    setValue(value) {
        return this.update({ value });
    }

    getState() {
        return this._state ? { ...this._state, alarms: { ...this._state.alarms } } : null;
    }

    setAlarmSound(enabled) {
        this.cfg.alarmSound = enabled === true;
        if (!this.cfg.alarmSound) this._sound.stop();
        return this;
    }

    on(event, callback) {
        (this._listeners[event] || (this._listeners[event] = [])).push(callback);
        return this;
    }

    off(event, callback) {
        if (!this._listeners[event]) return this;
        this._listeners[event] = callback ? this._listeners[event].filter((cb) => cb !== callback) : [];
        return this;
    }

    destroy() {
        this._sound.stop();
        if (this.widget) {
            this.widget.removeEventListener('click', this._handleClick);
            if (this.widget.parentNode) this.widget.parentNode.removeChild(this.widget);
        }
        this.widget = null;
        this.dom = null;
        this._listeners = {};
    }

    _emit(event, payload) {
        const listeners = this._listeners[event];
        if (listeners) listeners.slice().forEach((callback) => callback(payload));
    }

    _build() {
        const widget = this.widget;
        widget.innerHTML = buildMarkup(this.cfg);
        const find = (selector) => widget.querySelector(selector);
        const byType = (prefix) => Object.fromEntries(ALARM_TYPES.map((type) => [type, find(`${prefix}${type}`)]));
        this.dom = {
            title: find('.tank-title'),
            product: find('.tank-product'),
            core: find('.tank-core-wrapper'),
            liquid: find('.liquid'),
            surface: find('.liquid-surface'),
            pctDisplay: find('.pct-display'),
            lvlDisplay: find('.lvl-display'),
            statusBadge: find('.status-badge'),
            arrowWrapper: find('.arrow-wrapper'),
            tooltip: find('.tank-tooltip'),
            sparkWrapper: find('.sparkline-wrapper'),
            extraGrid: find('.extra-info-grid'),
            inlet: find('.pipe-inlet'),
            outlet: find('.pipe-outlet'),
            inletLabel: find('.pipe-inlet .pipe-label'),
            outletLabel: find('.pipe-outlet .pipe-label'),
            alarmBadges: byType('.alarm-overlay .alarm-'),
            scadaMarkers: byType('.scada-marker-'),
        };
    }

    _paint() {
        const { cfg, dom, widget } = this;
        const state = deriveState(cfg, this._alarms);
        const previousAlarms = this._alarms;
        this._alarms = state.alarms;
        this._state = state;

        const style = widget.style;
        const size = resolveSize(cfg);
        style.setProperty('--tank-width', size.width);
        style.setProperty('--tank-height', size.height);
        style.setProperty('--card-w', toCssSize(cfg.cardWidth));
        style.setProperty('--card-h', toCssSize(cfg.cardHeight));
        const padding = String(toCssSize(cfg.cardPadding)).trim().split(/\s+/);
        style.setProperty('--card-pad-y', padding[0]);
        style.setProperty('--card-pad-x', padding[1] || padding[0]);
        style.setProperty('--c-main', cfg.color);
        style.setProperty('--wave-duration', `${cfg.waveSpeed}s`);
        style.setProperty('--pulse-speed', `${cfg.pulseSpeed}s`);
        style.setProperty('--breath-speed', `${cfg.breathSpeed}s`);
        style.setProperty('--fill-pct', `${cfg.theme === 'industrial' ? state.percentage * 0.95 : state.percentage}%`);
        style.cursor = typeof cfg.onClick === 'function' || (this._listeners.click || []).length ? 'pointer' : '';

        const classes = widget.classList;
        classes.remove(...STATUS_CLASSES);
        classes.add(`theme-${cfg.theme}`);
        classes.toggle('has-card', cfg.showCard);
        classes.toggle('no-stairs', !cfg.showStairs);
        classes.toggle('is-dark-mode', cfg.darkMode === true);
        classes.toggle('is-flat-surface', !cfg.surface3D);
        classes.toggle('is-low-level', state.percentage < 20);
        classes.toggle('alarm-mode-bit', cfg.alarmMode === 'bit');
        classes.toggle('alarm-mode-value', cfg.alarmMode !== 'bit');
        classes.toggle('has-wave', state.wave);
        classes.toggle('is-filling', state.status === 'filling');
        classes.toggle('is-distribution', state.status === 'distribution');
        classes.toggle('is-oos', state.status === 'out-service');
        classes.toggle('is-restricted', state.status === 'restricted');
        classes.toggle('is-masked', state.status === 'restricted' || cfg.maskBody === true);
        classes.toggle('level-alarm', state.critical);

        dom.title.textContent = cfg.title;
        dom.product.textContent = cfg.product;
        dom.core.setAttribute('data-label-oos', cfg.labelOOS);
        dom.core.setAttribute('data-label-restricted', cfg.labelRestricted);
        dom.statusBadge.textContent = state.statusLabel;
        dom.arrowWrapper.innerHTML = state.status === 'filling' ? ARROW_UP : (state.status === 'distribution' ? ARROW_DOWN : '');

        setDisplay(dom.liquid, state.percentage > 0);
        setDisplay(dom.surface, state.percentage >= 5);

        const formattedValue = state.value.toLocaleString(cfg.locale);
        setDisplay(dom.pctDisplay, cfg.showPercentage);
        dom.pctDisplay.textContent = `${state.percentage.toFixed(1)}%`;
        setDisplay(dom.lvlDisplay, cfg.showLevelValue);
        dom.lvlDisplay.textContent = `${formattedValue} ${cfg.unit}`;
        if (dom.tooltip) dom.tooltip.innerHTML = tooltipMarkup(cfg, state, formattedValue);

        for (const type of ALARM_TYPES) {
            if (dom.alarmBadges[type]) dom.alarmBadges[type].classList.toggle('is-active', state.alarms[type]);
            if (dom.scadaMarkers[type]) dom.scadaMarkers[type].classList.toggle('is-active', state.alarms[type]);
        }
        const shouldSound = state.anyAlarm && state.status !== 'out-service' && cfg.alarmSound && !cfg.useExternalAlarm;
        if (shouldSound) this._sound.start(); else this._sound.stop();

        this._paintPipe(dom.inlet, dom.inletLabel, 'inlet', cfg.inletStatus, cfg.inletColor, cfg.inletLabel);
        this._paintPipe(dom.outlet, dom.outletLabel, 'outlet', cfg.outletStatus, cfg.outletColor, cfg.outletLabel);

        const hasHistory = cfg.history.length > 1;
        dom.sparkWrapper.innerHTML = hasHistory ? sparklineMarkup(cfg.history) : '';
        setDisplay(dom.sparkWrapper, hasHistory);
        const hasExtra = cfg.showExtraInfo && cfg.extraData.length > 0;
        dom.extraGrid.innerHTML = hasExtra ? extraInfoMarkup(cfg.extraData) : '';
        setDisplay(dom.extraGrid, hasExtra, 'grid');

        const alarmPayload = { id: cfg.id, ...state.alarms, value: state.value };
        this._emit('update', { id: cfg.id, value: state.value, percentage: state.percentage, status: state.status, alarms: { ...state.alarms } });
        if (state.anyAlarm) this._emit('alarm', alarmPayload);
        const changed = ALARM_TYPES.some((type) => (previousAlarms ? previousAlarms[type] : false) !== state.alarms[type]);
        if (changed) this._emit('alarmchange', { ...alarmPayload, active: state.anyAlarm });
        if (state.status === 'full') this._emit('full', { id: cfg.id, value: state.value });
        if (state.status === 'empty') this._emit('empty', { id: cfg.id, value: state.value });
    }

    _paintPipe(pipe, label, side, status, color, text) {
        if (!pipe) return;
        pipe.className = pipeClass(side, status);
        pipe.style.setProperty('--pipe-c', color || this.cfg.color);
        pipe.style.setProperty('--pipe-speed', `${this.cfg.pipeFlowSpeed}s`);
        if (label) label.textContent = text || '';
    }
}

TankGauge.defaults = DEFAULTS;
