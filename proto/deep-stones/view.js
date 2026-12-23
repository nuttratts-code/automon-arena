'use strict';
// Draws the run on the canvas. Every picture is made of simple shapes in code (choice D1); nothing is loaded.

const cv = document.getElementById('cv'), g = cv.getContext('2d');
const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
const FONT = '"Leelawadee UI","Sukhumvit Set",Thonburi,"Noto Sans Thai",sans-serif';
let Z = 1, DPR = 1, shade = null;

function fit() {
  DPR = Math.min(2, devicePixelRatio || 1);
  const w = cv.clientWidth || 1, h = cv.clientHeight || 1;
  cv.width = Math.round(w * DPR); cv.height = Math.round(h * DPR);
  Z = clamp(Math.sqrt(w * h / (980 * 620)), .56, 1.5); view.w = w / Z; view.h = h / Z;
  // dark water with a pool of lamp light, drawn once per size
  shade = document.createElement('canvas'); shade.width = 256; shade.height = 256;
  const s = shade.getContext('2d'), r = s.createRadialGradient(128, 128, 34, 128, 128, 178);
  r.addColorStop(0, 'rgba(2,24,32,0)'); r.addColorStop(.45, 'rgba(2,24,32,.22)'); r.addColorStop(1, 'rgba(1,14,22,.86)');
  s.fillStyle = r; s.fillRect(0, 0, 256, 256);
}
new ResizeObserver(fit).observe(cv);

// ---------- sprites: painted once, big, then stamped ----------
const SS = 3;
function sprite(half, paint) {
  const c = document.createElement('canvas'); c.width = c.height = half * 2 * SS;
  const x = c.getContext('2d'); x.scale(SS, SS); x.translate(half, half); x.lineJoin = x.lineCap = 'round'; paint(x);
  const w = document.createElement('canvas'); w.width = w.height = c.width; const y = w.getContext('2d');
  y.drawImage(c, 0, 0); y.globalCompositeOperation = 'source-in'; y.fillStyle = '#fff'; y.fillRect(0, 0, w.width, w.height);
  return { c, w, half };
}
const P = (x, d) => new Path2D(d);
// base colour, a shadow plane under it and a light edge from the upper left — one light for every shape
function form(x, d, base, dark, light) {
  const p = new Path2D(d); x.fillStyle = base; x.fill(p); x.save(); x.clip(p);
  x.fillStyle = dark; x.save(); x.translate(3, 5); x.beginPath(); x.rect(-200, -200, 400, 400); const q = new Path2D(); q.rect(-200, -200, 400, 400); q.addPath(p); x.fill(q, 'evenodd'); x.restore();
  if (light) { x.strokeStyle = light; x.lineWidth = 2.4; x.translate(.8, 1); x.stroke(p); }
  x.restore();
}
const dot = (x, a, b, r, f) => { x.fillStyle = f; x.beginPath(); x.arc(a, b, r, 0, TAU); x.fill(); };
const line = (x, d, c, w) => { x.strokeStyle = c; x.lineWidth = w; x.stroke(P(x, d)); };
const eye = (x, a, b, r) => { dot(x, a, b, r, '#fffdf3'); dot(x, a + r * .3, b + r * .1, r * .55, '#13212b'); };

