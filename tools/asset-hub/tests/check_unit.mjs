// set 312: unit tests of the "ทำตามขั้น" helpers in check.js (PXC.ds, pure functions, no page) + the frames volume check kept from set 310.
// Run: node tools/asset-hub/tests/check_unit.mjs · check.js is a plain script (the repo is ESM) → loaded with vm like README "Pixel edits by Claude".
import fs from 'fs';
import vm from 'vm';
import path from 'path';
import { fileURLToPath } from 'url';
import zlib from 'zlib';
const HERE = path.dirname(fileURLToPath(import.meta.url));
const PXC = vm.runInNewContext(fs.readFileSync(path.join(HERE, '..', 'check.js'), 'utf8') + ';PXC', {});
const D = PXC.ds;
// tiny PNG reader (8-bit RGB / RGBA / palette, not interlaced) — enough for the hub stills
function readPng(buf) {
  let p = 8, W = 0, H = 0, ct = 0, plte = null, trns = null; const idat = [];
  while (p < buf.length) {
    const n = buf.readUInt32BE(p), t = buf.toString('latin1', p + 4, p + 8), c = buf.subarray(p + 8, p + 8 + n); p += 12 + n;
    if (t === 'IHDR') { W = c.readUInt32BE(0); H = c.readUInt32BE(4); ct = c[9]; if (c[8] !== 8 || c[12]) throw new Error('png: 8-bit, not interlaced only'); }
    else if (t === 'PLTE') plte = c; else if (t === 'tRNS') trns = c; else if (t === 'IDAT') idat.push(c); else if (t === 'IEND') break;
  }
  const bpp = { 2: 3, 6: 4, 3: 1, 0: 1, 4: 2 }[ct], raw = zlib.inflateSync(Buffer.concat(idat)), st = W * bpp, px = Buffer.alloc(H * st);
  for (let y = 0; y < H; y++) {
    const f = raw[y * (st + 1)], row = raw.subarray(y * (st + 1) + 1, (y + 1) * (st + 1));
    for (let x = 0; x < st; x++) {
      const a = x >= bpp ? px[y * st + x - bpp] : 0, b = y ? px[(y - 1) * st + x] : 0, c = x >= bpp && y ? px[(y - 1) * st + x - bpp] : 0;
      const pa = Math.abs(b - c), pb = Math.abs(a - c), pc = Math.abs(a + b - 2 * c);
      px[y * st + x] = (row[x] + [0, a, b, (a + b) >> 1, pa <= pb && pa <= pc ? a : pb <= pc ? b : c][f]) & 255;
    }
  }
  const d = new Uint8ClampedArray(W * H * 4);
  for (let i = 0; i < W * H; i++) {
    if (ct === 6) d.set(px.subarray(i * 4, i * 4 + 4), i * 4);
    else if (ct === 2) { d.set(px.subarray(i * 3, i * 3 + 3), i * 4); d[i * 4 + 3] = 255; }
    else if (ct === 3) { const k = px[i]; d.set(plte.subarray(k * 3, k * 3 + 3), i * 4); d[i * 4 + 3] = trns && k < trns.length ? trns[k] : 255; }
    else { const g = px[i * (ct === 4 ? 2 : 1)]; d.set([g, g, g, ct === 4 ? px[i * 2 + 1] : 255], i * 4); }
  }
  return { d, W, H };
}
let pass = 0, fail = 0;
const check = (name, ok, info = '') => { if (ok) pass++; else fail++; console.log((ok ? 'PASS ' : 'FAIL ') + name + (info !== '' ? `  [${info}]` : '')); };

// tiny picture helper: W×H, all see-through; put(x, y, [r, g, b], a)
function pic(W, H) {
  const d = new Uint8ClampedArray(W * H * 4);
  const put = (x, y, c, a = 255) => { const i = (y * W + x) * 4; d[i] = c[0]; d[i + 1] = c[1]; d[i + 2] = c[2]; d[i + 3] = a; };
  const box = (x0, y0, x1, y1, c) => { for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) put(x, y, c); };
  const get = (x, y) => { const i = (y * W + x) * 4; return [d[i], d[i + 1], d[i + 2], d[i + 3]]; };
  return { d, W, H, put, box, get };
}
const apply = (p, ms) => { for (const m of ms) p.put(m.x, m.y, m.to, m.to[3]); return p; };
const K = [0, 0, 0];
const BLUE = [[30, 40, 100], [70, 90, 150], [110, 140, 190], [200, 215, 250]], GOLD = [[160, 110, 0], [230, 190, 0], [255, 230, 90]];
// a 24×24 "★ still": black outline, blue body in 4 tones (dark bottom → light top), gold patch, one black inner line
function star() {
  const p = pic(24, 24);
  p.box(2, 2, 21, 19, K);
  for (let y = 3; y <= 18; y++) p.box(3, y, 20, y, BLUE[y < 7 ? 2 : y < 12 ? 1 : 0]);
  p.put(10, 4, BLUE[3]); p.put(11, 4, BLUE[3]); // glint (lightest tone)
  p.box(14, 5, 18, 8, GOLD[1]); p.put(15, 6, GOLD[2]); p.put(17, 7, GOLD[0]);
  for (let y = 9; y <= 16; y++) { p.put(9, y, K); p.put(10, y, K); } // a 2-px wide inner line → thinned to 1 px
  return p;
}

