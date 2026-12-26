import { readFileSync, writeFileSync } from 'node:fs';
const src = readFileSync(new URL('../_archive/node-tank-gauge.js', import.meta.url), 'utf8');
const names = ['roof', 'base', 'stairs'];
const re = /data:image\/png;base64,([A-Za-z0-9+/=]+)/g;
let m, i = 0;
while ((m = re.exec(src))) {
  const buf = Buffer.from(m[1], 'base64');
  writeFileSync(new URL(`../assets-src/${names[i]}.png`, import.meta.url), buf);
  console.log(names[i], buf.length, 'bytes', buf.readUInt32BE(16) + 'x' + buf.readUInt32BE(20));
  i++;
}
