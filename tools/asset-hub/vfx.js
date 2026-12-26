// Automon asset hub: effects tab (owner set 411zh, A4 B1 C3 D2). Plays the approved fight effects picture by picture on two grounds
// (plain dark / the real arena); view only, nothing here is saved to hub.json. Loaded before app.js; uses its globals at call time (h, ui).
// Pictures: art/hub/files/_vfx/<id>/<bg>_NNN.webp + <bg>.json, 60 a second at fight speed x1, recorded by vfx/rec.sh (README "Effects tab").
'use strict';

const VFX_FPS = 60, VFX_STILLS = 12;
const VFX_BG = [['plain', 'พื้นเข้ม'], ['arena', 'สนามจริง']];
const VFX_SPEED = [[1, 'ปกติ'], [0.5, 'ช้า 2 เท่า'], [0.25, 'ช้า 4 เท่า'], [0.1, 'ช้า 10 เท่า']];
const vfx = { list: null, id: null, bg: 'plain', speed: 1, loop: true, on: !matchMedia('(prefers-reduced-motion: reduce)').matches, sheet: false, pos: 0, set: null, key: '', job: 0, note: '', ui: null };

const vfxNow = () => vfx.list?.find((e) => e.id === vfx.id) || null;
const vfxTake = () => vfxNow()?.bg[vfx.bg] || null;
const vfxFrame = () => Math.min((vfxTake()?.n || 1) - 1, Math.max(0, Math.floor(vfx.pos)));

async function vfxLoad() { // all pictures of one effect on one ground; the older set is let go first (about 260 MB for a big strike)
  const e = vfxNow(), take = vfxTake(), key = `${vfx.id}/${vfx.bg}`;
  if (!take || vfx.key === key) return;
  const my = ++vfx.job, got = new Array(take.n), todo = got.map(() => 0);
  vfx.key = key; vfx.note = 'กำลังโหลด'; vfxPaint();
  if (vfx.set) for (const p of vfx.set) p?.close();
  vfx.set = null;
  let next = 0, done = 0;
  try {
    await Promise.all(Array.from({ length: 6 }, async () => {
      while (my === vfx.job && next < todo.length) {
        const i = next++, r = await fetch(`/f/hub/_vfx/${e.id}/${vfx.bg}_${String(i).padStart(3, '0')}.webp`);
        if (!r.ok) throw new Error('picture ' + i);
        const p = await createImageBitmap(await r.blob());
        if (my !== vfx.job) { p.close(); return; }
        got[i] = p; done++;
        vfx.note = `กำลังโหลด ${Math.round(done / take.n * 100)}%`; vfxText();
      }
    }));
  } catch {
    if (my !== vfx.job) return;
    vfx.job++; // the other loaders stop, so the message below stays
    for (const p of got) p?.close();
    vfx.key = ''; vfx.note = 'โหลดภาพไม่ครบ กดเอฟเฟกต์นี้อีกครั้ง'; vfxPaint(); return;
  }
  if (my !== vfx.job) { for (const p of got) p?.close(); return; }
  vfx.set = got; vfx.note = ''; vfxPaint();
}

function vfxTime(i, take, strike) { // seconds from the moment the hit lands / the effect starts
  const s = (i - take.hit) / VFX_FPS, w = strike ? 'โดน' : 'เริ่ม';
  return i === take.hit ? (strike ? 'จังหวะที่โดน' : 'จังหวะที่เริ่ม') : `${s < 0 ? 'ก่อน' : 'หลัง'}${w} ${Math.abs(s).toFixed(2)} วินาที`;
}
const vfxStrike = (take) => take.hit > 10; // a run comes before the hit

function vfxText() {
  const u = vfx.ui, take = vfxTake();
  if (!u?.time.isConnected || !take) return;
  u.time.textContent = vfx.note || vfxTime(vfxFrame(), take, vfxStrike(take));
}

function vfxDraw() {
  const u = vfx.ui, i = vfxFrame();
  if (!u || !vfx.set || u.shown === i) return;
  u.shown = i; u.ctx.drawImage(vfx.set[i], 0, 0); u.bar.value = String(i); vfxText();
}

