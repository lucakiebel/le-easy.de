// Copies the v86 runtime from node_modules into public/v86/ so it is served
// (and ends up in the offline package) from the site itself.
// BIOS files and the Linux image are not part of the npm package, see site/README.md.
import { copyFileSync, existsSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const source = resolve(root, 'node_modules', 'v86', 'build');
const target = resolve(root, 'public', 'v86');

if (!existsSync(source)) {
  console.error('v86 is not installed. Run "npm install" first.');
  process.exit(1);
}
mkdirSync(target, { recursive: true });
for (const file of ['libv86.mjs', 'v86.wasm']) {
  copyFileSync(resolve(source, file), resolve(target, file));
}

const missing = ['seabios.bin', 'vgabios.bin', 'config.json'].filter((f) => !existsSync(resolve(target, f)));
if (missing.length) {
  console.warn(`v86 runtime copied. Still missing in public/v86/: ${missing.join(', ')} (the terminal shows a notice until they exist).`);
} else {
  console.log('v86 runtime copied.');
}
