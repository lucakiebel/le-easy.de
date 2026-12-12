#!/usr/bin/env node
/**
 * Generates per-unit PDFs from the built site (site/dist) with headless
 * Chrome via the DevTools protocol — no extra dependencies (Node >= 20
 * global fetch/WebSocket).
 *
 * For every unit in content/lernen/ two files land in site/dist/pdf/:
 *   <unit>.pdf            the plain student view (/plain/<unit>/)
 *   <unit>-loesungen.pdf  the plain solutions view (/plain/<unit>/loesungen/)
 *
 * Set SITE_URL (or PUBLIC_SITE_URL) to the public domain, e.g.
 * SITE_URL=https://le-easy.de — it is passed to the plain pages as
 * ?host=… so printed prep-script one-liners carry the real origin.
 *
 * Usage:  node scripts/make-pdfs.mjs [unit-slug ...]   (default: all units)
 * Chrome: $CHROME_BIN, agent-browser Chrome, system Chrome/Chromium.
 * The script serves site/dist itself on a local port, so run `make build`
 * beforehand.
 */
import { spawn } from 'node:child_process';
import { createReadStream, existsSync, mkdirSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { dirname, extname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const distDir = resolve(root, 'site/dist');
const outDir = resolve(distDir, 'pdf');
if (!existsSync(join(distDir, 'index.html'))) {
  console.error('site/dist not found — run `make build` first.');
  process.exit(1);
}

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.wasm': 'application/wasm',
  '.woff2': 'font/woff2',
  '.json': 'application/json',
  '.txt': 'text/plain; charset=utf-8',
  '.sh': 'text/plain; charset=utf-8',
  '.gz': 'application/gzip',
};

function startStaticServer() {
  const server = createServer((req, res) => {
    const urlPath = decodeURIComponent(new URL(req.url ?? '/', 'http://x').pathname);
    let filePath = resolve(distDir, `.${urlPath}`);
    if (!filePath.startsWith(distDir)) { res.writeHead(403).end(); return; }
    if (existsSync(filePath) && statSync(filePath).isDirectory()) filePath = join(filePath, 'index.html');
    if (!existsSync(filePath)) { res.writeHead(404).end('not found'); return; }
    res.writeHead(200, { 'content-type': MIME[extname(filePath)] ?? 'application/octet-stream' });
    createReadStream(filePath).pipe(res);
  });
  return new Promise((resolvePromise) => server.listen(0, '127.0.0.1', () => resolvePromise(server)));
}

function freePort() {
  return new Promise((done) => {
    const srv = createServer();
    srv.listen(0, '127.0.0.1', () => {
      const { port } = srv.address();
      srv.close(() => done(port));
    });
  });
}

function findChrome() {
  const candidates = [];
  if (process.env.CHROME_BIN) candidates.push(process.env.CHROME_BIN);
  const home = process.env.HOME ?? '';
  const agentBrowsers = join(home, '.agent-browser/browsers');
  if (existsSync(agentBrowsers)) {
    for (const entry of readdirSync(agentBrowsers)) {
      candidates.push(
        join(agentBrowsers, entry, 'chrome-mac-arm64/Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing'),
        join(agentBrowsers, entry, 'chrome-mac-arm64/chrome'),
        join(agentBrowsers, entry, 'chrome-linux64/chrome'),
      );
    }
  }
  candidates.push(
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/usr/bin/google-chrome',
    '/usr/bin/google-chrome-stable',
    '/usr/bin/chromium',
    '/usr/bin/chromium-browser',
  );
  const found = candidates.find((c) => existsSync(c));
  if (!found) {
    console.error('No Chrome/Chromium found. Set CHROME_BIN or install Chrome.');
    process.exit(1);
  }
  return found;
}

// --- minimal CDP client -----------------------------------------------------
class Cdp {
  constructor(ws) {
    this.ws = ws;
    this.nextId = 1;
    this.pending = new Map();
    this.eventWaiters = [];
    ws.addEventListener('message', (event) => {
      const msg = JSON.parse(event.data);
      if (msg.id && this.pending.has(msg.id)) {
        const { resolve, reject } = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        if (msg.error) reject(new Error(`${msg.error.message} (${msg.error.code})`));
        else resolve(msg.result);
      } else if (msg.method) {
        this.eventWaiters = this.eventWaiters.filter((w) => {
          if (w.method === msg.method) { w.resolve(msg.params); return false; }
          return true;
        });
      }
    });
  }
  send(method, params = {}, sessionId = undefined) {
    const id = this.nextId++;
    const payload = { id, method, params };
    if (sessionId) payload.sessionId = sessionId;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.ws.send(JSON.stringify(payload));
    });
  }
  waitFor(method, timeoutMs = 30_000) {
    return Promise.race([
      new Promise((resolve) => this.eventWaiters.push({ method, resolve })),
      new Promise((_, reject) => setTimeout(() => reject(new Error(`timeout waiting for ${method}`)), timeoutMs)),
    ]);
  }
}