function vfxPaint() { // everything that follows the state; the buttons keep their places
  const u = vfx.ui, take = vfxTake();
  if (!u?.root.isConnected || !take) return;
  if (u.canvas.width !== take.w || u.canvas.height !== take.h) { u.canvas.width = take.w; u.canvas.height = take.h; }
  u.shown = -1; u.bar.max = String(take.n - 1);
  u.mark.style.setProperty('--at', String(take.hit / (take.n - 1)));
  u.play.textContent = vfx.on ? 'หยุด' : 'เล่น';
  u.loop.classList.toggle('is-on', vfx.loop); u.loop.setAttribute('aria-checked', String(vfx.loop));
  for (const [b, on] of u.picks) { const v = on(); b.classList.toggle('on', v); b.setAttribute('aria-pressed', String(v)); }
  u.player.hidden = vfx.sheet; u.sheet.hidden = !vfx.sheet;
  vfxFit(); vfxDraw(); vfxText();
  if (vfx.sheet) vfxSheet();
}

function vfxFit() { // whole-number sizes only when there is room, so the pixel art stays sharp
  const u = vfx.ui, take = vfxTake();
  if (!u || !take || !u.stage.clientWidth) return;
  const s = Math.min(u.stage.clientWidth / take.w, u.stage.clientHeight / take.h), k = s >= 1 ? Math.floor(s) : s;
  u.canvas.style.width = `${take.w * k}px`; u.canvas.style.height = `${take.h * k}px`;
}

function vfxMoments(take) { // start, half way to the hit, the hit, then closer together right after it
  const last = take.n - 1, left = VFX_STILLS - 3, out = [0, Math.round(take.hit / 2), take.hit];
  for (let i = 1; i <= left; i++) out.push(take.hit + Math.round((last - take.hit) * (i / left) ** 1.4));
  return [...new Set(out)];
}

function vfxSheet() {
  const u = vfx.ui, take = vfxTake();
  if (!vfx.set) { u.sheet.replaceChildren(h('p', { class: 'dim' }, vfx.note)); return; }
  u.sheet.replaceChildren(...vfxMoments(take).map((i) => {
    const c = h('canvas', { width: take.w, height: take.h });
    c.getContext('2d').drawImage(vfx.set[i], 0, 0);
    return h('button', { class: 'vfxstill', 'data-i': i, onclick: () => { vfx.pos = i; vfx.on = false; vfx.sheet = false; vfxPaint(); } }, c, h('span', {}, vfxTime(i, take, vfxStrike(take))));
  }));
}

function vfxPlay(on) {
  const take = vfxTake();
  if (on && take && vfxFrame() >= take.n - 1) vfx.pos = 0;
  vfx.on = on; vfxPaint();
}
function vfxStep(d) { const take = vfxTake(); if (!take) return; vfx.on = false; vfx.pos = (vfxFrame() + d + take.n) % take.n; vfxPaint(); }
function vfxRestart() { vfx.pos = 0; vfx.on = true; vfxPaint(); }
function vfxOpen(id) { vfx.id = id; vfxRestart(); vfxLoad(); } // a press on a name always plays it from the front

