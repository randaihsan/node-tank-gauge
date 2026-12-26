import baseCss from './base.css';
import theme2dCss from './theme-2d.css';
import themeCylinderCss from './theme-cylinder.css';
import themeIndustrialCss from './theme-industrial.css';
import statesCss from './states.css';
import { ROOF_IMAGE, BASE_IMAGE, STAIRS_IMAGE } from '../assets/images.js';

export const STYLE_ELEMENT_ID = 'node-tank-gauge-styles';

const artworkCss = `.tank-widget-container{--tank-img-roof:url('${ROOF_IMAGE}');--tank-img-base:url('${BASE_IMAGE}');--tank-img-stairs:url('${STAIRS_IMAGE}')}`;

export const TANK_GAUGE_CSS = [baseCss, theme2dCss, themeCylinderCss, themeIndustrialCss, statesCss, artworkCss].join('\n');

export function injectStyles(root) {
    if (typeof document === 'undefined') return;
    const scope = root && root.nodeType === 11 ? root : document;
    if (scope.querySelector(`#${STYLE_ELEMENT_ID}`)) return;
    const style = document.createElement('style');
    style.id = STYLE_ELEMENT_ID;
    style.textContent = TANK_GAUGE_CSS;
    (scope === document ? document.head : scope).appendChild(style);
}
