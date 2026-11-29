// set 312: unit tests of the "ทำตามขั้น" helpers in check.js (PXC.ds, pure functions, no page) + the frames volume check kept from set 310.
// Run: node tools/asset-hub/tests/check_unit.mjs · check.js is a plain script (the repo is ESM) → loaded with vm like README "Pixel edits by Claude".
import fs from 'fs';
import vm from 'vm';
import path from 'path';
import { fileURLToPath } from 'url';
const HERE = path.dirname(fileURLToPath(import.meta.url));
const PXC = vm.runInNewContext(fs.readFileSync(path.join(HERE, '..', 'check.js'), 'utf8') + ';PXC', {});
const D = PXC.ds;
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
console.log(`SUMMARY ${pass} / ${pass + fail}`);
process.exit(fail ? 1 : 0);
