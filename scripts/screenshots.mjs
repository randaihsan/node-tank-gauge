import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, rmSync } from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';
import path from 'node:path';
import os from 'node:os';
import sharp from 'sharp';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const outDir = path.join(root, 'docs', 'screenshots');
const shots = ['theme-industrial', 'theme-cylinder', 'theme-2d', 'industrial-dark', 'states', 'layout-options'];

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

mkdirSync(outDir, { recursive: true });
const profile = path.join(os.tmpdir(), `tank-gauge-shots-${process.pid}`);

for (const shot of shots) {
    const raw = path.join(os.tmpdir(), `tank-gauge-${shot}-${process.pid}.png`);
    const url = `${pathToFileURL(path.join(root, 'examples', 'shot.html'))}?shot=${shot}`;
    execFileSync(browser, [
        '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
        `--user-data-dir=${profile}`,
        '--force-device-scale-factor=2', '--window-size=1900,900',
        '--virtual-time-budget=2600', '--run-all-compositor-stages-before-draw',
        `--screenshot=${raw}`, url,
    ], { stdio: 'ignore' });
    const target = path.join(outDir, `${shot}.png`);
    const { data, info: rawInfo } = await sharp(raw).raw().toBuffer({ resolveWithObject: true });
    const background = { r: data[0], g: data[1], b: data[2], alpha: 1 };
    const cropped = await sharp(data, { raw: rawInfo }).trim({ background, threshold: 2 }).png().toBuffer();
    const info = await sharp(cropped)
        .extend({ top: 48, bottom: 48, left: 48, right: 48, background })
        .png({ compressionLevel: 9, palette: true, quality: 90 })
        .toFile(target);
    rmSync(raw, { force: true });
    console.log(`${shot.padEnd(18)} ${info.width}x${info.height} ${(info.size / 1024).toFixed(0)} KB`);
}
rmSync(profile, { recursive: true, force: true });
