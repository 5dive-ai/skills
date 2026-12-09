#!/usr/bin/env node
// Live call notes for a Vapi call the agent places for the owner (section 6).
// The owner reads the call in the agent's chat while it runs, and what they
// type reaches the voice on the call by its next reply.
//
//   watch    <call_id> [--they=They] [--me=Me] [--to=owner]   post the call to the chat until it ends
//   note     <call_id> <text...> [--from=<owner's name>]      pass the owner's note to the voice
//   transfer <call_id> <+E.164 | sip:...> [--say=<line>]      put the call through to the owner
//   end      <call_id>                                        hang up now
//   wait     <call_id> [--max=15]                             exit 0 when the call is over, 10 while it runs
//
// Needs node 22+ (built-in WebSocket) and $VAPI_API_KEY. The call must be
// placed with assistant.monitorPlan {listenEnabled: true, controlEnabled: true}.
// note/transfer/end print DELIVERED or NOT DELIVERED (exit 3: the call is
// over; exit 4: Vapi refused it). Tell the owner either way.
import { spawn } from 'node:child_process';
import { appendFileSync } from 'node:fs';

const API = process.env.VAPI_API_URL || 'https://api.vapi.ai';
const KEY = process.env.VAPI_API_KEY || '';
const SEND = process.env.LIVE_CALL_SEND || '5dive'; // tests swap in a fake
const [verb, id, ...rest] = process.argv.slice(2);
const flags = {}; const words = [];
for (const a of rest) { const m = a.match(/^--([a-z]+)=(.*)$/s); if (m) flags[m[1]] = m[2]; else words.push(a); }

const die = (code, msg) => { console.error(msg); process.exit(code); };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// soft: the watcher keeps going through a passing network error.
async function getCall(soft = false) {
  try {
    const r = await fetch(`${API}/call/${encodeURIComponent(id)}`, { headers: { Authorization: `Bearer ${KEY}` } });
    if (r.ok) return await r.json();
    if (!soft) die(4, `NOT DELIVERED: Vapi did not find call ${id} (HTTP ${r.status})`);
  } catch (e) { if (!soft) die(4, `NOT DELIVERED: could not reach Vapi (${e.message})`); }
  return null;
}
const over = (c) => !!c && (c.status === 'ended' || !!c.endedReason);

// One control message to the running call. Checked against the call's state
// first, so a note is never silently dropped on a call that already ended.
async function control(body, what) {
  const call = await getCall();
  if (over(call)) die(3, `NOT DELIVERED: the call already ended (${call.endedReason || 'ended'}), so the ${what} did not reach it.`);
  const url = call.monitor && call.monitor.controlUrl;
  if (!url) die(4, `NOT DELIVERED: this call was placed without live control (monitorPlan.controlEnabled), so the ${what} cannot reach it.`);
  let r;
  try {
    r = await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
  } catch (e) { die(4, `NOT DELIVERED: could not reach the call (${e.message}).`); }
  if (!r.ok) {
    const why = (await r.text().catch(() => '')).replace(/\s+/g, ' ').slice(0, 300);
    const after = await getCall();
    if (over(after)) die(3, `NOT DELIVERED: the call ended before the ${what} reached it.`);
    die(4, `NOT DELIVERED: Vapi refused the ${what} (HTTP ${r.status}): ${why}`);
  }
  console.log(`DELIVERED: the ${what} reached the call.`);
}

// The chat: one message per exchange, through the agent's own way to the owner.
let chain = Promise.resolve();
function post(text) {
  chain = chain.then(() => new Promise((res) => {
    const p = spawn(SEND, ['agent', 'send', flags.to || 'owner', '--message-file=-'], { stdio: ['pipe', 'ignore', 'inherit'] });
    p.on('error', (e) => { console.error(`chat send failed: ${e.message}`); res(); });
    p.on('close', (code) => { if (code) console.error(`chat send exited ${code}`); res(); });
    p.stdin.end(text);
  }));
  return chain;
}

