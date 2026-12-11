// Boots the built image headless in Node (v86) and runs a few commands over the serial console.
// Usage: node image/test-boot.mjs [directory-with-image-files]
// Needs `npm install` in site/ and seabios.bin / vgabios.bin next to the image files.
import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const dir = resolve(process.argv[2] ?? resolve(here, '../site/public/v86'));
const { V86 } = await import(resolve(here, '../site/node_modules/v86/build/libv86.mjs'));
const config = JSON.parse(readFileSync(resolve(dir, 'config.json'), 'utf8'));

const emulator = new V86({
  wasm_path: resolve(here, '../site/node_modules/v86/build/v86.wasm'),
  memory_size: config.memoryMb * 1024 * 1024,
  vga_memory_size: 2 * 1024 * 1024,
  bios: { url: resolve(dir, config.bios) },
  vga_bios: { url: resolve(dir, config.vgaBios) },
  bzimage: { url: resolve(dir, config.bzimage) },
  initrd: { url: resolve(dir, config.initrd) },
  cmdline: config.cmdline,
  autostart: true,
  net_device: config.network && { type: config.network.type, relay_url: config.network.relayUrl },
  disable_keyboard: true,
  disable_mouse: true,
});

const ready = new RegExp(config.readyPattern);
let output = '';
let mark = 0;
emulator.add_listener('serial0-output-byte', (byte) => {
  output += String.fromCharCode(byte);
});

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function waitFor(pattern, timeoutMs, label) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    if (pattern.test(output.slice(mark))) return true;
    await sleep(200);
  }
  console.log(`TIMEOUT waiting for ${label}. Last output:\n${output.slice(-600)}`);
  return false;
}

const bootStart = Date.now();
if (!(await waitFor(ready, 240_000, 'shell prompt'))) {
  await emulator.destroy();
  process.exit(1);
}
console.log(`booted in ${((Date.now() - bootStart) / 1000).toFixed(1)} s`);

const checks = [
  ['whoami', /lerner/],
  ['id -u', /^1000/m],
  ['sudo id -u', /^0/m],
  ['ls --version | head -1', /GNU coreutils/],
  ['useradd --help | head -1', /Usage: useradd/],
  ['ip -br addr', /lo\s+(UNKNOWN|UP)/],
  ['ss -V', /iproute2/],
  ['ping -V', /iputils/],
  ['man -w ls', /ls\.1/],
  ['vim --version | head -1', /VIM/],
  ['find / -maxdepth 1 -printf "%f\\n" | sort | head -3', /\w/],
  ['echo $BASH_VERSION', /^5/m],
  // the file system must be fully unpacked and have room for learners to work
  ['sudo dmesg | grep -c "unpacking failed"', /^0/m],
  ['df -m / | tail -1', /\s([5-9]\d|\d{3,})\s+\d+%/],
  ['dd if=/dev/zero of=$HOME/big bs=1M count=40 2>&1 | tail -1; test -s $HOME/big && echo WROTE; rm -f $HOME/big', /WROTE/],
  ['echo hallo > $HOME/t.txt && cat $HOME/t.txt', /^hallo/m],
  // network: card, lease, route, DNS and the virtual gateway
  ['lsmod | grep -c "^ne2k_pci"', /^1/m],
  ['ip -br -4 addr show eth0', /eth0\s+(UP|UNKNOWN)\s+192\.168\.86\.\d+\/24/],
  ['ip route | grep default', /default via 192\.168\.86\.1/],
  ['cat /etc/resolv.conf', /nameserver 192\.168\.86\.1/],
  ['ping -c 2 192.168.86.1 | tail -2', /2 (packets )?received/],
  // commands the pilot units rely on (content/lernen/*.mdx)
  ['grep PRETTY_NAME /etc/os-release', /Alpine Linux/],
  ['cd /tmp && mkdir -p Schule/Fach{1,2,3}/{Dokumente,Hausaufgaben} && ls Schule | tr "\\n" " "; rm -rf /tmp/Schule; cd', /Fach1 Fach2 Fach3/],
  ['sudo ip link add dummy0 type dummy && echo ADDED', /ADDED/],
  ['sudo ip addr add 192.168.10.21/24 dev dummy0 && sudo ip link set dummy0 up && ip route get 192.168.10.21', /^local 192\.168\.10\.21/m],
  ['sudo ip link del dummy0 && ip route get 192.168.10.21', /via 192\.168\.86\.1/],
  [
    'printf "iface dummy1 inet static\\n  link-type dummy\\n  address 192.168.10.21\\n  netmask 255.255.255.0\\n" | sudo tee /etc/network/interfaces >/dev/null && sudo ifup dummy1 && ip -br addr show dummy1',
    /dummy1\s+\S+\s+192\.168\.10\.21\/24/,
  ],
  ['sudo ifdown dummy1 && sudo rm /etc/network/interfaces && ip route | grep -c default', /^1/m],
];
// the address comes from DHCP shortly after boot
mark = output.length;
emulator.serial0_send('for i in $(seq 1 60); do ip -4 addr show eth0 | grep -q inet && break; sleep 1; done; echo NETDONE\n');
await waitFor(/NETDONE/, 90_000, 'DHCP lease');
await waitFor(ready, 5_000, 'prompt');
let failed = 0;
for (const [command, expected] of checks) {
  mark = output.length;
  emulator.serial0_send(`${command}\n`);
  await sleep(300);
  const ok = await waitFor(ready, 60_000, command);
  const answer = output.slice(mark);
  const pass = ok && expected.test(answer);
  if (!pass) failed++;
  console.log(`${pass ? 'PASS' : 'FAIL'}  ${command}${pass ? '' : `\n      got: ${JSON.stringify(answer.slice(0, 300))}`}`);
}
await emulator.destroy();
console.log(failed ? `${failed} check(s) failed` : 'all checks passed');
process.exit(failed ? 1 : 0);