async function printPage(cdp, sessionId, url) {
  const loaded = cdp.waitFor('Page.loadEventFired');
  await cdp.send('Page.navigate', { url }, sessionId);
  await loaded;
  // wait for webfonts/layout to settle (plain script also fills ?host= origin)
  await cdp.send('Runtime.evaluate', { expression: 'document.fonts.ready.then(() => 1)', awaitPromise: true }, sessionId);
  await new Promise((r) => setTimeout(r, 400));
  const { data } = await cdp.send('Page.printToPDF', {
    paperWidth: 8.27, paperHeight: 11.69,
    marginTop: 0.5, marginBottom: 0.5, marginLeft: 0.5, marginRight: 0.5,
    printBackground: true, displayHeaderFooter: false, preferCSSPageSize: false,
  }, sessionId);
  return Buffer.from(data, 'base64');
}

async function main() {
  const requested = process.argv.slice(2);
  const slugs = readdirSync(join(root, 'content/lernen'))
    .filter((f) => f.endsWith('.mdx'))
    .map((f) => f.replace(/\.mdx$/, ''))
    .filter((s) => requested.length === 0 || requested.includes(s))
    .sort();
  if (slugs.length === 0) { console.error('no matching units'); process.exit(1); }

  const chrome = findChrome();
  const staticServer = await startStaticServer();
  const sitePort = staticServer.address().port;
  const cdpPort = await freePort();
  const profileDir = join(tmpdir(), `le-easy-pdfs-${process.pid}`);
  const proc = spawn(chrome, [
    '--headless=new', '--disable-gpu', '--no-sandbox',
    `--remote-debugging-port=${cdpPort}`, `--user-data-dir=${profileDir}`,
    'about:blank',
  ], { stdio: ['ignore', 'ignore', 'pipe'] });

  let wsUrl;
  const deadline = Date.now() + 30_000;
  while (!wsUrl && Date.now() < deadline) {
    try {
      const res = await fetch(`http://127.0.0.1:${cdpPort}/json/version`);
      if (res.ok) wsUrl = (await res.json()).webSocketDebuggerUrl;
    } catch { /* not up yet */ }
    if (!wsUrl) await new Promise((r) => setTimeout(r, 300));
  }
  if (!wsUrl) { console.error('Chrome did not start'); proc.kill(); process.exit(1); }

  const ws = new WebSocket(wsUrl);
  await new Promise((res, rej) => { ws.addEventListener('open', res); ws.addEventListener('error', rej); });
  const cdp = new Cdp(ws);

  try {
    const { targetId } = await cdp.send('Target.createTarget', { url: 'about:blank' });
    const { sessionId } = await cdp.send('Target.attachToTarget', { targetId, flatten: true });
    await cdp.send('Page.enable', {}, sessionId);
    await cdp.send('Runtime.enable', {}, sessionId);

    mkdirSync(outDir, { recursive: true });
    const hostParam = (process.env.SITE_URL || process.env.PUBLIC_SITE_URL || '').replace(/\/+$/, '');
    const query = hostParam ? `?host=${encodeURIComponent(hostParam)}` : '';
    for (const slug of slugs) {
      for (const [suffix, route] of [['', 'plain'], ['-loesungen', 'plain-loesungen']]) {
        const path = route === 'plain' ? `/plain/${slug}/` : `/plain/${slug}/loesungen/`;
        const pdf = await printPage(cdp, sessionId, `http://127.0.0.1:${sitePort}${path}${query}`);
        const file = join(outDir, `${slug}${suffix}.pdf`);
        writeFileSync(file, pdf);
        console.log(`${slug}${suffix}.pdf  (${(pdf.length / 1024).toFixed(0)} KiB)`);
      }
    }
  } finally {
    ws.close();
    proc.kill('SIGTERM');
    staticServer.close();
  }
}

main().catch((err) => { console.error(err); process.exit(1); });