function crab(x, big) {
  for (const s of [-1, 1]) { for (const y of [2, 6, 10]) line(x, `M${s * 10} ${y - 2}L${s * 19} ${y + 1}L${s * 21} ${y + 5}`, '#8e2f2a', 2.4);
    form(x, `M${s * 12} -5C${s * 18} -8 ${s * 17} -17 ${s * 23} -17C${s * 21} -13 ${s * 24} -12 ${s * 26} -14C${s * 27} -7 ${s * 20} -2 ${s * 13} 1Z`, '#f0694c', '#c04334', '#ffa183'); }
  form(x, 'M-16 2C-16 -9 -8 -13 0 -13C8 -13 16 -9 16 2C16 10 8 14 0 14C-8 14 -16 10 -16 2Z', '#f0694c', '#c04334', '#ffa183');
  if (big) { form(x, 'M-13 -5L-11 -16L-6 -10L-1 -20L4 -11L10 -17L13 -5C6 -9 -6 -9 -13 -5Z', '#d9e4de', '#8fa9a6', '#ffffff'); dot(x, -7, 5, 1.6, '#ffc9b3'); dot(x, 6, 7, 2.1, '#ffc9b3'); dot(x, 1, 10, 1.3, '#ffc9b3'); }
  eye(x, -5, -4, 3.2); eye(x, 5, -4, 3.2);
}
function jelly(x, big) {
  for (const [a, b] of [[-9, 4], [-3, -4], [3, 5], [9, -4]]) line(x, `M${a} 2C${a + b} 8 ${a - b} 13 ${a + b * .6} 20`, big ? '#ffd3dd' : '#f3a3ba', 2.6);
  form(x, 'M-16 4C-17 -11 -9 -17 0 -17C9 -17 17 -11 16 4C12 1 10 7 5 3C2 7 -2 7 -5 3C-10 7 -12 1 -16 4Z', '#f8b4c8', '#d97b9b', '#ffe6ed');
  if (big) form(x, 'M-9 -14L-10 -24L-4 -18L0 -27L4 -18L10 -24L9 -14C4 -17 -4 -17 -9 -14Z', '#ffe066', '#d9a92f', '#fff7cf');
  dot(x, -5, -4, 1.9, '#5b1f3a'); dot(x, 5, -4, 1.9, '#5b1f3a'); line(x, 'M-2.500 0Q0 2 2.500 0', '#5b1f3a', 1.5);
}
const ART = {
  fry: sprite(20, x => { form(x, 'M-8 0L-17 -8C-15 -3 -15 3 -17 8Z', '#ffa24d', '#d8702b'); form(x, 'M-11 0C-7 -9 6 -10 13 0C6 10 -7 9 -11 0Z', '#ffa24d', '#d8702b', '#ffd19e'); eye(x, 6, -2, 2.8); }),
  crab: sprite(30, x => crab(x)), king: sprite(30, x => crab(x, true)),
  jelly: sprite(26, x => jelly(x)), queen: sprite(30, x => jelly(x, true)),
  needle: sprite(30, x => { form(x, 'M-16 0L-25 -7L-22 0L-25 7Z', '#b9d3d8', '#7a9aa6'); form(x, 'M-18 0C-10 -7 4 -7 12 -2L28 0L12 2C4 7 -10 7 -18 0Z', '#dcecee', '#8fb0ba', '#ffffff'); eye(x, 7, -1.500, 2.3); }),
  squid: sprite(28, x => { for (const a of [-8, -3, 3, 8]) line(x, `M${a} 6C${a * 1.500} 12 ${a * .6} 16 ${a * 1.400} 22`, '#8a5fae', 3.4);
    form(x, 'M0 -22C10 -14 12 -4 10 8L-10 8C-12 -4 -10 -14 0 -22Z', '#b98bd9', '#8a5fae', '#dcbdf0'); eye(x, -4, 1, 3.2); eye(x, 5, 1, 3.2); }),
  urchin: sprite(34, x => { let d = ''; for (let i = 0; i < 32; i++) { const a = i / 32 * TAU, r = i % 2 ? 17 : 29; d += (i ? 'L' : 'M') + (Math.cos(a) * r).toFixed(1) + ' ' + (Math.sin(a) * r).toFixed(1); }
    form(x, d + 'Z', '#6a2745', '#3f1430', '#a14d6c'); eye(x, -6, -2, 4); eye(x, 6, -2, 4); line(x, 'M-5 7L5 7', '#f8b4c8', 2); }),
  angler: sprite(46, x => { line(x, 'M8 -20C14 -38 30 -38 33 -25', '#2f4a4f', 3); dot(x, 33, -22, 6, '#fff3b0');
    form(x, 'M-24 2L-42 -13C-38 -4 -38 6 -42 17Z', '#3f6a6b', '#234447'); form(x, 'M-28 3C-24 -20 -4 -27 14 -21C24 -17 32 -8 33 -1L16 5L31 13C22 25 -20 28 -28 3Z', '#4d8080', '#27494c', '#7fb5b0');
    for (const [a, b, s] of [[29, 0, 1], [23, 2, 1], [27, 12, -1], [21, 9, -1]]) form(x, `M${a - 3} ${b}L${a} ${b + 7 * s}L${a + 2} ${b - 1 * s}Z`, '#fffdf3', '#c9d8d2'); eye(x, 11, -9, 5.5); form(x, 'M-8 6C-14 2 -20 6 -18 14C-14 14 -9 12 -8 6Z', '#3f6a6b', '#234447'); }),
  me: sprite(28, x => { form(x, 'M-15 -3C-19 -3 -19 14 -15 14L-9 14L-9 -3Z', '#f0694c', '#b33d2f'); form(x, 'M-9 2C-10 12 -8 20 -6 21L-1 21L0 15L2 21L7 21C9 14 9 8 8 2Z', '#e4d9bd', '#b7a47e');
    form(x, 'M-13 -7C-13 -16 -7 -21 0 -21C8 -21 14 -15 14 -7C14 1 8 5 0 5C-8 5 -13 1 -13 -7Z', '#e7b04a', '#b1762a', '#ffe0a0');
    dot(x, 4, -8, 8.6, '#8a5a1f'); dot(x, 4, -8, 6.8, '#0f3f49'); dot(x, 1.800, -10.500, 2.2, '#bff0ee'); for (const [a, b] of [[-8, -15], [-10, -4], [4, 3]]) dot(x, a, b, 1.3, '#8a5a1f'); }),
  mine: sprite(16, x => { form(x, 'M0 -13C6 -13 10 -3 10 3A10 9 0 0 1 -10 3C-10 -3 -6 -13 0 -13Z', '#5a2c2a', '#33161a', '#8d4a3f'); line(x, 'M-5 -3L-1 0L-3 5M3 -7L2 -2L6 1', '#ff8f4a', 2.2); }),
  tower: sprite(30, x => { line(x, 'M0 20L0 -14M0 8L-11 0L-11 -10M0 2L10 -5L10 -16M-11 -3L-17 -7M10 -8L16 -11', '#b8862a', 7); line(x, 'M0 20L0 -14M0 8L-11 0L-11 -10M0 2L10 -5L10 -16M-11 -3L-17 -7M10 -8L16 -11', '#ffe066', 4.4);
    for (const [a, b] of [[0, -16], [-11, -12], [10, -18], [-18, -8], [17, -12]]) dot(x, a, b, 3, '#fffbe0'); }),
  blade: sprite(20, x => form(x, 'M-3 -15C10 -13 14 0 6 14C6 4 2 -4 -3 -15Z', '#eef7f4', '#9dbbb8', '#ffffff')),
  spear: sprite(22, x => form(x, 'M-18 0L-6 -5L20 0L-6 5Z', '#cdf1ff', '#6cb9d8', '#ffffff')),
  bolt: sprite(16, x => { dot(x, 0, 0, 11, 'rgba(255,143,74,.35)'); dot(x, 0, 0, 7.5, '#ff8f4a'); dot(x, 1, -1, 4, '#fff0c9'); }),
  ink: sprite(14, x => { dot(x, 0, 0, 9, '#2a1440'); dot(x, 0, 0, 7, '#c07bf0'); dot(x, -1.500, -2, 2.6, '#f3e0ff'); }),
  pearl: sprite(9, x => { dot(x, 0, 0, 5, '#9fd8cf'); dot(x, -.5, -.6, 4, '#f4fffb'); }),
  pearl2: sprite(11, x => { dot(x, 0, 0, 7.5, '#e58fa6'); dot(x, -.8, -.9, 6, '#ffe3ea'); }),
  air: sprite(18, x => { dot(x, 0, 0, 14, 'rgba(190,240,245,.4)'); x.strokeStyle = '#e9ffff'; x.lineWidth = 2; x.beginPath(); x.arc(0, 0, 13, 0, TAU); x.stroke(); line(x, 'M0 -5V5M-5 0H5', '#ffffff', 3.4); }),
  pull: sprite(18, x => { line(x, 'M-7 -9V1A7 7 0 0 0 7 1V-9', '#c04334', 8); line(x, 'M-7 -9V1A7 7 0 0 0 7 1V-9', '#f0694c', 5.5); line(x, 'M-7 -10V-7M7 -10V-7', '#fffdf3', 5.5); }),
};
// sea-floor pieces
const FLOOR = [
  sprite(60, x => { for (const [a, b, w] of [[-30, -14, 44], [-8, 2, 52], [-38, 18, 40]]) line(x, `M${a} ${b}q${w / 4} -7 ${w / 2} 0t${w / 2} 0`, 'rgba(160,225,215,.13)', 3); }),
  sprite(46, x => { form(x, 'M-34 14C-32 -8 -14 -20 2 -16C20 -14 34 0 32 16C16 24 -20 24 -34 14Z', '#2b6a70', '#1a4a52', '#4b9296'); form(x, 'M10 20C12 8 24 4 34 10C40 14 40 22 36 25C26 28 16 27 10 20Z', '#337a7e', '#1f555c', '#5aa3a5'); }),
  sprite(50, x => { for (const [a, h, b] of [[-14, 62, 8], [-2, 78, -9], [10, 56, 7]]) line(x, `M${a} 36C${a + b} ${36 - h * .3} ${a - b} ${36 - h * .6} ${a + b * .6} ${36 - h}`, '#1f8a68', 7); line(x, 'M-2 36C-11 13 7 -11 -7 -42', '#3fb184', 2); }),
  sprite(44, x => { for (const w of [9, 5]) line(x, 'M0 30L0 0M0 16L-16 2L-16 -16M0 6L15 -6L15 -22M-16 -4L-26 -12M15 -12L25 -18M0 0L-3 -22', w === 9 ? '#9c3f56' : '#d9667f', w); }),
  sprite(30, x => { let d = ''; for (let i = 0; i < 10; i++) { const a = i / 10 * TAU - 1.3, r = i % 2 ? 8 : 20; d += (i ? 'L' : 'M') + (Math.cos(a) * r).toFixed(1) + ' ' + (Math.sin(a) * r).toFixed(1); } form(x, d + 'Z', '#c98a52', '#96602f', '#e9b27c'); }),
  sprite(40, x => { for (const [a, b, r] of [[-16, 6, 5], [-4, -8, 3], [9, 10, 7], [20, -4, 4]]) { dot(x, a + 1, b + 2, r, '#12434b'); dot(x, a, b, r, '#3a8286'); } }),
];
const hash = (x, y, k) => { let h = Math.imul(x, 374761393) ^ Math.imul(y, 668265263) ^ Math.imul(k, 974711); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };

