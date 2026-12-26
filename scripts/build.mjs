import { mkdirSync, readFileSync, rmSync, writeFileSync, statSync, readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { build, transform } from 'esbuild';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const dist = path.join(root, 'dist');
const pkg = JSON.parse(readFileSync(path.join(root, 'package.json'), 'utf8'));
const banner = `/*! ${pkg.name} v${pkg.version} | ${pkg.license} License | ${pkg.homepage} */`;

rmSync(dist, { recursive: true, force: true });
mkdirSync(dist, { recursive: true });

const cssText = {
    name: 'css-text',
    setup(api) {
        api.onLoad({ filter: /\.css$/ }, async (args) => {
            const { code } = await transform(readFileSync(args.path, 'utf8'), { loader: 'css', minify: true });
            return { contents: code.trim(), loader: 'text' };
        });
    },
};

const sharedCore = (extension) => ({
    name: 'shared-core',
    setup(api) {
        api.onResolve({ filter: /^\.\.\/index\.js$/ }, () => ({ path: `./index.${extension}`, external: true }));
    },
});

const embeddedBundle = (source) => ({
    name: 'embedded-bundle',
    setup(api) {
        api.onResolve({ filter: /^virtual:tank-gauge-bundle$/ }, (args) => ({ path: args.path, namespace: 'embedded' }));
        api.onLoad({ filter: /.*/, namespace: 'embedded' }, () => ({ contents: source.replace(/<\/script/gi, '<\\/script'), loader: 'text' }));
    },
});

const common = { bundle: true, target: 'es2019', legalComments: 'none', banner: { js: banner }, logLevel: 'warning' };
const src = (file) => path.join(root, 'src', file);
const out = (file) => path.join(dist, file);

await build({ ...common, entryPoints: [src('index.js')], outfile: out('index.js'), format: 'esm', plugins: [cssText] });
await build({ ...common, entryPoints: [src('index.js')], outfile: out('index.cjs'), format: 'cjs', plugins: [cssText] });
await build({
    ...common,
    entryPoints: [src('index.js')],
    outfile: out('tank-gauge.min.js'),
    format: 'iife',
    globalName: '__tankGauge',
    minify: true,
    plugins: [cssText],
    footer: { js: 'var TankGauge=Object.assign(__tankGauge.TankGauge,__tankGauge);var ProTankMeter=TankGauge;if(typeof window!=="undefined"){window.TankGauge=TankGauge;window.ProTankMeter=TankGauge;}' },
});

for (const [format, extension] of [['esm', 'js'], ['cjs', 'cjs']]) {
    await build({
        ...common,
        entryPoints: [src('react/index.js')],
        outfile: out(`react.${extension}`),
        format,
        external: ['react'],
        plugins: [sharedCore(extension)],
    });
}

for (const [format, extension] of [['esm', 'js'], ['cjs', 'cjs']]) {
    await build({
        ...common,
        entryPoints: [src('vue/index.js')],
        outfile: out(`vue.${extension}`),
        format,
        external: ['vue'],
        plugins: [sharedCore(extension)],
    });
}

for (const name of ['svelte', 'element']) {
    for (const [format, extension] of [['esm', 'js'], ['cjs', 'cjs']]) {
        await build({
            ...common,
            entryPoints: [src(`${name}/index.js`)],
            outfile: out(`${name}.${extension}`),
            format,
            plugins: [sharedCore(extension)],
        });
    }
}
await build({
    ...common,
    entryPoints: [src('element/index.js')],
    outfile: out('tank-gauge-element.min.js'),
    format: 'iife',
    minify: true,
    plugins: [cssText],
});

const browserBundle = readFileSync(out('tank-gauge.min.js'), 'utf8');
for (const [format, extension] of [['esm', 'js'], ['cjs', 'cjs']]) {
    await build({
        ...common,
        entryPoints: [src('react-native/index.js')],
        outfile: out(`react-native.${extension}`),
        format,
        external: ['react', 'react-native', 'react-native-webview'],
        plugins: [embeddedBundle(browserBundle)],
    });
}

const { TANK_GAUGE_CSS } = await import(`file://${out('index.js').replace(/\\/g, '/')}`);
writeFileSync(out('tank-gauge.css'), `${banner}\n${TANK_GAUGE_CSS}\n`);

for (const file of readdirSync(dist).sort()) {
    console.log(`${file.padEnd(22)} ${(statSync(out(file)).size / 1024).toFixed(1).padStart(7)} KB`);
}
