import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';
import path from 'node:path';
import os from 'node:os';
import { build } from 'esbuild';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const candidates = [
    process.env.CHROME_PATH,
    'C:/Program Files/Google/Chrome/Application/chrome.exe',
    'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
    'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/usr/bin/google-chrome',
    '/usr/bin/chromium',
].filter(Boolean);
const browser = candidates.find((candidate) => existsSync(candidate));
if (!browser) throw new Error('No Chrome or Edge found. Set CHROME_PATH to a Chromium based browser.');

const work = path.join(os.tmpdir(), `tank-gauge-test-${process.pid}`);
mkdirSync(work, { recursive: true });
await build({
    entryPoints: [path.join(root, 'test', 'browser', 'entry.js')],
    outfile: path.join(work, 'bundle.js'),
    bundle: true,
    format: 'iife',
    logLevel: 'warning',
    define: { 'process.env.NODE_ENV': '"development"', __VUE_OPTIONS_API__: 'true', __VUE_PROD_DEVTOOLS__: 'false', __VUE_PROD_HYDRATION_MISMATCH_DETAILS__: 'false' },
    alias: { 'react-native-webview': path.join(root, 'test', 'browser', 'webview-stub.js') },
});
writeFileSync(path.join(work, 'index.html'), '<!DOCTYPE html><html><head><meta charset="utf-8"></head><body><script src="bundle.js"></script></body></html>');

const dom = execFileSync(browser, [
    '--headless=new', '--disable-gpu', '--no-first-run', `--user-data-dir=${path.join(work, 'profile')}`,
    '--virtual-time-budget=6000', '--dump-dom', String(pathToFileURL(path.join(work, 'index.html'))),
], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 64 * 1024 * 1024 });
rmSync(work, { recursive: true, force: true });

const match = dom.match(/<pre id="result">([\s\S]*?)<\/pre>/);
if (!match) throw new Error('The test page did not report a result.');
const report = match[1].replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&');
console.log(report);
if (!/ALL PASSED/.test(report)) process.exit(1);
