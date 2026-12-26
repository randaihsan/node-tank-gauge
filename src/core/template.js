const ESCAPES = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };

export function escapeHtml(value) {
    return String(value ?? '').replace(/[&<>"']/g, (char) => ESCAPES[char]);
}

export const ARROW_UP = '<svg class="status-arrow-svg svg-up" viewBox="0 0 24 24" fill="none" stroke="#22c55e" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20V4M5 11l7-7 7 7"/></svg>';
export const ARROW_DOWN = '<svg class="status-arrow-svg svg-down" viewBox="0 0 24 24" fill="none" stroke="#f97316" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"><path d="M12 4v16M19 13l-7 7-7-7"/></svg>';

const ALARM_MARKERS = [
    { type: 'hh', key: 'hhAlarmValue', color: '#ef4444' },
    { type: 'h', key: 'hAlarmValue', color: '#f59e0b' },
    { type: 'l', key: 'lAlarmValue', color: '#f59e0b' },
    { type: 'll', key: 'llAlarmValue', color: '#ef4444' },
];

function tickLabel(cfg, index) {
    const isMajor = index === cfg.rulerTicks || index === 0 || index === Math.round(cfg.rulerTicks / 2);
    if (!isMajor) return { isMajor, text: '' };
    const raw = (cfg.maxCapacity / cfg.rulerTicks) * index;
    return { isMajor, text: index === 0 ? '0' : String(Number(raw.toFixed(2))) };
}

function alarmMarker(cfg, { type, key, color }) {
    const limit = cfg[key];
    if (limit === null || limit === undefined) return '';
    const pct = Math.max(0, Math.min(100, (limit / cfg.maxCapacity) * 100));
    const onLeft = cfg.rulerPosition === 'left';
    const position = onLeft ? 'right: 0;' : 'left: 0; transform: translateY(50%) scaleX(-1);';
    const labelClass = onLeft ? 'pos-right' : 'pos-left';
    return `<div class="scada-marker scada-marker-${type}" style="bottom: ${pct}%; ${position} border-right-color: ${color};"><span class="scada-marker-label ${labelClass}">${type.toUpperCase()}</span></div>`;
}

function outerRuler(cfg, order) {
    const reverse = cfg.rulerPosition === 'right' ? 'reverse' : '';
    const align = cfg.rulerPosition === 'left' ? 'right' : 'left';
    let html = `<div class="ruler-container" style="order: ${order};">`;
    for (let i = cfg.rulerTicks; i >= 0; i--) {
        const { isMajor, text } = tickLabel(cfg, i);
        html += `<div class="ruler-tick ${isMajor ? 'major' : ''} ${reverse}"><div class="ruler-label" style="text-align: ${align}">${text}</div><div class="ruler-line"></div></div>`;
    }
    html += ALARM_MARKERS.map((marker) => alarmMarker(cfg, marker)).join('');
    return `${html}</div>`;
}

function innerRuler(cfg) {
    let html = '<div class="inner-ruler-container pos-left">';
    for (let i = cfg.rulerTicks; i >= 0; i--) {
        const { isMajor, text } = tickLabel(cfg, i);
        html += `<div class="inner-ruler-tick ${isMajor ? 'major' : ''}"><div class="inner-ruler-line"></div><div class="inner-ruler-label">${text}</div></div>`;
    }
    return `${html}</div>`;
}

export function buildMarkup(cfg) {
    let arrowOrder = 1;
    let tankOrder = 2;
    let rulerOrder = 3;
    if (cfg.rulerPosition === 'left') { rulerOrder = 1; arrowOrder = 3; }
    else if (cfg.rulerPosition === 'inside') { tankOrder = 1; arrowOrder = 2; }

    const inside = cfg.rulerPosition === 'inside';
    const badges = '<div class="status-badge"></div><div class="alarm-overlay"><div class="alarm-badge alarm-hh">HH</div><div class="alarm-badge alarm-h">H</div><div class="alarm-badge alarm-l">L</div><div class="alarm-badge alarm-ll">LL</div></div>';
    const pipes =
        (cfg.showInlet ? '<div class="pipe pipe-inlet"><div class="pipe-label"></div><div class="pipe-flow"></div></div>' : '') +
        (cfg.showOutlet ? '<div class="pipe pipe-outlet"><div class="pipe-label"></div><div class="pipe-flow"></div></div>' : '');

    return `${cfg.showCard ? badges : ''}
<div class="tank-header"><div class="tank-title"></div><div class="tank-product"></div></div>
<div class="tank-core-wrapper">
    <div class="arrow-container" style="order: ${arrowOrder};"><div class="arrow-wrapper"></div></div>
    <div class="tank-body-container" style="order: ${tankOrder};">
        ${cfg.showCard ? '' : badges}
        <div class="tank-body">
            ${pipes}
            <div class="tank-foundation"></div>
            <div class="liquid-mask"><div class="liquid"></div></div>
            <div class="liquid-surface"></div>
            ${inside ? innerRuler(cfg) : ''}
            <div class="level-value-display val-pos-mid pct-display"></div>
        </div>
        ${cfg.showTooltip ? '<div class="tank-tooltip"></div>' : ''}
    </div>
    ${inside ? '' : outerRuler(cfg, rulerOrder)}
</div>
<div class="level-value-display val-pos-bottom lvl-display"></div>
<div class="extra-info-container">
    <div class="sparkline-wrapper"></div>
    <div class="extra-info-grid"></div>
</div>`;
}

export function sparklineMarkup(history) {
    const max = Math.max(...history);
    const min = Math.min(...history);
    const range = (max - min) || 1;
    const points = history.map((value, index) => {
        const x = (index / (history.length - 1)) * 100;
        const y = 100 - (((value - min) / range) * 80 + 10);
        return `${x.toFixed(2)},${y.toFixed(2)}`;
    }).join(' ');
    return `<svg class="sparkline-svg" viewBox="0 0 100 100" preserveAspectRatio="none"><polyline points="${points}"/></svg>`;
}

export function extraInfoMarkup(items) {
    return items.map((item) => `<div class="extra-info-box"><div class="extra-info-label">${escapeHtml(item.label)}</div><div class="extra-info-val">${escapeHtml(item.value)}</div></div>`).join('');
}

export function tooltipMarkup(cfg, state, formattedValue) {
    const row = (label, value) => `<div class="tooltip-row"><span>${escapeHtml(label)}</span> <strong>${escapeHtml(value)}</strong></div>`;
    return `<div class="tooltip-title">${escapeHtml(cfg.product)}</div>` +
        row(cfg.tooltipVol, `${formattedValue} ${cfg.unit}`) +
        row(cfg.tooltipLvl, `${state.percentage.toFixed(1)}%`) +
        row(cfg.tooltipSts, state.statusLabel);
}