// --- ramps from the ★ colours
{
  const s = star(), R = D.ramps(s.d, s.W, s.H);
  check('two colour groups (blue, gold), black left out', R.length === 2 && !R.some((r) => r.tones.some((t) => t.join() === '0,0,0')), R.map((r) => r.tones.length).join());
  check('each ramp sorted dark → light', R.every((r) => r.tones.every((t, i) => !i || PXC.lum(...t) >= PXC.lum(...r.tones[i - 1]))));
  const b = R.find((r) => r.tones.length === 4);
  check('middle tone = suggested flat colour (steps.py rule)', b && b.mid === 2 && b.tones[2].join() === BLUE[2].join());
  check('extra selout shade darker than the darkest tone', R.every((r) => PXC.lum(...r.extra) < PXC.lum(...r.tones[0])));
  check('rampOf finds a near colour of the owner (not in the ★)', D.rampOf(R, [72, 92, 148, 255]) === R.indexOf(b) && D.rampOf(R, [0, 0, 0, 255]) === -1);
}
// --- step 1: line art
{
  const s = star(), o = D.lines(s.d, s.W, s.H), L = (x, y) => o[(y * 24 + x) * 4 + 3] === 255;
  check('outline kept on the silhouette edge', L(2, 2) && L(21, 10) && L(12, 19));
  check('inside fill gone', !L(5, 5) && !L(15, 6));
  let inner = 0; for (let y = 10; y <= 15; y++) inner += (L(9, y) ? 1 : 0) + (L(10, y) ? 1 : 0);
  check('2-px inner line thinned to 1 px', inner === 6, inner);
  let colours = new Set(); for (let i = 0; i < o.length; i += 4) if (o[i + 3]) colours.add(o[i] + ',' + o[i + 1] + ',' + o[i + 2]);
  check('lines are pure black only', colours.size === 1 && colours.has('0,0,0'));
}
// --- step 1 levels (set 313 G1): colour borders + slider stops
{
  const s = star(), o0 = D.lines(s.d, 24, 24), oI = D.lines(s.d, 24, 24, Infinity), all = D.lines(s.d, 24, 24, 0);
  const at = (o, x, y) => o[(y * 24 + x) * 4 + 3] === 255;
  check('no threshold = black lines only (old step 1)', o0.every((v, i) => v === oI[i]));
  check('colour border drawn on the darker side', at(all, 5, 7) && !at(all, 5, 6) && !at(o0, 5, 7));
  s.put(6, 15, [220, 60, 60]); // one red pixel inside the dark blue (away from the tone border at y 12) = a tiny floating ring
  const ring = (o) => [[5, 15], [7, 15], [6, 14], [6, 16]].some(([x, y]) => at(o, x, y));
  check('floating bit kept with minlen 0, dropped with minlen 10', ring(D.lines(s.d, 24, 24, 0, 0)) && !ring(D.lines(s.d, 24, 24, 0, 10)));
  const e = star(); e.put(6, 15, [0, 0, 0]); // set 348 A1 (F5): a 1-px black eye dot of the ★ inside the fill
  check('★ black dot kept at every slider stop (minlen drops colour bits only)', at(D.lines(e.d, 24, 24, 0, 10), 6, 15) && D.lineStops(e.d, 24, 24).every((x) => x.d[(15 * 24 + 6) * 4 + 3] === 255));
  const st = D.lineStops(star().d, 24, 24), cnt = (o) => o.filter((v, i) => i % 4 === 3 && v).length;
  check('stops go น้อย → มาก (more lines each stop, none the same)', st.length >= 2 && st.every((x, i) => !i || x.n > st[i - 1].n), st.map((x) => x.n).join());
  check('lowest stop already adds colour borders', st[0].n > cnt(o0), `${cnt(o0)} → ${st[0].n}`);
  check('red/blue hue gap counts more than a same-hue step', D.pairContrast([200, 60, 60], [60, 60, 200]) > D.pairContrast([70, 90, 150], [110, 140, 190]));
}
// SF-3 form 3 ★ (the set 313 tuning picture): owner file, git-ignored → checked only where it exists (the owner's PC), skipped on CI
{
  const f = path.join(HERE, '..', '..', '..', 'art', 'hub', 'files', 'SF-3', 'still_f3_2026-11-22_d76bc3f4.png');
  if (!fs.existsSync(f)) console.log('SKIP SF-3 f3 line counts (no owner file here)');
  else {
    const { d, W, H } = readPng(fs.readFileSync(f)), st = D.lineStops(d, W, H), n0 = D.lines(d, W, H).filter((v, i) => i % 4 === 3 && v).length;
    const noisy = D.lines(d, W, H, 0.0001, 2).filter((v, i) => i % 4 === 3 && v).length; // the sample's noisy "มาก"
    check('SF-3 f3 line counts per stop (set 313 retune)', [n0, ...st.map((x) => x.n)].join() === '402,445,470,493,494,558', [n0, ...st.map((x) => x.n)].join());
    check('SF-3 f3 top stop stays below the noisy level', st.at(-1).n < noisy, `${st.at(-1).n} < ${noisy}`);
  }
}
// --- step 2a: clean
{
  const p = pic(16, 16);
  p.put(1, 1, K); // speck
  for (let x = 3; x <= 6; x++) p.put(x, 5, K); p.put(6, 6, K); for (let x = 7; x <= 10; x++) p.put(x, 6, K); // staircase with an L-corner double at (6,5) or (6,6)
  const c = D.clean(p.d, 16, 16);
  check('speck removed', c.speck === 1 && c.moves.some((m) => m.x === 1 && m.y === 1));
  check('one L-corner double removed, line stays joined', c.corner === 1, c.corner);
  apply(p, c.moves);
  check('clean twice = nothing more (one undo step each time)', D.clean(p.d, 16, 16).moves.length === 0);
  const sq = pic(8, 8); sq.box(2, 2, 3, 3, K);
  check('a 2×2 block is not a corner double', D.clean(sq.d, 8, 8).corner === 0);
}
// --- step 2b: jaggies
{
  const runs = (w) => w.map((_, j) => D.jagAt(w, j));
  check('steady 2-2-2-2 = no jaggy', !runs([2, 2, 2, 2, 2]).some(Boolean));
  check('steady 1-2-1-2-1 = no jaggy', !runs([1, 2, 1, 2, 1]).some(Boolean));
  check('curve 1-1-2-3-4 = no jaggy', !runs([1, 1, 2, 3, 4]).some(Boolean));
  check('2-2-3-2-2 = jaggy at the 3', runs([2, 2, 3, 2, 2])[2] === true);
  check('3-1-3 inside a line = jaggy at the 1', runs([3, 3, 1, 3, 3])[2] === true);
  // a 1-px nub on a straight line → move it back
  const p = pic(16, 8); for (let x = 1; x <= 12; x++) if (x !== 6) p.put(x, 4, K); p.put(6, 3, K);
  const J = D.jaggies(p.d, 16, 8);
  const nub = J.find((j) => j.kind === 'nub');
  check('nub found with a fix (remove + put back on the line)', nub && nub.x === 6 && nub.y === 3 && nub.set.some((m) => m.x === 6 && m.y === 4 && m.to[3] === 255));
  // a shallow line with one long run: 2-2-4-1-2-2 → listed, fix keeps the end pixel
  const q = pic(24, 10); let x = 0, y = 8;
  for (const n of [2, 2, 4, 1, 2, 2]) { for (let t = 0; t < n; t++) q.put(x++, y, K); y--; }
  const J2 = D.jaggies(q.d, 24, 10);
  check('run break listed point by point', J2.some((j) => j.kind === 'run'), J2.map((j) => j.runs).join(' '));
  const f = J2.find((j) => j.kind === 'run' && j.set.length);
  if (f) { apply(q, f.set); check('accepting a run fix keeps both ends of the line', q.get(0, 8)[3] === 255 && q.get(12, 3)[3] === 255); }
  check('jaggies never change the picture by themselves', q.get(0, 8)[3] === 255);
}
// --- step 4b / 5 / 6 on a flat-filled picture
{
  const s = star(), R = D.ramps(s.d, s.W, s.H), b = R.find((r) => r.tones.length === 4), g = R.find((r) => r !== b);
  const p = pic(24, 24); p.d.set(D.lines(s.d, 24, 24)); // step 1
  for (let y = 3; y <= 18; y++) for (let x = 3; x <= 20; x++) if (!p.get(x, y)[3]) p.put(x, y, x >= 14 && x <= 18 && y >= 5 && y <= 8 ? g.tones[g.mid] : b.tones[b.mid]); // step 3 by hand
  const sh = D.copyShade(p.d, s.d, 24, 24, R);
  apply(p, sh);
  check('copy shade: bottom takes the dark tone, top the light one', p.get(5, 16).join() === BLUE[0] + ',255' && p.get(5, 4).join() === BLUE[2] + ',255', p.get(5, 16) + ' / ' + p.get(5, 4));
  check('copy shade leaves the lightest tone for highlights', p.get(10, 4).join() !== BLUE[3] + ',255');
  check('copy shade keeps lines black', p.get(2, 10).join() === '0,0,0,255');
  const A = D.aa(p.d, 24, 24, R);
  check('AA only inside (never next to see-through) and one tone darker', A.every((a) => a.x > 2 && a.x < 21 && a.y > 2 && a.y < 19));
  const so = D.selout(p.d, 24, 24, R, 0.55, -0.83), at = (x, y) => so.find((m) => m.x === x && m.y === y);
  check('selout: inner line → extra shade', at(9, 12) && at(9, 12).to.slice(0, 3).join() === b.extra.join(), JSON.stringify(at(9, 12)));
  check('selout: lit top edge → darkest tone, bottom edge stays black', at(12, 2) && at(12, 2).to.slice(0, 3).join() === b.tones[0].join() && !at(12, 19));
  const mir = D.selout(p.d, 24, 24, R, -0.55, -0.83);
  check('mirrored light changes which side edge is lit', !!mir.find((m) => m.x === 2 && m.y === 10) !== !!at(2, 10));
  apply(p, so);
  const hl = D.highlights(p.d, s.d, 24, 24, R);
  check('highlights put back the ★ lightest pixels', hl.length === 3 && hl.some((m) => m.x === 10 && m.y === 4), hl.length);
  const ball = D.ball(b);
  let tones = new Set(); for (let i = 0; i < ball.d.length; i += 4) if (ball.d[i + 3]) tones.add(ball.d[i] + ',' + ball.d[i + 1] + ',' + ball.d[i + 2]);
  check('ball uses every tone of the ramp + black outline + cast shadow', b.tones.every((t) => tones.has(t.join())) && tones.has('0,0,0') && tones.has('52,54,64'), [...tones].join(' '));
}
// --- frames: volume (set 310, kept)
{
  const body = () => { const p = pic(24, 24); p.box(2, 2, 21, 17, K); p.box(3, 3, 20, 16, [200, 90, 60]); return p; };
  const fr = [body(), body(), body()];
  const F = PXC.analyseFrames(fr.map((p) => ({ d: p.d, W: p.W, H: p.H })), null);
  check('volume ok when the body size stays', F.issues.find((i) => i.key === 'volume').lvl === 'ok');
  fr[2].box(0, 0, 23, 1, K);
  const F2 = PXC.analyseFrames(fr.map((p) => ({ d: p.d, W: p.W, H: p.H })), null);
  check('volume warns when the body grows > T.volume', F2.issues.find((i) => i.key === 'volume').lvl === 'warn');
}
// --- set 348 F3: the GPT sketch takes its picture only from this run's Codex session folder
{
  const S = await import('../server.mjs'), os = await import('os');
  const g = fs.mkdtempSync(path.join(os.tmpdir(), 'hub-gen-')), mk = (sid, f) => { fs.mkdirSync(path.join(g, sid), { recursive: true }); fs.writeFileSync(path.join(g, sid, f), 'x'); return path.join(g, sid, f); };
  const A = '01a21ce0-a873-7393-8663-ea669154eaa9', B = '01a21cf1-0000-7000-8000-000000000001', C = '01a21cf2-0000-7000-8000-000000000002';
  mk(A, 'old.png'); const before = S.sessionDirs(g), t0 = Date.now() - 2000;
  const mine = mk(B, 'exec-1.png'); mk(C, 'exec-9.png'); // C = another Codex job that ran at the same time (written last = newest)
  check('session id read from Codex output', S.sessionIdOf(`workdir: x\nsession id: ${B}\n--------`) === B && S.sessionIdOf('no id') === '');
  check('with the session id: only that folder, even when another job wrote a newer picture', S.sessionPng(g, t0, B, before) === mine);
  check('no session id + two new folders = no picture (never a guess)', S.sessionPng(g, t0, '', before) === null);
  fs.rmSync(path.join(g, C), { recursive: true });
  check('no session id + exactly one new folder = that one', S.sessionPng(g, t0, '', before) === mine);
  check('a bad session id is not used as a folder name', S.sessionPng(g, t0, '../' + B, [...before, B]) === null);
  fs.rmSync(g, { recursive: true, force: true });
}
console.log(`SUMMARY ${pass} / ${pass + fail}`);
process.exit(fail ? 1 : 0);
