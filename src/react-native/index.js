import { createElement, forwardRef, useCallback, useEffect, useImperativeHandle, useMemo, useRef, useState } from 'react';
import { WebView } from 'react-native-webview';
import { createGaugeHtml } from './html.js';

export { createGaugeHtml };

const EVENT_PROPS = {
    update: 'onUpdate',
    alarm: 'onAlarm',
    alarmchange: 'onAlarmChange',
    full: 'onFull',
    empty: 'onEmpty',
    click: 'onPress',
    error: 'onError',
};
const COMPONENT_PROPS = ['style', 'containerHeight', 'backgroundColor', 'padding', 'webViewProps', ...Object.values(EVENT_PROPS)];

function toConfig(props) {
    const config = { showTooltip: false };
    for (const key of Object.keys(props)) {
        if (!COMPONENT_PROPS.includes(key) && typeof props[key] !== 'function') config[key] = props[key];
    }
    return config;
}

export const TankGauge = forwardRef(function TankGauge(props, ref) {
    const { style, containerHeight, backgroundColor, padding, webViewProps } = props;
    const webViewRef = useRef(null);
    const readyRef = useRef(false);
    const propsRef = useRef(props);
    const [height, setHeight] = useState(containerHeight || 360);
    propsRef.current = props;

    const html = useMemo(() => createGaugeHtml({ backgroundColor, padding }), [backgroundColor, padding]);
    const signature = JSON.stringify(toConfig(props));

    const push = useCallback(() => {
        if (!readyRef.current || !webViewRef.current) return;
        const payload = JSON.stringify(toConfig(propsRef.current));
        webViewRef.current.injectJavaScript(`window.__tankGauge && window.__tankGauge.apply(${payload}); true;`);
    }, []);

    useEffect(() => { push(); }, [signature, push]);

    const handleMessage = useCallback((event) => {
        let message;
        try { message = JSON.parse(event.nativeEvent.data); } catch (error) { return; }
        if (!message || typeof message.type !== 'string') return;
        if (message.type === 'ready') {
            readyRef.current = true;
            push();
            return;
        }
        if (message.type === 'size') {
            if (!propsRef.current.containerHeight && message.payload && message.payload.height > 0) setHeight(message.payload.height);
            return;
        }
        const handler = propsRef.current[EVENT_PROPS[message.type]];
        if (typeof handler === 'function') handler(message.payload);
    }, [push]);

    const handleLoadStart = useCallback(() => { readyRef.current = false; }, []);

    useImperativeHandle(ref, () => ({
        update: (patch) => {
            if (readyRef.current && webViewRef.current) {
                webViewRef.current.injectJavaScript(`window.__tankGauge && window.__tankGauge.apply(${JSON.stringify(patch || {})}); true;`);
            }
        },
    }), []);

    return createElement(WebView, {
        originWhitelist: ['*'],
        scrollEnabled: false,
        bounces: false,
        overScrollMode: 'never',
        showsVerticalScrollIndicator: false,
        showsHorizontalScrollIndicator: false,
        javaScriptEnabled: true,
        mediaPlaybackRequiresUserAction: false,
        androidLayerType: 'hardware',
        ...webViewProps,
        ref: webViewRef,
        source: { html },
        onMessage: handleMessage,
        onLoadStart: handleLoadStart,
        style: [{ width: '100%', height: containerHeight || height, backgroundColor: 'transparent' }, style],
    });
});

export default TankGauge;