function stamp(s, x, y, k = 1, flip = 1, rot = 0, white) {
  const h = s.half * k;
  if (flip === 1 && !rot) { g.drawImage(white ? s.w : s.c, x - h, y - h, h * 2, h * 2); return; }
  g.save(); g.translate(x, y); if (rot) g.rotate(rot); g.scale(flip, 1); g.drawImage(white ? s.w : s.c, -h, -h, h * 2, h * 2); g.restore();
}
const oval = (x, y, w) => { g.beginPath(); g.ellipse(x, y, w, w * .34, 0, 0, TAU); g.fill(); };
const disc = (x, y, r) => { g.beginPath(); g.arc(x, y, Math.max(0, r), 0, TAU); };

function draw(time) {
  const W = cv.width, H = cv.height, k = Z * DPR;
  g.setTransform(1, 0, 0, 1, 0, 0); g.globalAlpha = 1; g.fillStyle = '#1d6a70'; g.fillRect(0, 0, W, H);
  const s = S, px = s ? s.x : time * 14, py = s ? s.y : time * 5;
  const jolt = s && s.hurtT > 0 && !calm ? s.hurtT * 14 : 0;
  g.setTransform(k, 0, 0, k, W / 2 - (px + rnd(-jolt, jolt)) * k, H / 2 - (py + rnd(-jolt, jolt)) * k);
  const x0 = px - view.w / 2, y0 = py - view.h / 2, C = 190;
  for (let cx = Math.floor((x0 - 70) / C); cx <= (x0 + view.w + 70) / C; cx++) for (let cy = Math.floor((y0 - 70) / C); cy <= (y0 + view.h + 90) / C; cy++) {
    const a = hash(cx, cy, 1), i = a < .4 ? 0 : a < .55 ? 5 : a < .68 ? 1 : a < .82 ? 2 : a < .94 ? 3 : 4, f = FLOOR[i];
    stamp(f, (cx + hash(cx, cy, 2)) * C, (cy + hash(cx, cy, 3)) * C, .8 + hash(cx, cy, 4) * .6, hash(cx, cy, 5) < .5 ? -1 : 1);
  }
  if (s) world(s, time);
  g.setTransform(1, 0, 0, 1, 0, 0); g.drawImage(shade, 0, 0, W, H);
  if (s) { g.setTransform(k, 0, 0, k, W / 2 - px * k, H / 2 - py * k); over(s); }
}

