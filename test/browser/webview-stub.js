import { createElement, forwardRef, useEffect, useImperativeHandle, useRef } from 'react';

export const WebView = forwardRef(function WebView({ source, onMessage, onLoadStart, style }, ref) {
    const frameRef = useRef(null);
    const handlerRef = useRef(onMessage);
    handlerRef.current = onMessage;

    useEffect(() => {
        const frame = frameRef.current;
        if (onLoadStart) onLoadStart();
        const doc = frame.contentDocument;
        frame.contentWindow.ReactNativeWebView = {
            postMessage: (data) => handlerRef.current({ nativeEvent: { data } }),
        };
        doc.open();
        doc.write(source.html);
        doc.close();
    }, [source.html]);

    useImperativeHandle(ref, () => ({
        injectJavaScript: (code) => frameRef.current.contentWindow.eval(code),
    }), []);

    const flat = Object.assign({}, ...[].concat(style).filter(Boolean));
    return createElement('iframe', { ref: frameRef, 'data-height': flat.height, style: { width: 360, height: flat.height, border: 0 } });
});
