import GAUGE_BUNDLE from 'virtual:tank-gauge-bundle';

const BRIDGE = `(function () {
  var gauge = null;
  var lastHeight = 0;
  function post(type, payload) {
    if (window.ReactNativeWebView) window.ReactNativeWebView.postMessage(JSON.stringify({ type: type, payload: payload }));
  }
  function reportSize() {
    var height = Math.ceil(document.getElementById('root').getBoundingClientRect().height);
    if (height !== lastHeight) { lastHeight = height; post('size', { height: height }); }
  }
  window.__tankGauge = {
    apply: function (config) {
      try {
        if (!gauge) {
          gauge = new TankGauge('root', config);
          ['update', 'alarm', 'alarmchange', 'full', 'empty'].forEach(function (name) {
            gauge.on(name, function (payload) { post(name, payload); });
          });
          gauge.on('click', function (payload) { post('click', { id: payload.id }); });
          if (window.ResizeObserver) new ResizeObserver(reportSize).observe(document.getElementById('root'));
          var state = gauge.getState();
          var first = { id: gauge.cfg.id, value: state.value, hh: state.alarms.hh, h: state.alarms.h, l: state.alarms.l, ll: state.alarms.ll };
          post('update', { id: gauge.cfg.id, value: state.value, percentage: state.percentage, status: state.status, alarms: state.alarms });
          if (state.anyAlarm) { first.active = true; post('alarmchange', first); }
        } else {
          gauge.update(config);
        }
        setTimeout(reportSize, 0);
      } catch (error) {
        post('error', { message: String(error && error.message || error) });
      }
    }
  };
  post('ready', null);
})();`;

export function createGaugeHtml(options = {}) {
    const background = options.backgroundColor || 'transparent';
    const padding = Number.isFinite(options.padding) ? options.padding : 8;
    return `<!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no"><style>html,body{margin:0;padding:0;background:${background};overflow:hidden;-webkit-text-size-adjust:100%;-webkit-tap-highlight-color:transparent}#root{display:flex;justify-content:center;box-sizing:border-box;padding:${padding}px;width:100%}</style></head><body><div id="root"></div><script>${GAUGE_BUNDLE}</script><script>${BRIDGE}</script></body></html>`;
}