function world(s, time) {
  for (const z of s.zones) { // whirlpool
    const R = z.c.st.radius, a = Math.min(1, z.life * 2, z.t * 4); g.globalAlpha = .34 * a; g.fillStyle = '#7fd4ec'; disc(z.x, z.y, R); g.fill();
    g.globalAlpha = .85 * a; g.strokeStyle = '#d8f7ff'; g.lineWidth = 3; g.lineCap = 'round';
    for (let i = 0; i < 4; i++) { g.beginPath(); for (let j = 0; j <= 12; j++) { const q = j / 12, b = i / 4 * TAU + z.t * 5 + q * 2.4, r = R * (.12 + .84 * q); g.lineTo(z.x + Math.cos(b) * r, z.y + Math.sin(b) * r); } g.stroke(); }
  }
  g.globalAlpha = 1;
  for (const m of s.mines) stamp(ART.mine, m.x, m.y, m.arm > 0 ? .7 : 1 + Math.sin(time * 6 + m.x) * .05);
  for (const q of s.gems) stamp(q.kind === 'xp' ? (q.v >= 5 ? ART.pearl2 : ART.pearl) : ART[q.kind], q.x, q.y, q.kind === 'xp' ? (q.v >= 12 ? 1.5 : 1) : 1 + Math.sin(time * 5) * .07);
  g.fillStyle = 'rgba(3,30,38,.35)'; for (const w of s.towers) oval(w.x, w.y + 20, 18); for (const w of s.towers) stamp(ART.tower, w.x, w.y, Math.min(1, w.t * 5) * (w.life < 1 ? .6 + .4 * w.life : 1));
  const x0 = s.x - view.w / 2 - 80, x1 = s.x + view.w / 2 + 80, y0 = s.y - view.h / 2 - 80, y1 = s.y + view.h / 2 + 80;
  const seen = s.en.filter(e => e.x > x0 && e.x < x1 && e.y > y0 && e.y < y1).sort((a, b) => a.y - b.y);
  g.fillStyle = 'rgba(3,30,38,.35)'; for (const e of seen) oval(e.x, e.y + e.r * .95, e.r * .8); oval(s.x, s.y + 21, 13);
  let me = false;
  for (const e of seen) {
    if (!me && e.y > s.y) { me = true; diver(s, time); }
    const aim = e.mode === 1 && (e.boss || e.kind === 'needle'), base = { king: 2.35, queen: 2.3, angler: 1.65 }[e.kind] || e.k;
    if (e.elite || aim) { g.strokeStyle = aim ? '#ff5a45' : '#ffe066'; g.lineWidth = aim ? 4 : 3; g.globalAlpha = aim ? .9 : .75; g.beginPath(); g.ellipse(e.x, e.y + e.r * .8, e.r * 1.15, e.r * .5, 0, 0, TAU); g.stroke(); g.globalAlpha = 1; }
    if (aim) { g.globalAlpha = .28; g.lineWidth = e.r * 1.2; g.lineCap = 'round'; g.beginPath(); g.moveTo(e.x, e.y); g.lineTo(e.x + e.vx * (e.boss ? 290 : 160), e.y + e.vy * (e.boss ? 290 : 160)); g.stroke(); g.globalAlpha = 1; }
    const bob = calm ? 0 : Math.sin(e.t * 7) * 1.6, sq = e.kind === 'jelly' || e.kind === 'queen' ? 1 + Math.sin(e.t * 3) * .07 : 1;
    stamp(ART[e.kind], e.x + (aim ? rnd(-1.5, 1.5) : 0), e.y + bob, base * sq, e.dir < 0 ? -1 : 1, 0, e.flash > 0);
    if (e.burnT > 0) { g.fillStyle = '#ffb066'; disc(e.x + Math.sin(time * 9 + e.t) * e.r * .5, e.y - e.r * .7 - (time * 30 + e.t * 40) % 12, 3); g.fill(); }
    if (e.slow > 0) { g.strokeStyle = '#bdeeff'; g.lineWidth = 2; g.globalAlpha = .8; g.beginPath(); g.arc(e.x, e.y, e.r + 2, .3, 1.9); g.stroke(); g.globalAlpha = 1; }
    if (e.shockT > 0) { g.strokeStyle = '#ffe066'; g.lineWidth = 2; g.beginPath(); const a = Math.floor(time * 14 + e.t * 9) * 1.7; g.moveTo(e.x + Math.cos(a) * e.r, e.y + Math.sin(a) * e.r); g.lineTo(e.x + Math.cos(a + .5) * e.r * .6, e.y + Math.sin(a + .5) * e.r * .6); g.lineTo(e.x + Math.cos(a + .9) * e.r * 1.1, e.y + Math.sin(a + .9) * e.r * 1.1); g.stroke(); }
    if (e.elite) { g.fillStyle = '#0b2f36'; g.fillRect(e.x - 22, e.y - e.r - 14, 44, 5); g.fillStyle = '#ffe066'; g.fillRect(e.x - 21, e.y - e.r - 13, 42 * Math.max(0, e.hp / e.maxHp), 3); }
  }
  if (!me) diver(s, time);
  for (const c of casters) if (c.id === 'blades') for (let i = 0; i < c.st.count; i++) { const [x, y, a] = bladeAt(c, i); stamp(ART.blade, x, y, Math.sqrt(c.st.areaMul), 1, a + time * 9); }
}
function diver(s, time) {
  const moving = input.x || input.y;
  stamp(ART.me, s.x, s.y + (moving && !calm ? Math.sin(time * 11) * 2 : 0), 1, s.face, 0, s.hurtT > .12);
}

