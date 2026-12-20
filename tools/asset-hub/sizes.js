// Automon asset hub: size page (owner set 393, A1 B2). Every creature x form in one row per tribe, at true relative size on one
// ground line; the only thing edited here is the size (items[ID].scale / scale3). Feet, shadow and facing are READ from the shadow
// tab (same picture: shadowSource, same maths: drawUnitShadow). Loaded before app.js; uses its globals at call time.
'use strict';

const SZ_COLS = 8, SZ_COL = 236;      // strip units = screen px of the 1920x1061 battle view, so k here = k in Godot
const SZ_STEP = 0.1, SZ_MIN = 0.25, SZ_MAX = 8;
const szCache = new Map();            // round id + facing -> { v, w, h, r, top } (v = whole first frame, as shown)

function sizeViewSeg() {
  return h('span', { class: 'seg sizeview' }, [['all', 'ทุกตัว'], ['field', 'ดูในสนาม 6 ตัว']].map(([v, l]) => h('button', {
    class: (ui.sizeView || 'all') === v ? 'on' : '', 'aria-pressed': String((ui.sizeView || 'all') === v), onclick: () => { ui.sizeView = v; render(); } }, l)));
}

async function szSprite(it, f) { // the picture the shadow tab works on (first frame)
  const r = shadowSource(it, f);
  if (!r || !isImage(r.file)) return null;
  const mir = mirrorOf(r), key = r.id + (mir ? '<' : '>');
  if (!szCache.has(key)) szCache.set(key, loadImg(r.file).then((img) => {
    const c = r.slot === 'frames' && r.meta ? keyed(img, ...sheetFrame(img, r.meta, 0)) : keyed(img), v = mir ? mirrorCanvas(c) : c;
    const p = v.getContext('2d').getImageData(0, 0, v.width, v.height).data;
    let top = 0; find: for (; top < v.height; top++) for (let x = 0; x < v.width; x++) if (p[(top * v.width + x) * 4 + 3] > 8) break find;
    return { v, w: v.width, h: v.height, r, mir, top };
  }).catch(() => null));
  return szCache.get(key);
}

// shadow-tab values in the shown view. other = saved on another picture: the shadow tab then looks for the feet again, so do we
function szShadow(it, f, s) {
  const d = it[fk('shadow', f)], def = JSON.parse(JSON.stringify(SHADOW_DEFAULT));
  const linked = d && Array.isArray(d.feet) && (d.round === s.r.id || (Array.isArray(d.size) && d.size[0] === s.w && d.size[1] === s.h));
  if (!linked) return { ...def, ...(d || {}), cast: { ...def.cast, ...(d?.cast || {}) }, feet: guessFeet(s.v), other: true };
  const own = framesOn() && sameSheet(it, d.round, s.r) && d.frames?.[0], feet = own?.feet || d.feet;
  return { ...d, cast: { ...def.cast, ...(d.cast || {}), ...(own?.cast || {}) }, feet: [s.mir ? 1 - feet[0] : feet[0], feet[1]] };
}

const szNum = (it) => Number(String(it.id).split('-')[1]) || 0;
const szK = (it, f, s) => { const c = it[fk('scale', f)]; return c && Number.isFinite(c.k) ? c.k : teamDefaultK(s ? s.h : 180); };

