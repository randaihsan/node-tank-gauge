import { TankGauge as TankGaugeCore, DEFAULTS } from '../index.js';

const EVENTS = ['update', 'alarm', 'alarmchange', 'full', 'empty'];
const KEYS = Object.keys(DEFAULTS).filter((key) => key !== 'onClick');
const TEXT_KEYS = new Set(['id', 'title', 'product', 'unit', 'locale', 'color', 'inletColor', 'outletColor', 'inletLabel', 'outletLabel']);
const LIST_KEYS = new Set(['extraData', 'history']);
const toAttribute = (key) => key.replace(/[A-Z]+/g, (match) => `-${match.toLowerCase()}`);
const ATTRIBUTES = new Map(KEYS.map((key) => [toAttribute(key), key]));
const Base = typeof HTMLElement === 'undefined' ? class {} : HTMLElement;

function parse(key, text) {
    if (text === null) return undefined;
    if (typeof DEFAULTS[key] === 'boolean') return text !== 'false';
    if (LIST_KEYS.has(key)) {
        try { return JSON.parse(text); } catch (error) { return undefined; }
    }
    if (TEXT_KEYS.has(key) || typeof DEFAULTS[key] === 'string' && !/^card/.test(key)) return text;
    return /^-?\d+(\.\d+)?$/.test(text.trim()) ? Number(text) : text;
}

export class TankGaugeElement extends Base {
    static get observedAttributes() {
        return [...ATTRIBUTES.keys()];
    }

    constructor() {
        super();
        this._config = {};
        this._gauge = null;
        this._queued = false;
    }

    get instance() {
        return this._gauge;
    }

    connectedCallback() {
        if (!this.style.display) this.style.display = 'block';
        for (const key of KEYS) {
            if (key !== 'id' && Object.prototype.hasOwnProperty.call(this, key)) {
                const value = this[key];
                delete this[key];
                this[key] = value;
            }
        }
        this._schedule();
    }

    disconnectedCallback() {
        if (this._gauge) this._gauge.destroy();
        this._gauge = null;
    }

    attributeChangedCallback(name, previous, next) {
        const key = ATTRIBUTES.get(name);
        if (!key || previous === next) return;
        this._config[key] = parse(key, next);
        this._schedule();
    }

    update(patch) {
        Object.assign(this._config, patch);
        this._schedule();
    }

    getState() {
        return this._gauge ? this._gauge.getState() : null;
    }

    setAlarmSound(enabled) {
        this._config.alarmSound = enabled;
        if (this._gauge) this._gauge.setAlarmSound(enabled);
    }

    _schedule() {
        if (this._queued) return;
        this._queued = true;
        Promise.resolve().then(() => {
            this._queued = false;
            this._apply();
        });
    }

    _apply() {
        if (!this.isConnected) return;
        const config = {};
        for (const key of Object.keys(this._config)) {
            if (this._config[key] !== undefined) config[key] = this._config[key];
        }
        try {
            if (this._gauge) {
                this._gauge.update(config);
                return;
            }
            if (!(Number(config.maxCapacity) > 0)) return;
            const gauge = new TankGaugeCore(this, config);
            for (const name of EVENTS) {
                gauge.on(name, (detail) => this.dispatchEvent(new CustomEvent(name, { detail, bubbles: true, composed: true })));
            }
            this._gauge = gauge;
            const state = gauge.getState();
            this.dispatchEvent(new CustomEvent('update', {
                bubbles: true,
                composed: true,
                detail: { id: gauge.cfg.id, value: state.value, percentage: state.percentage, status: state.status, alarms: state.alarms },
            }));
        } catch (error) {
            this.dispatchEvent(new CustomEvent('gaugeerror', { detail: { message: String(error && error.message || error) } }));
        }
    }
}

for (const key of KEYS) {
    if (key === 'id') continue;
    Object.defineProperty(TankGaugeElement.prototype, key, {
        configurable: true,
        get() {
            return this._config[key];
        },
        set(value) {
            this._config[key] = value;
            this._schedule();
        },
    });
}

export function defineTankGaugeElement(tagName = 'tank-gauge') {
    if (typeof customElements === 'undefined') return null;
    if (!customElements.get(tagName)) {
        customElements.define(tagName, tagName === 'tank-gauge' ? TankGaugeElement : class extends TankGaugeElement {});
    }
    return customElements.get(tagName);
}

defineTankGaugeElement();

export default TankGaugeElement;