const EL = { heat: '#ff8f4a', cold: '#8fdcf5', shock: '#ffe066', phys: '#f3f7f4' };
function over(s) { // above the dark water, so shots stay bright
  for (const f of s.fx) {
    const q = f.t / f.d; g.globalAlpha = 1 - q;
    if (f.k === 'pop') { g.strokeStyle = '#e9fffb'; g.lineWidth = 2; for (let i = 0; i < 4; i++) { const a = i * 1.7 + f.x; disc(f.x + Math.cos(a) * f.r * (.4 + q), f.y + Math.sin(a) * f.r * (.4 + q) - q * 14, 2 + (1 - q) * 3); g.stroke(); } }
    else if (f.k === 'boom') { g.fillStyle = EL[f.el]; g.globalAlpha = .42 * (1 - q); disc(f.x, f.y, f.r * (.5 + .5 * Math.sqrt(q))); g.fill(); g.globalAlpha = 1 - q; g.strokeStyle = EL[f.el]; g.lineWidth = 5 * (1 - q) + 1; g.stroke(); }
    else if (f.k === 'ring') { g.strokeStyle = '#f3f7f4'; for (const [m, w] of [[1, 7], [.78, 3]]) { g.lineWidth = w * (1 - q) + 1; disc(f.x, f.y, f.r * m * Math.sqrt(q)); g.stroke(); } }
    else if (f.k === 'zap') for (const [c, w] of [['#e0a92a', 6], ['#fffbd6', 2.4]]) {
      g.strokeStyle = c; g.lineWidth = w; g.lineJoin = 'round'; g.beginPath(); g.moveTo(...f.pts[0]);
      for (let i = 1; i < f.pts.length; i++) { const [a, b] = f.pts[i - 1], [x, y] = f.pts[i], n = 4, L = Math.hypot(x - a, y - b) || 1; for (let j = 1; j <= n; j++) { const o = j < n ? Math.sin(f.seed + i * 7 + j * 5) * 11 : 0; g.lineTo(a + (x - a) * j / n - (y - b) / L * o, b + (y - b) * j / n + (x - a) / L * o); } }
      g.stroke();
    }
  }
  g.globalAlpha = 1;
  for (const p of s.pr) p.c.id === 'spear' ? stamp(ART.spear, p.x, p.y, 1, 1, p.a) : p.c.id === 'tower' ? stamp(ART.spark, p.x, p.y, 1, 1, p.a) : stamp(ART.bolt, p.x, p.y);
  for (const b of s.eb) stamp(ART.ink, b.x, b.y);
  g.fillStyle = '#0b2f36'; g.fillRect(s.x - 20, s.y + 29, 40, 6); g.fillStyle = s.hp / s.maxHp < .35 ? '#ff5a45' : '#7fe0b0'; g.fillRect(s.x - 19, s.y + 30, 38 * s.hp / s.maxHp, 4);
  g.textAlign = 'center'; g.lineJoin = 'round';
  for (const t of s.txt) { // k: 0 hit, 1 player hurt, 2 critical, 3 heal
    const q = t.t / .7; g.globalAlpha = q < .6 ? 1 : (1 - q) / .4; g.font = `700 ${t.k === 2 ? 21 : t.k ? 18 : 14}px ${FONT}`; g.strokeStyle = 'rgba(4,28,36,.85)'; g.lineWidth = 3.5; g.fillStyle = ['#ffffff', '#ff8a78', '#ffe066', '#9df0c3'][t.k];
    g.strokeText(t.text, t.x, t.y - q * 26); g.fillText(t.text, t.x, t.y - q * 26);
  }
  g.globalAlpha = 1;
}
ART.spark = sprite(16, x => { line(x, 'M-11 0L-4 -4L0 4L6 -3L11 0', '#e0a92a', 5); line(x, 'M-11 0L-4 -4L0 4L6 -3L11 0', '#fffbd6', 2.2); });

