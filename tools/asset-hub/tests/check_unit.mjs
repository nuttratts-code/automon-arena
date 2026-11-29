// set 310: unit tests of the step check in check.js (pure functions, no page). Run: node tools/asset-hub/tests/check_unit.mjs
// check.js is a plain script (the repo is ESM) → loaded with vm like README "Pixel edits by Claude".
import fs from 'fs';
import vm from 'vm';
import path from 'path';
import { fileURLToPath } from 'url';
const HERE = path.dirname(fileURLToPath(import.meta.url));
const PXC = vm.runInNewContext(fs.readFileSync(path.join(HERE, '..', 'check.js'), 'utf8') + ';PXC', {});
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
const K = [0, 0, 0];
// a 20×20 creature: black outline box with a filled body, two legs at the bottom
function body(fill = [200, 90, 60]) {
  const p = pic(24, 24);
  p.box(2, 2, 21, 17, K); p.box(3, 3, 20, 16, fill);
  p.box(4, 18, 7, 21, K); p.box(16, 18, 19, 21, K); // legs
  return p;
}
const key = (res, k, step) => res.issues.find((i) => i.key === k && (step == null || i.step === step));

// --- step tags + six steps
{
  const p = body(), r = PXC.stepCheck(p.d, p.W, p.H);
  check('every issue carries a step 1–5 on a still', r.pixel && r.issues.every((i) => i.step >= 1 && i.step <= 5));
  check('six steps defined, step 6 frames only', PXC.STEPS.length === 6 && PXC.STEPS[5].frames === true && !PXC.STEPS.slice(0, 5).some((s) => s.frames));
  check('every step has views + owner ticks', PXC.STEPS.every((s) => s.views.length && s.ticks.length));
  check('legs = info only (B2: PMD p25 = 0)', key(r, 'legs').lvl === 'info');
  check('speck listed in step 2 and step 5', !!key(r, 'speck', 2) === !!key(r, 'speck', 5));
}
// --- thin1: a 1-px strand
{
  const p = body(); for (let y = 0; y < 2; y++) p.put(10, y, K); p.put(10, 2, K); for (let x = 22; x < 24; x++) p.put(x, 8, K);
  const M = PXC.metrics(p.d, p.W, p.H);
  check('thin1 finds the 1-px strands', M.thin1.pts.length >= 4, M.thin1.pts.length);
  check('thin1 none on a plain box', PXC.metrics(body().d, 24, 24).thin1.pts.length === 0);
}
// --- jaggy: a top edge staircase 3-1-3
{
  const p = pic(20, 12);
  // staircase runs (x ranges at heights): y=6 for x 2..4, y=5 for x 5, y=4 for x 6..8 → 3-1-3 = bump
  const top = (x) => (x <= 4 ? 6 : x === 5 ? 5 : x <= 8 ? 4 : 3);
  for (let x = 2; x <= 12; x++) for (let y = top(x); y <= 10; y++) p.put(x, y, [120, 120, 200]);
  const M = PXC.metrics(p.d, p.W, p.H);
  check('jaggy finds a 3-1-3 staircase', M.jaggy.n >= 1 && M.jaggy.pts.some(([x, y]) => x === 5 && y === 5), JSON.stringify(M.jaggy.pts));
  const q = pic(20, 12); for (let x = 2; x <= 12; x++) for (let y = 6 - Math.floor((x - 2) / 2); y <= 10; y++) q.put(x, y, [120, 120, 200]);
  check('jaggy quiet on an even 2-2-2 staircase', PXC.metrics(q.d, q.W, q.H).jaggy.n === 0);
}
// --- merge: two touching materials with the same lightness
{
  const p = pic(24, 24); p.box(1, 1, 22, 22, K); p.box(2, 2, 11, 21, [150, 60, 60]); p.box(12, 2, 21, 21, [60, 100, 160]);
  const M = PXC.metrics(p.d, p.W, p.H);
  check('merge measures the L* gap of touching materials', M.merge.v != null && M.merge.v < 8, M.merge.v);
  const r = PXC.stepCheck(p.d, p.W, p.H);
  check('merge warns below PMD p10 (T.merge)', (M.merge.v < PXC.T.merge) === (key(r, 'merge').lvl === 'warn'));
  const q = pic(24, 24); q.box(1, 1, 22, 22, K); q.box(2, 2, 11, 21, [240, 200, 190]); q.box(12, 2, 21, 21, [20, 40, 90]);
  check('merge ok when materials differ a lot', PXC.metrics(q.d, q.W, q.H).merge.v > 30);
}
// --- pillow: dark ring on every side
{
  const p = pic(30, 30); p.box(2, 2, 27, 27, K); p.box(3, 3, 26, 26, [90, 40, 40]); p.box(6, 6, 23, 23, [220, 120, 120]);
  const M = PXC.metrics(p.d, p.W, p.H);
  check('pillow: ring darker than the middle on all sides', M.pillow.v != null && M.pillow.v > PXC.T.pillow, M.pillow.v);
  const q = pic(30, 30); q.box(2, 2, 27, 27, K); q.box(3, 3, 26, 26, [220, 120, 120]); q.box(3, 15, 26, 26, [90, 40, 40]); // light top, dark bottom
  const Mq = PXC.metrics(q.d, q.W, q.H);
  check('pillow quiet with a lit top side', Mq.pillow.v == null || Mq.pillow.v <= PXC.T.pillow, Mq.pillow.v);
}
// --- band: one shade hugging the outline
{
  const p = pic(30, 30); p.box(2, 2, 27, 27, K); p.box(3, 3, 26, 26, [90, 40, 40]); p.box(4, 4, 25, 25, [200, 100, 100]);
  const M = PXC.metrics(p.d, p.W, p.H);
  check('band finds a 1-px ring hugging the outline', M.band.v > 50, M.band.v);
}
// --- black inside the body
{
  const p = body(); p.box(6, 6, 17, 13, K);
  check('black share counts inner outline-colour pixels', PXC.metrics(p.d, p.W, p.H).black.v > PXC.T.black);
  check('black small on a clean body', PXC.metrics(body().d, 24, 24).black.v < PXC.T.black);
}
// --- colours vs the ★ still
{
  const p = body(); p.put(10, 10, [10, 200, 30]);
  const r = PXC.stepCheck(p.d, p.W, p.H, { star: ['#000000', '#c85a3c'] });
  check('newcol on a still lists colours the ★ does not have', key(r, 'newcol').lvl === 'warn' && key(r, 'newcol').pts.length === 1);
  const r2 = PXC.stepCheck(body().d, 24, 24, { star: ['#000000', '#c85a3c'] });
  check('newcol ok when every colour is in ★', key(r2, 'newcol').lvl === 'ok');
}
// --- fix helpers (propose only — the picture is never changed)
{
  const p = body(); p.put(0, 23, K); // a floating speck
  const before = p.d.slice();
  const s = PXC.propose('speck', p.d, p.W, p.H);
  check('speck helper proposes removing the floating pixel', s.moves.length === 1 && s.moves[0].x === 0 && s.moves[0].to[3] === 0);
  check('propose never changes the picture', p.d.every((v, i) => v === before[i]));
  const c = pic(12, 12); // an L corner: outline row + column meeting with an open outside corner and a filled inside diagonal
  c.box(2, 2, 9, 9, [200, 90, 60]); for (let x = 2; x <= 9; x++) c.put(x, 2, K); for (let y = 2; y <= 9; y++) c.put(2, y, K);
  const cr = PXC.propose('corner', c.d, c.W, c.H);
  check('corner helper proposes removing the L-corner pixel', cr.moves.some((m) => m.x === 2 && m.y === 2 && m.to[3] === 0), JSON.stringify(cr.moves));
  const n = body(); n.box(5, 5, 9, 9, [203, 92, 62]);
  const nr = PXC.propose('near', n.d, n.W, n.H, { star: ['#000000', '#c85a3c'] });
  check('twin helper merges the near colour into the ★ one', nr.moves.length === 25 && nr.moves.every((m) => m.to.join() === '200,90,60,255'), nr.moves.length);
  const o = body(); o.put(11, 9, [20, 200, 220]);
  const orr = PXC.propose('orphan', o.d, o.W, o.H, { star: ['#000000', '#c85a3c'] });
  check('orphan helper proposes the neighbour colour', orr.moves.some((m) => m.x === 11 && m.y === 9 && m.to.join() === '200,90,60,255'));
  // merge helper: armour + body with the same lightness, ★ has a lighter shade of the armour ramp
  const m = pic(24, 24); m.box(1, 1, 22, 22, K); m.box(2, 2, 11, 21, [150, 60, 60]); m.box(12, 2, 21, 21, [60, 100, 160]);
  const star = ['#000000', '#963c3c', '#3c64a0', '#7a9ad8', '#b4c8f0', '#1e3260'];
  const mr = PXC.propose('merge', m.d, m.W, m.H, { star });
  const usesStar = mr.moves.every((mv) => star.includes('#' + mv.to.slice(0, 3).map((v) => v.toString(16).padStart(2, '0')).join('')));
  check('merge helper shifts one material inside its ★ ramp', mr.whole && mr.moves.length > 0 && usesStar, mr.text);
  check('merge helper refuses without a ★ still', PXC.propose('merge', m.d, m.W, m.H, {}).moves.length === 0);
}
// --- frames: volume + flicker helper
{
  const fr = [0, 1, 2].map(() => body());
  fr[1].put(10, 10, [20, 200, 220]); // A → B → A flicker in frame 2
  const F = PXC.analyseFrames(fr.map((p) => ({ d: p.d, W: p.W, H: p.H })), null);
  check('volume ok when the body size stays', F.issues.find((i) => i.key === 'volume').lvl === 'ok');
  const fl = PXC.propose('flicker', fr[1].d, 24, 24, { frames: fr.map((p) => ({ d: p.d, W: p.W, H: p.H })), fi: 1 });
  check('flicker helper puts the frame-before colour back', fl.moves.length === 1 && fl.moves[0].to.join() === '200,90,60,255', JSON.stringify(fl.moves));
  const big = [body(), body(), body()]; big[2].box(0, 0, 23, 1, K);
  const F2 = PXC.analyseFrames(big.map((p) => ({ d: p.d, W: p.W, H: p.H })), null);
  check('volume warns when the body grows > T.volume', F2.issues.find((i) => i.key === 'volume').lvl === 'warn');
  const r = PXC.stepCheck(fr[1].d, 24, 24, { frames: fr.map((p) => ({ d: p.d, W: p.W, H: p.H })), fi: 1 });
  check('step 6 issues only with frames', r.issues.some((i) => i.step === 6) && !PXC.stepCheck(fr[1].d, 24, 24).issues.some((i) => i.step === 6));
}
// --- views
{
  const p = body(), v = PXC.view('sil', p.d, p.W, p.H);
  check('silhouette view = one dark colour', v[(5 * 24 + 5) * 4] === 16 && v[(5 * 24 + 5) * 4 + 3] === 255);
  const g = PXC.view('grey', p.d, p.W, p.H), i = (5 * 24 + 5) * 4;
  check('grey view = equal channels', g[i] === g[i + 1] && g[i + 1] === g[i + 2]);
  check('views never change the picture', p.d[i] === 200);
}
console.log(`SUMMARY ${pass} / ${pass + fail}`);
process.exit(fail ? 1 : 0);