function vfxLoop(u) {
  let last = performance.now();
  const tick = (now) => {
    if (!u.root.isConnected || vfx.ui !== u) return; // another tab is open
    const d = Math.min(0.1, (now - last) / 1000), take = vfxTake(); last = now;
    if (vfx.on && vfx.set && !vfx.sheet && take) {
      vfx.pos += d * VFX_FPS * vfx.speed;
      if (vfx.pos >= take.n) { if (vfx.loop) vfx.pos = 0; else { vfx.pos = take.n - 1; vfx.on = false; vfxPaint(); } }
      vfxDraw();
    }
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}

function renderVfx(m) {
  if (!vfx.list) {
    m.append(h('p', { class: 'dim' }, 'กำลังเปิดรายการเอฟเฟกต์'));
    fetch('/api/vfx').then((r) => { if (!r.ok) throw new Error(String(r.status)); return r.json(); }).then((j) => { vfx.list = j.items; if (ui.tab === 'vfx') render(); })
      .catch(() => { if (ui.tab === 'vfx') m.replaceChildren(h('p', { class: 'bad' }, 'เปิดรายการเอฟเฟกต์ไม่ได้ ให้เปิด Hub ใหม่แล้วลองอีกครั้ง')); });
    return;
  }
  if (!vfx.list.length) { m.append(h('p', { class: 'dim' }, 'ยังไม่มีภาพเอฟเฟกต์ในเครื่องนี้ บอก Claude ให้อัดภาพเอฟเฟกต์ใหม่')); return; }
  if (!vfxNow()) vfx.id = vfx.list[0].id;
  const picks = [], pick = (label, on, go, attrs) => { const b = h('button', { ...attrs, onclick: go }, label); picks.push([b, on]); return b; };
  const seg = (name, list, get, put) => h('span', { class: 'seg vfxseg', role: 'group', 'aria-label': name }, list.map(([v, l]) => pick(l, () => get() === v, () => put(v), { 'data-v': v })));
  const groups = [...new Set(vfx.list.map((e) => e.group))];
  const list = h('div', { class: 'vfxlist' }, groups.map((g) => h('section', {}, h('h3', {}, g),
    h('div', { class: 'vfxnames' }, vfx.list.filter((e) => e.group === g).map((e) => pick(e.name, () => vfx.id === e.id, () => vfxOpen(e.id), { 'data-id': e.id }))))));
  const canvas = h('canvas', { role: 'img', 'aria-label': 'ภาพเอฟเฟกต์' }), stage = h('div', { class: 'vfxstage' }, canvas);
  const bar = h('input', { type: 'range', min: 0, max: 1, value: 0, 'aria-label': 'เวลาในเอฟเฟกต์', oninput: (e) => { vfx.on = false; vfx.pos = Number(e.target.value); vfxPaint(); } });
  const mark = h('i', { class: 'vfxmark' }), time = h('output', { class: 'vfxtime' });
  const play = h('button', { class: 'vfxplay', onclick: () => vfxPlay(!vfx.on) });
  const loop = h('button', { class: 'switch', role: 'switch', onclick: () => { vfx.loop = !vfx.loop; vfxPaint(); } }, h('span', { class: 'knob' }), 'เล่นวน');
  const player = h('div', {}, stage,
    h('div', { class: 'vfxbar' }, h('div', { class: 'vfxtrack' }, mark, bar), time),
    h('div', { class: 'vfxctl' },
      h('span', { class: 'row' }, h('button', { onclick: vfxRestart }, 'เริ่มใหม่'), h('button', { 'aria-label': 'ถอย 1 ภาพ', onclick: () => vfxStep(-1) }, '◀'), play, h('button', { 'aria-label': 'ไป 1 ภาพ', onclick: () => vfxStep(1) }, '▶')),
      seg('ความเร็ว', VFX_SPEED, () => vfx.speed, (v) => { vfx.speed = v; vfxPaint(); }), loop));
  const sheet = h('div', { class: 'vfxsheet' });
  const root = h('div', { class: 'vfx' }, list, h('div', { class: 'vfxmain' },
    h('div', { class: 'vfxtop' }, seg('พื้นหลัง', VFX_BG, () => vfx.bg, (v) => { vfx.bg = v; vfxPaint(); vfxLoad(); }),
      seg('มุมมอง', [['play', 'เล่น'], ['sheet', 'เรียงภาพ']], () => (vfx.sheet ? 'sheet' : 'play'), (v) => { vfx.sheet = v === 'sheet'; vfxPaint(); })), player, sheet));
  m.append(root);
  const u = vfx.ui = { root, canvas, ctx: canvas.getContext('2d'), stage, bar, mark, time, play, loop, picks, player, sheet, shown: -1 };
  new ResizeObserver(() => { if (vfx.ui === u) vfxFit(); }).observe(stage);
  vfxPaint(); vfxLoad(); vfxLoop(u);
}

// space = play / stop, arrows = one picture, Home = from the start. Space belongs to the player here also when a button was just clicked (Enter presses buttons)
addEventListener('keydown', (e) => {
  if (ui.tab !== 'vfx' || !vfx.ui?.root.isConnected || vfx.sheet || e.ctrlKey || e.altKey || e.metaKey || document.querySelector('dialog[open]')) return;
  if (e.target.matches?.('input:not([type=range]), textarea, select')) return;
  const go = { ' ': () => { if (!e.repeat) vfxPlay(!vfx.on); }, ArrowLeft: () => vfxStep(-1), ArrowRight: () => vfxStep(1), Home: vfxRestart }[e.key];
  if (go) { e.preventDefault(); go(); }
});
addEventListener('keyup', (e) => { if (e.key === ' ' && ui.tab === 'vfx' && !vfx.sheet && e.target.matches?.('button')) e.preventDefault(); });