// ---------- the picture on the first screen: a diver's lamp, a school of fish, and what waits below ----------
function poster(c) {
  const w = c.clientWidth, h = c.clientHeight; if (!w || !h) return;
  c.width = w * DPR; c.height = h * DPR; const x = c.getContext('2d'), k = h / 190;
  x.setTransform(DPR, 0, 0, DPR, 0, 0);
  const sea = x.createLinearGradient(0, 0, 0, h); sea.addColorStop(0, '#2b8a8c'); sea.addColorStop(1, '#0d3f47'); x.fillStyle = sea; x.fillRect(0, 0, w, h);
  const put = (s, a, b, m, flip = 1, al = 1) => { x.save(); x.globalAlpha = al; x.translate(a, b); x.scale(flip * k, k); const q = s.half * m; x.drawImage(s.c, -q, -q, q * 2, q * 2); x.restore(); };
  const hill = (y, a, f) => { x.fillStyle = f; x.beginPath(); x.moveTo(0, h); for (let i = 0; i <= w; i += 12) x.lineTo(i, h * y + Math.sin(i / 74 + a) * 9 * k + Math.sin(i / 31 + a) * 3 * k); x.lineTo(w, h); x.fill(); };
  hill(.7, 1, '#19626a'); for (let i = 0; i * 118 < w; i++) put(FLOOR[2], 40 + i * 118 * k + hash(i, 2, 9) * 40, h * .72, 1.1, i % 2 ? 1 : -1, .55);
  const dx = w * .36, dy = h * .36, ax = w - 92 * k, ay = h * .47; // lamp beam from the diver to the angler
  const beam = x.createLinearGradient(dx, 0, ax, 0); beam.addColorStop(0, 'rgba(255,243,176,.55)'); beam.addColorStop(1, 'rgba(255,243,176,0)');
  x.fillStyle = beam; x.beginPath(); x.moveTo(dx + 10 * k, dy - 8 * k); x.lineTo(ax + 30 * k, ay - 92 * k); x.lineTo(ax + 30 * k, ay + 76 * k); x.fill();
  hill(.84, 3, '#0f4a52'); if (w > 520) put(FLOOR[3], w * .56, h * .86, 1.1); put(FLOOR[1], w * .76, h * .98, 1.2); put(FLOOR[2], w * .97, h * .86, 1.3);
  put(ART.angler, ax, ay, 2, -1); put(ART.me, dx, dy, 1.7);
  for (const [a, b, m] of [[.52, .22, 1.1], [.56, .36, 1], [.6, .2, .9], [.63, .42, 1.1], [.49, .5, .9]]) put(ART.fry, w * a, h * b, m, -1);
  if (w > 520) { put(ART.jelly, w * .12, h * .24, 1.3); put(ART.jelly, w * .2, h * .42, .9, -1); }
  put(ART.crab, w * .68, h * .84, 1.1, -1);
}
