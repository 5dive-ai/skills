#!/usr/bin/env node
// Offline test for vapi-live.mjs: a fake Vapi (HTTP + a tiny WebSocket feed)
// on 127.0.0.1 and a fake chat sender, so no call is placed and nothing is
// sent to anyone. Run: node phone-assistant/scripts/vapi-live_test.mjs
import http from 'node:http';
import { createHash } from 'node:crypto';
import { spawnSync, spawn } from 'node:child_process';
import { mkdtempSync, writeFileSync, readFileSync, chmodSync, existsSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const SCRIPT = join(here, 'vapi-live.mjs');
const T = mkdtempSync(join(tmpdir(), 'vapi-live-'));
let pass = 0, fail = 0;
const ok = (c, name, extra = '') => { if (c) { pass++; console.log(`ok   - ${name}`); } else { fail++; console.log(`FAIL - ${name}\n   ${extra}`); } };

// --- the fake Vapi -------------------------------------------------------
const state = { status: 'in-progress', endedReason: null, gets: 0, controls: [], controlCode: 200, script: [] };
let base = '';
const server = http.createServer((req, res) => {
  let body = '';
  req.on('data', (d) => { body += d; });
  req.on('end', () => {
    if (req.method === 'GET' && req.url.startsWith('/call/')) {
      state.gets++;
      if (req.headers.authorization !== 'Bearer test-key') { res.writeHead(401); return res.end('{}'); }
      const status = typeof state.status === 'function' ? state.status() : state.status;
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ id: 'c1', status, endedReason: status === 'ended' ? (state.endedReason || 'customer-ended-call') : null,
        monitor: { listenUrl: `${base.replace('http', 'ws')}/listen`, controlUrl: `${base}/control` } }));
    }
    if (req.method === 'POST' && req.url === '/control') {
      state.controls.push(JSON.parse(body));
      res.writeHead(state.controlCode); return res.end(state.controlCode === 200 ? '{"ok":true}' : '{"message":"bad destination"}');
    }
    res.writeHead(404); res.end('{}');
  });
});
// Text frames only, server to client (unmasked), then a close frame.
const frame = (text) => {
  const b = Buffer.from(text);
  const head = b.length < 126 ? Buffer.from([0x81, b.length]) : Buffer.from([0x81, 126, b.length >> 8, b.length & 255]);
  return Buffer.concat([head, b]);
};
server.on('upgrade', (req, sock) => {
  const accept = createHash('sha1').update(req.headers['sec-websocket-key'] + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest('base64');
  sock.write(`HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ${accept}\r\n\r\n`);
  sock.on('error', () => {});
  let t = 0;
  for (const step of state.script) {
    t += step.after || 0;
    setTimeout(() => {
      if (step.end) { state.status = 'ended'; sock.end(Buffer.from([0x88, 0])); return; }
      if (step.binary) { sock.write(Buffer.concat([Buffer.from([0x82, 4]), Buffer.alloc(4)])); return; }
      sock.write(frame(JSON.stringify(step.msg)));
    }, t);
  }
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
base = `http://127.0.0.1:${server.address().port}`;

// A fake `5dive`: each `agent send` appends one chat message to a file.
const chat = join(T, 'chat.txt');
const fake = join(T, 'fake5dive');
writeFileSync(fake, `#!/usr/bin/env bash\n{ printf '=== %s\\n' "$*"; cat; printf '\\n'; } >> "${chat}"\n`);
chmodSync(fake, 0o755);
const env = { ...process.env, VAPI_API_URL: base, VAPI_API_KEY: 'test-key', LIVE_CALL_SEND: fake };
const run = (args, extra = {}) => new Promise((res) => {
  const p = spawn(process.execPath, [SCRIPT, ...args], { env: { ...env, ...extra } });
  let out = '', err = '';
  p.stdout.on('data', (d) => { out += d; }); p.stderr.on('data', (d) => { err += d; });
  p.on('close', (code) => res({ code, out, err }));
});

// 1. watch: the call, one chat message per exchange, until it ends.
const tr = (role, transcript, kind = 'final') => ({ msg: { type: 'transcript', role, transcriptType: kind, transcript } });
state.status = 'in-progress';
state.script = [
  { msg: { type: 'start', encoding: 'linear16', sampleRate: 16000, channels: 2 } },
  { binary: true },
  { after: 50, ...tr('user', 'Hello, Harbor', 'partial') },
  { after: 50, ...tr('user', 'Hello, Harbor Bike Repair.') },
  { after: 50, ...tr('user', 'How can I help?') },
  { after: 50, ...tr('assistant', 'Hi, I am calling for Sam.') },
  { after: 50, ...tr('assistant', 'Can I book a tune-up?') },
  { after: 3800, ...tr('user', 'Thursday at ten, 85 dollars.') },
  { after: 50, ...tr('assistant', 'That is over the budget.') },
  { after: 300, end: true },
];
const w = await run(['watch', 'c1', '--they=Shop', '--me=Agent']);
const got = existsSync(chat) ? readFileSync(chat, 'utf8') : '';
const msgs = got.split('=== ').filter(Boolean);
ok(w.code === 0, 'watch exits 0 when the call ends', w.err);
ok(msgs.length === 2, 'watch sends one chat message per exchange (2 here)', got);
ok(msgs.every((m) => m.startsWith('agent send owner --message-file=-')), 'watch sends to the owner through 5dive agent send', got);
ok((msgs[0] || '').includes('Shop: Hello, Harbor Bike Repair. How can I help?\nAgent: Hi, I am calling for Sam. Can I book a tune-up?'),
  'lines from the same side are joined, partial lines are skipped', msgs[0]);
ok((msgs[1] || '').includes('Shop: Thursday at ten, 85 dollars.\nAgent: That is over the budget.'), 'the last exchange is sent when the call ends', msgs[1]);
ok(/ended/.test(w.out), 'watch prints how the call ended', w.out);

// 2. note on a running call.
state.status = 'in-progress'; state.controls = [];
const n = await run(['note', 'c1', '--from=Sam', 'max', '$5', 'please']);
const c = state.controls[0] || {};
ok(n.code === 0 && /^DELIVERED/.test(n.out), 'note on a running call prints DELIVERED', n.out + n.err);
ok(c.type === 'add-message' && c.message && c.message.role === 'user' && c.triggerResponseEnabled === false, 'note is an add-message user turn that does not interrupt', JSON.stringify(c));
ok(c.message && c.message.content.includes('max $5 please') && c.message.content.includes('Sam') && c.message.content.includes('cannot hear it'),
  'note carries the owner words, their name and that the other side did not say it', c.message && c.message.content);

// 3. note after the call: never sent, said plainly.
state.status = 'ended'; state.controls = [];
const late = await run(['note', 'c1', 'too late']);
ok(late.code === 3 && /NOT DELIVERED: the call already ended/.test(late.err) && state.controls.length === 0, 'note after the call: exit 3, NOT DELIVERED, nothing sent', late.err);

// 4. Vapi refuses a control: exit 4 with its reason.
state.status = 'in-progress'; state.controlCode = 400; state.controls = [];
const ref = await run(['note', 'c1', 'x']);
ok(ref.code === 4 && /NOT DELIVERED: Vapi refused the note \(HTTP 400\): .*bad destination/.test(ref.err), 'a refused note: exit 4 with Vapi reason', ref.err);
state.controlCode = 200;

// 5. transfer: a number, a SIP address, and a bad one.
state.controls = [];
const tn = await run(['transfer', 'c1', '+15550410158', '--say=Putting Sam on now.']);
const td = (state.controls[0] || {}).destination || {};
ok(tn.code === 0 && td.type === 'number' && td.number === '+15550410158', 'transfer to a +E.164 number', JSON.stringify(state.controls[0]));
ok(td.transferPlan && td.transferPlan.sipVerb === 'dial' && td.transferPlan.fallbackPlan && td.transferPlan.fallbackPlan.endCallEnabled === false,
  'transfer dials (works on SIP trunks) and falls back to the voice if it fails', JSON.stringify(td.transferPlan));
ok((state.controls[0] || {}).content === 'Putting Sam on now.', 'transfer says the --say line', JSON.stringify(state.controls[0]));
state.controls = [];
const ts = await run(['transfer', 'c1', 'sip:owner@example.com']);
ok(ts.code === 0 && ((state.controls[0] || {}).destination || {}).type === 'sip', 'transfer to a sip: address', JSON.stringify(state.controls[0]));
state.controls = [];
const tb = await run(['transfer', 'c1', '555-0101']);
ok(tb.code === 1 && state.controls.length === 0, 'transfer refuses a number that is not +E.164', tb.err);

// 6. end, wait.
state.controls = [];
const e = await run(['end', 'c1']);
ok(e.code === 0 && (state.controls[0] || {}).type === 'end-call', 'end hangs up', JSON.stringify(state.controls[0]));
const wr = await run(['wait', 'c1', '--max=1']);
ok(wr.code === 10 && /still on the call/.test(wr.out), 'wait: exit 10 while the call runs', wr.out);
state.status = 'ended';
const we = await run(['wait', 'c1']);
ok(we.code === 0 && /^ended/.test(we.out), 'wait: exit 0 once the call is over', we.out);

// 7. No key, no request.
state.gets = 0;
const nk = await run(['note', 'c1', 'x'], { VAPI_API_KEY: '' });
ok(nk.code === 1 && /VAPI_API_KEY/.test(nk.err) && state.gets === 0, 'no key: refused before any request', nk.err);
const nh = spawnSync(process.execPath, [SCRIPT], { env, encoding: 'utf8' });
ok(nh.status === 1 && /usage:/.test(nh.stderr), 'no arguments: prints the verbs');

server.close();
console.log(`\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