function renderSizes(m) {
  const t = teamCfg(), big = ui.sizeZoom !== 'small';
  const chars = Object.values(hub.items).filter((it) => it.kind === 'character' && !it.boss);
  const strips = []; // { cv, f, its, sprs, cells, up, down }
  let bg = null, lastKey = '', lastT = 0;

  const undoBtn = h('button', { title: 'Ctrl+Z', onclick: () => undo() }, 'ย้อนกลับ'), redoBtn = h('button', { title: 'Ctrl+Y', onclick: () => redo() }, 'ทำซ้ำ');
  const syncUndo = () => { undoBtn.disabled = !teamUndo.length; redoBtn.disabled = !teamRedo.length; };
  function undo() { if (!teamUndo.length) { toast('ไม่มีอะไรให้ย้อนกลับ'); return; } teamRedo.push(teamSnap()); teamRestore(teamUndo.pop()); lastKey = ''; refresh(); saveSoon(); toast('ย้อนกลับแล้ว'); }
  function redo() { if (!teamRedo.length) { toast('ไม่มีอะไรให้ทำซ้ำ'); return; } teamUndo.push(teamSnap()); teamRestore(teamRedo.pop()); lastKey = ''; refresh(); saveSoon(); toast('ทำซ้ำแล้ว'); }
  teamApi = { undo, redo, nudge: () => false, rotate: () => false };

  function setK(st, i, v) {
    const it = st.its[i], s = st.sprs[i]; if (!s || !Number.isFinite(v)) return;
    const k = +Math.min(SZ_MAX, Math.max(SZ_MIN, v)).toFixed(2), key = it.id + st.f, now = Date.now();
    if (k === szK(it, st.f, s) && it[fk('scale', st.f)]) { syncCell(st, i); return; }
    if (key !== lastKey || now - lastT > 800) teamPush(); // one undo step per run of presses on one creature
    lastKey = key; lastT = now;
    it[fk('scale', st.f)] = { k, size: [s.w, s.h], round: s.r.id };
    syncCell(st, i); syncUndo(); drawStrip(st); saveSoon();
  }
  const step = (st, i, d) => setK(st, i, Math.round((szK(st.its[i], st.f, st.sprs[i]) + d) * 100) / 100);

  function holdBtn(st, i, d, label, aria) { // press = one step, hold = keeps going
    let t1 = 0, t2 = 0;
    const stop = () => { clearTimeout(t1); clearInterval(t2); };
    return h('button', { class: 'szb', 'aria-label': aria,
      onpointerdown: (e) => { if (e.button) return; stop(); step(st, i, d); t1 = setTimeout(() => { t2 = setInterval(() => { if (!document.contains(e.target)) { stop(); return; } step(st, i, d); }, 90); }, 400); },
      onpointerup: stop, onpointerleave: stop, onpointercancel: stop,
      onclick: (e) => { if (e.detail === 0) step(st, i, d); } }, label); // keyboard press
  }
  function cell(st, i) {
    const it = st.its[i], who = `${it.id} ${it.name || ''} ร่าง ${st.f}`;
    const inp = h('input', { class: 'szn', type: 'text', inputmode: 'decimal', 'aria-label': `ขนาด ${who}`,
      onfocus: (e) => e.target.select(), onchange: (e) => { const v = Number(e.target.value.replace(',', '.')); if (Number.isFinite(v) && v > 0) setK(st, i, v); syncCell(st, i); },
      onkeydown: (e) => { if (e.key === 'Enter') e.target.blur(); if (e.key === 'ArrowUp' || e.key === 'ArrowDown') { e.preventDefault(); step(st, i, e.key === 'ArrowUp' ? SZ_STEP : -SZ_STEP); } } });
    const warn = h('button', { class: 'szwarn', hidden: true, title: `เงาของ ${who} ตั้งไว้กับภาพอื่น กดเพื่อเปิดหน้าเงา`, onclick: () => { ui.tab = 'chars'; ui.form = st.f; ui.step = 'shadow'; openItem(it.id); } }, 'เงาไม่ตรงภาพ');
    const el = h('div', { class: 'szcell' }, warn, h('div', { class: 'szname', title: who }, h('b', {}, it.id), h('span', {}, it.name || '')),
      h('div', { class: 'szctl' }, holdBtn(st, i, -SZ_STEP, '−', `ลดขนาด ${who}`), inp, holdBtn(st, i, SZ_STEP, '+', `เพิ่มขนาด ${who}`)));
    return { el, inp, warn };
  }
  function syncCell(st, i) {
    const c = st.cells[i], it = st.its[i], s = st.sprs[i];
    if (document.activeElement !== c.inp || s) c.inp.value = s ? szK(it, st.f, s).toFixed(2).replace(/0$/, '') : '';
    c.el.classList.toggle('unset', !!s && !it[fk('scale', st.f)]); c.inp.title = s && !it[fk('scale', st.f)] ? 'ยังไม่ได้ตั้งขนาด ใช้ค่าเริ่มต้นอยู่' : '';
    c.el.classList.toggle('nopic', !s); for (const b of c.el.querySelectorAll('.szctl > *')) b.disabled = !s;
    c.warn.hidden = !(s && szShadow(it, st.f, s).other);
  }

  function layout(st) { // strip height: room for the tallest creature and the longest shadow now + growth, so the buttons under it stay put
    let up = 150, down = 40;
    const D = sunDir(), kq = Math.sin((hub.settings.camPitch || 40) * Math.PI / 180);
    st.its.forEach((it, i) => { const s = st.sprs[i]; if (!s) return; const sd = szShadow(it, st.f, s), k = szK(it, st.f, s), hgt = (sd.feet[1] * s.h - s.top) * k;
      up = Math.max(up, hgt); down = Math.max(down, hgt * (sd.cast.len ?? 1) * SUN_REACH * D.z * kq); });
    st.up = Math.round(up * 1.12 + 14); st.down = Math.round(down + 16);
    if (!big) for (const o of strips) if (o !== st && o.tr === st.tr && o.up) { // small: both forms sit side by side = one ground line, one height
      const u = Math.max(o.up, st.up), d = Math.max(o.down, st.down), redo = u !== o.up || d !== o.down; st.up = u; st.down = d;
      if (redo) { o.up = u; o.down = d; o.cv.height = u + d; drawStrip(o); }
    }
    st.cv.height = st.up + st.down;
  }
  function drawStrip(st) {
    const g = st.cv.getContext('2d'), W = st.cv.width, H = st.cv.height, kq = Math.sin((hub.settings.camPitch || 40) * Math.PI / 180);
    g.setTransform(1, 0, 0, 1, 0, 0); g.imageSmoothingEnabled = true;
    if (t.showBg && bg) g.drawImage(bg, (TEAM_W - W) / 2, Math.round(TEAM_SLOTS[1][1] * TEAM_H) - st.up, W, H, 0, 0, W, H); // the stone floor where the front row stands
    else { g.fillStyle = '#8b8a82'; g.fillRect(0, 0, W, H); }
    g.fillStyle = 'rgba(255,255,255,.28)'; g.fillRect(0, st.up, W, 2); // the shared ground line
    const ps = st.its.map((it, i) => { const s = st.sprs[i]; return s && { s, k: szK(it, st.f, s), sd: szShadow(it, st.f, s), x: (i + 0.5) * SZ_COL }; });
    for (const p of ps) if (p) drawUnitShadow(g, p.s.v, p.sd, { x: p.x, y: st.up }, p.s.w * p.k, p.s.h * p.k, p.s.h * p.k * TILE / SPR_H, kq); // shadows first, so none covers a creature
    g.imageSmoothingEnabled = false;
    for (const p of ps) if (p) g.drawImage(p.s.v, Math.round(p.x - p.sd.feet[0] * p.s.w * p.k), Math.round(st.up - p.sd.feet[1] * p.s.h * p.k), Math.round(p.s.w * p.k), Math.round(p.s.h * p.k));
  }
  function grew(st) { // a creature outgrew its strip: make room only after the pointer has left it (buttons never move under a press)
    if (!st.up) return;
    layout(st); drawStrip(st);
  }
  function refresh() { for (const st of strips) { st.its.forEach((_, i) => syncCell(st, i)); drawStrip(st); } syncUndo(); }

  const wall = h('div', { class: 'szwall ' + (big ? 'big' : 'small') });
  for (const [tr, th] of TRIBES) {
    const its = chars.filter((it) => it.tribe === tr).sort((a, b) => szNum(a) - szNum(b)); if (!its.length) continue;
    const sec = h('section', { class: 'sztribe', style: `--tribe: var(--${tr})`, 'data-t': tr }, h('h3', {}, th));
    for (const f of [1, 3]) for (let o = 0; o < its.length; o += SZ_COLS) {
      const st = { f, tr, its: its.slice(o, o + SZ_COLS), sprs: [], cells: [] };
      st.cv = h('canvas', { class: 'szcv', width: SZ_COLS * SZ_COL, height: 300, role: 'img', 'aria-label': `${th} ร่าง ${f}` });
      st.cells = st.its.map((_, i) => cell(st, i));
      sec.append(h('div', { class: 'szstrip', onpointerleave: () => grew(st) }, h('div', { class: 'szform' }, `ร่าง ${f}`), h('div', { class: 'szrow' }, st.cv, h('div', { class: 'szcells' }, st.cells.map((c) => c.el)))));
      strips.push(st);
    }
    wall.append(sec);
  }
  m.append(h('div', { class: 'row szhead' }, h('h2', {}, 'ปรับขนาด'), sizeViewSeg(), h('span', { class: 'sp' }),
    h('span', { class: 'seg' }, [['big', 'ภาพใหญ่'], ['small', 'ภาพเล็ก']].map(([v, l]) => h('button', { class: big === (v === 'big') ? 'on' : '', 'aria-pressed': String(big === (v === 'big')), onclick: () => { ui.sizeZoom = v; render(); } }, l))),
    h('button', { class: 'switch' + (t.showBg ? ' is-on' : ''), role: 'switch', 'aria-checked': String(t.showBg), onclick: () => { t.showBg = !t.showBg; saveSoon(); render(); } }, h('span', { class: 'knob' }), 'ฉากหลัง'), undoBtn, redoBtn),
  h('p', { class: 'small dim' }, 'กด − หรือ + ใต้ตัวละครเพื่อย่อหรือขยาย กดค้างได้ · เงาและจุดยืนมาจากหน้าเงา · บันทึกเอง · เสร็จแล้วกด "ส่งค่าเข้า Godot" ด้านบน'), wall);
  syncUndo();
  const bgP = loadImg(TEAM_BG).catch(() => loadImg(TEAM_BG_OLD)).then((i) => { bg = i; }).catch(() => {});
  for (const st of strips) Promise.all([bgP, ...st.its.map(async (it, i) => { st.sprs[i] = await szSprite(it, st.f); })]).then(() => { if (!st.cv.isConnected) return; layout(st); st.its.forEach((_, i) => syncCell(st, i)); drawStrip(st); });
}