async function watch() {
  if (typeof WebSocket !== 'function') die(2, 'node 22 or newer is needed for the live view; poll the call instead (section 6).');
  const they = flags.they || 'They', me = flags.me || 'Me';
  let lines = []; let firstAt = 0;
  const add = (role, text) => {
    const who = role === 'assistant' ? me : they;
    const last = lines[lines.length - 1];
    if (last && last.who === who) last.text += ' ' + text; else lines.push({ who, text });
    if (!firstAt) firstAt = Date.now();
    lastAt = Date.now();
  };
  let lastAt = 0;
  const flush = () => {
    if (!lines.length) return;
    post(lines.map((l) => `${l.who}: ${l.text}`).join('\n'));
    lines = []; firstAt = 0;
  };
  // One chat message per exchange: send once the voice has answered and the
  // line is quiet for a moment, or after 8 s of quiet, or 25 s at the most.
  const timer = setInterval(() => {
    if (!lines.length) return;
    const quiet = Date.now() - lastAt, mine = lines[lines.length - 1].who === me;
    if ((mine && quiet > 3000) || quiet > 8000 || Date.now() - firstAt > 25000) flush();
  }, 500);

  for (let attempt = 0; attempt < 6; attempt++) {
    // The live feed opens once the call is answered: wait for that first.
    let call = null;
    for (let i = 0; i < 60; i++) {
      call = await getCall(true);
      if (over(call) || (call && call.status === 'in-progress')) break;
      await sleep(2000);
    }
    if (!call) continue;
    if (over(call)) break;
    const url = call.monitor && call.monitor.listenUrl;
    if (!url) die(2, 'this call was placed without the live view (monitorPlan.listenEnabled); poll it instead.');
    await new Promise((res) => {
      const ws = new WebSocket(url);
      ws.binaryType = 'arraybuffer';
      const dbg = (t) => process.env.LIVE_CALL_LOG && appendFileSync(process.env.LIVE_CALL_LOG, `${Date.now()} ws ${t}\n`);
      let opened = false, finished = false;
      const finish = () => { if (finished) return; finished = true; clearInterval(check); clearTimeout(stall); try { ws.close(); } catch {} res(); };
      const stall = setTimeout(() => { if (!opened) { dbg('no open in 10 s'); finish(); } }, 10000);
      // The feed can stay open after the call: check the call itself too.
      const check = setInterval(async () => { if (over(await getCall(true))) finish(); }, 10000);
      ws.onopen = () => { opened = true; dbg('open'); };
      ws.onmessage = (e) => {
        if (typeof e.data !== 'string') return; // the audio itself
        let m; try { m = JSON.parse(e.data); } catch { return; }
        if (process.env.LIVE_CALL_LOG && m.type !== 'model-output' && m.type !== 'voice-input') appendFileSync(process.env.LIVE_CALL_LOG, `${Date.now()} ${e.data.slice(0, 400)}\n`);
        if (m.type === 'transcript' && m.transcriptType === 'final' && m.transcript && m.transcript.trim()) add(m.role, m.transcript.trim());
      };
      ws.onclose = (e) => { dbg(`close ${e.code}`); finish(); };
      ws.onerror = (e) => { dbg(`error ${e.message || ''}`); setTimeout(finish, 1000); };
    });
    let done = false;
    for (let i = 0; i < 5 && !done; i++) { done = over(await getCall(true)); if (!done) await sleep(2000); }
    if (done) break;
  }
  clearInterval(timer);
  flush();
  const end = (await getCall(true)) || {};
  if (!over(end)) await post(`(${me}: I lost the live view of the call. I will tell you how it went when it ends.)`);
  await chain;
  console.log(`call ${id}: ${end.status}${end.endedReason ? ' (' + end.endedReason + ')' : ''}`);
}

async function wait() {
  const max = Math.max(1, Number(flags.max || 15)) * 1000; const t0 = Date.now();
  for (;;) {
    const c = await getCall();
    if (over(c)) { console.log(`ended: ${c.endedReason || 'ended'}`); process.exit(0); }
    if (Date.now() - t0 >= max) { console.log(`still on the call (${c.status})`); process.exit(10); }
    await sleep(3000);
  }
}

const USAGE = `usage:
  vapi-live.mjs watch    <call_id> [--they=They] [--me=Me]   post the call to the owner's chat until it ends
  vapi-live.mjs note     <call_id> [--from=<name>] <text...> pass the owner's note to the voice
  vapi-live.mjs transfer <call_id> <+E.164|sip:...> [--say=<line>]  put the call through to the owner
  vapi-live.mjs end      <call_id>                           hang up now
  vapi-live.mjs wait     <call_id> [--max=15]                exit 0 when the call is over, 10 while it runs`;
if (!verb || !id || verb === 'help') die(1, USAGE);
if (!KEY) die(1, 'VAPI_API_KEY is not set: connect vapi under Settings > Tools.');
if (verb === 'watch') await watch();
else if (verb === 'wait') await wait();
else if (verb === 'note') {
  const text = words.join(' ').trim();
  if (!text) die(1, 'note: the text is empty');
  const from = flags.from || 'the person you are calling for';
  await control({
    type: 'add-message',
    // A user turn, not a system one: a Claude voice on Vapi skipped a mid-call
    // system message in testing, and followed the same note as a user turn.
    message: { role: 'user', content: `[Private note from ${from}, typed to you during this call. The person on the line did not say it and cannot hear it; do not read it out.] ${text}\n[Follow it from your next reply: it changes your goal or limits where it says so.]` },
    triggerResponseEnabled: false,
  }, 'note');
} else if (verb === 'transfer') {
  const to = (words[0] || '').trim();
  let destination;
  if (/^\+[1-9][0-9]{6,14}$/.test(to)) destination = { type: 'number', number: to };
  else if (/^sips?:[^\s]+$/.test(to)) destination = { type: 'sip', sipUri: to };
  else die(1, 'transfer: give the owner\'s number as +E.164 (or a sip: address)');
  // dial: Vapi rings the owner itself, which works on imported SIP trunks
  // too (they refuse a SIP REFER). If it fails, the call goes back to the
  // voice instead of hanging up on the other side.
  destination.transferPlan = { mode: 'blind-transfer', sipVerb: 'dial', fallbackPlan: { message: flags.fail || 'Sorry, I could not put you through. Let us carry on.', endCallEnabled: false } };
  const body = { type: 'transfer', destination };
  if (flags.say) body.content = flags.say;
  await control(body, 'transfer');
} else if (verb === 'end') await control({ type: 'end-call' }, 'hang-up');
else die(1, `unknown verb: ${verb}\n${USAGE}`);
