// Automon asset hub: size page (owner set 393, A1 B2). Every creature x form in one row per tribe, at true relative size on one
// ground line; the only thing edited here is the size (items[ID].scale / scale3). Feet, shadow and facing are READ from the shadow
// tab (same picture: shadowSource, same maths: drawUnitShadow). Loaded before app.js; uses its globals at call time.
// Order (owner set 395 A3 B1 C1 D1): drag a creature onto another = the two swap, drag a row name / ▲ ▼ = two rows swap; each form moves
// on its own; kept in settings.sizeRows, view only (no tribe, size or export value reads it).
'use strict';

const SZ_COLS = 8, SZ_COL = 236;      // strip units = screen px of the 1920x1061 battle view, at the board centre, so k here = k in Godot
const SZ_STEP = 0.1, SZ_MIN = 0.25, SZ_MAX = 8;
const SZ_BAR = 140, SZ_BAR_COL = '#ff4fd8'; // guide (owner set 407p): a head over it touches the upper row's HP + cooldown bar in the fight. 157 screen px there / 1.118 (the front row stands nearer the camera than the board centre k is made for)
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

// order of the page: [{ id: 'fire-1-0', tr, f, c: ['FR-1/1', …8, '' = empty] }]. Saved order is checked against the creatures of today:
// unknown or double entries are dropped, a creature missing from it goes back to its own row (or the first free place).
function szRows(saved) {
  const rows = [], chars = Object.values(hub.items).filter((it) => it.kind === 'character' && !it.boss);
  for (const [tr] of TRIBES) {
    const its = chars.filter((it) => it.tribe === tr).sort((a, b) => szNum(a) - szNum(b));
    for (const f of [1, 3]) for (let o = 0; o < its.length; o += SZ_COLS) {
      const c = its.slice(o, o + SZ_COLS).map((it) => it.id + '/' + f); while (c.length < SZ_COLS) c.push('');
      rows.push({ id: `${tr}-${f}-${o / SZ_COLS}`, tr, f, c });
    }
  }
  if (!Array.isArray(saved)) return rows;
  const home = new Map(rows.map((r) => [r.id, r])), left = new Set(rows.flatMap((r) => r.c).filter(Boolean)), out = [];
  for (const x of saved) {
    const r = x && home.get(x.id); if (!r || !Array.isArray(x.c)) continue; home.delete(x.id);
    out.push({ ...r, c: Array.from({ length: SZ_COLS }, (_, i) => (left.delete(x.c[i]) ? x.c[i] : '')) });
  }
  for (const r of home.values()) out.push({ ...r, c: r.c.map((k) => (left.delete(k) ? k : '')) });
  for (const k of left) { // own row first
    const own = rows.find((r) => r.c.includes(k)).id, to = out.find((r) => r.id === own && r.c.includes('')) || out.find((r) => r.c.includes(''));
    to.c[to.c.indexOf('')] = k;
  }
  return out;
}

const szNum = (it) => Number(String(it.id).split('-')[1]) || 0;
const szK = (it, f, s) => { const c = it[fk('scale', f)]; return c && Number.isFinite(c.k) ? c.k : teamDefaultK(s ? s.h : 180); };

function renderSizes(m) {
  const t = teamCfg(), big = ui.sizeZoom !== 'small';
  const strips = []; // { id, tr, f = the row's own form, its, fs = form per place, sprs, cells, cv, el, up, down } in page order
  let bg = null, lastKey = '', lastT = 0;

  const undoBtn = h('button', { title: 'Ctrl+Z', onclick: () => undo() }, 'ย้อนกลับ'), redoBtn = h('button', { title: 'Ctrl+Y', onclick: () => redo() }, 'ทำซ้ำ');
  const resetBtn = h('button', { onclick: () => { if (!confirm('คืนลำดับเดิม?\nทุกแถวและทุกตัวกลับไปเรียงตามเผ่า · ขนาดที่ตั้งไว้ไม่เปลี่ยน')) return; teamPush(); delete hub.settings.sizeRows; lastKey = ''; place(); saveSoon(); } }, 'คืนลำดับเดิม');
  const syncUndo = () => { undoBtn.disabled = !teamUndo.length; redoBtn.disabled = !teamRedo.length; resetBtn.disabled = !hub.settings.sizeRows; };
  function undo() { if (!teamUndo.length) { toast('ไม่มีอะไรให้ย้อนกลับ'); return; } teamRedo.push(teamSnap()); teamRestore(teamUndo.pop()); lastKey = ''; place(); saveSoon(); toast('ย้อนกลับแล้ว'); }
  function redo() { if (!teamRedo.length) { toast('ไม่มีอะไรให้ทำซ้ำ'); return; } teamUndo.push(teamSnap()); teamRestore(teamRedo.pop()); lastKey = ''; place(); saveSoon(); toast('ทำซ้ำแล้ว'); }
  teamApi = { undo, redo, nudge: () => false, rotate: () => false };

  function setK(st, i, v) {
    const it = st.its[i], s = st.sprs[i]; if (!s || !Number.isFinite(v)) return;
    const k = +Math.min(SZ_MAX, Math.max(SZ_MIN, v)).toFixed(2), f = st.fs[i], key = it.id + f, now = Date.now();
    if (k === szK(it, st.fs[i], s) && it[fk('scale', st.fs[i])]) { syncCell(st, i); return; }
    if (key !== lastKey || now - lastT > 800) teamPush(); // one undo step per run of presses on one creature
    lastKey = key; lastT = now;
    it[fk('scale', st.fs[i])] = { k, size: [s.w, s.h], round: s.r.id };
    syncCell(st, i); syncUndo(); drawStrip(st); saveSoon();
  }
  const step = (st, i, d) => setK(st, i, Math.round((szK(st.its[i], st.fs[i], st.sprs[i]) + d) * 100) / 100);

  function holdBtn(st, i, d, label, aria) { // press = one step, hold = keeps going
    let t1 = 0, t2 = 0;
    const stop = () => { clearTimeout(t1); clearInterval(t2); };
    return h('button', { class: 'szb', 'aria-label': aria,
      onpointerdown: (e) => { if (e.button) return; stop(); step(st, i, d); t1 = setTimeout(() => { t2 = setInterval(() => { if (!document.contains(e.target)) { stop(); return; } step(st, i, d); }, 90); }, 400); },
      onpointerup: stop, onpointerleave: stop, onpointercancel: stop,
      onclick: (e) => { if (e.detail === 0) step(st, i, d); } }, label); // keyboard press
  }
  function cell(st, i) {
    const it = st.its[i], f = st.fs[i]; if (!it) return { el: h('div', { class: 'szcell empty' }) };
    const who = `${it.id} ${it.name || ''} ร่าง ${f}`, away = it.tribe !== st.tr || f !== st.f;
    const inp = h('input', { class: 'szn', type: 'text', inputmode: 'decimal', 'aria-label': `ขนาด ${who}`,
      onfocus: (e) => e.target.select(), onchange: (e) => { const v = Number(e.target.value.replace(',', '.')); if (Number.isFinite(v) && v > 0) setK(st, i, v); syncCell(st, i); },
      onkeydown: (e) => { if (e.key === 'Enter') e.target.blur(); if (e.key === 'ArrowUp' || e.key === 'ArrowDown') { e.preventDefault(); step(st, i, e.key === 'ArrowUp' ? SZ_STEP : -SZ_STEP); } } });
    const warn = h('button', { class: 'szwarn', hidden: true, title: `เงาของ ${who} ตั้งไว้กับภาพอื่น กดเพื่อเปิดหน้าเงา`, onclick: () => { ui.tab = 'chars'; ui.form = f; ui.step = 'shadow'; openItem(it.id); } }, 'เงาไม่ตรงภาพ');
    const name = h('button', { class: 'szname' + (away ? ' away' : ''), style: `--tribe: ${tribeVar(it.tribe)}`, title: `${who} · ลากเพื่อย้าย หรือกดปุ่มลูกศร`, 'aria-label': `ย้าย ${who}`,
      onpointerdown: (e) => dragFrom(e, st, i), onkeydown: (e) => keyMove(e, st, i) }, h('b', {}, it.id), away ? h('i', {}, `ร่าง ${f}`) : null, h('span', {}, it.name || ''));
    const el = h('div', { class: 'szcell' }, warn, name,
      h('div', { class: 'szctl' }, holdBtn(st, i, -SZ_STEP, '−', `ลดขนาด ${who}`), inp, holdBtn(st, i, SZ_STEP, '+', `เพิ่มขนาด ${who}`)));
    return { el, inp, warn, name };
  }
  function syncCell(st, i) {
    const c = st.cells[i], it = st.its[i], s = st.sprs[i]; if (!it) return;
    if (document.activeElement !== c.inp || s) c.inp.value = s ? szK(it, st.fs[i], s).toFixed(2).replace(/0$/, '') : '';
    c.el.classList.toggle('unset', !!s && !it[fk('scale', st.fs[i])]); c.inp.title = s && !it[fk('scale', st.fs[i])] ? 'ยังไม่ได้ตั้งขนาด ใช้ค่าเริ่มต้นอยู่' : '';
    c.el.classList.toggle('nopic', !s); for (const b of c.el.querySelectorAll('.szctl > *')) b.disabled = !s;
    c.warn.hidden = !(s && szShadow(it, st.fs[i], s).other);
  }

  function layout(st) { // strip height: room for the tallest creature and the longest shadow now + growth, so the buttons under it stay put
    let up = 150, down = 40;
    const D = sunDir(), kq = Math.sin((hub.settings.camPitch || 40) * Math.PI / 180);
    st.its.forEach((it, i) => { const s = st.sprs[i]; if (!s) return; const sd = szShadow(it, st.fs[i], s), k = szK(it, st.fs[i], s), hgt = (sd.feet[1] * s.h - s.top) * k;
      up = Math.max(up, hgt); down = Math.max(down, hgt * (sd.cast.len ?? 1) * SUN_REACH * D.z * kq); });
    st.up = Math.round(up * 1.12 + 14); st.down = Math.round(down + 16);
    const at = strips.indexOf(st) >> 1;
    if (!big) for (const [j, o] of strips.entries()) if (o !== st && j >> 1 === at && o.up) { // small: two rows sit side by side = one ground line, one height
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
    const ps = st.its.map((it, i) => { const s = st.sprs[i]; return s && { s, k: szK(it, st.fs[i], s), sd: szShadow(it, st.fs[i], s), x: (i + 0.5) * SZ_COL }; });
    for (const p of ps) if (p) drawUnitShadow(g, p.s.v, p.sd, { x: p.x, y: st.up }, p.s.w * p.k, p.s.h * p.k, p.s.h * p.k * TILE / SPR_H, kq); // shadows first, so none covers a creature
    g.imageSmoothingEnabled = false;
    ps.forEach((p, i) => { if (!p) return; g.globalAlpha = st.drag === i ? 0.3 : 1; g.drawImage(p.s.v, Math.round(p.x - p.sd.feet[0] * p.s.w * p.k), Math.round(st.up - p.sd.feet[1] * p.s.h * p.k), Math.round(p.s.w * p.k), Math.round(p.s.h * p.k)); });
    g.globalAlpha = 1;
    const y = st.up - SZ_BAR, lw = big ? 3 : 5; // over the creatures; its lower edge = the bar's lower edge, the thickness only grows upwards
    g.fillStyle = 'rgba(0,0,0,.6)'; g.fillRect(0, y - lw - 2, W, lw + 2); g.fillStyle = SZ_BAR_COL; g.fillRect(0, y - lw, W, lw);
  }
  function grew(st) { // a creature outgrew its strip: make room only after the pointer has left it (buttons never move under a press)
    if (!st.up) return;
    layout(st); drawStrip(st);
  }
  // ---------- order ----------
  const rowsNow = () => strips.map((st) => ({ id: st.id, c: st.its.map((it, i) => (it ? it.id + '/' + st.fs[i] : '')) }));
  function commit(rows) { // one undo step per move; back in tribe order = nothing saved
    const same = JSON.stringify(rows) === JSON.stringify(szRows().map((r) => ({ id: r.id, c: r.c })));
    teamPush(); if (same) delete hub.settings.sizeRows; else hub.settings.sizeRows = rows;
    lastKey = ''; place(); saveSoon();
  }
  function swapUnits(st, i, to, j) { if (st === to && i === j) return; const r = rowsNow(), a = r[strips.indexOf(st)].c, b = r[strips.indexOf(to)].c; [a[i], b[j]] = [b[j], a[i]]; commit(r); }
  function swapRows(a, b) { if (a === b || !strips[a] || !strips[b]) return; const r = rowsNow(); [r[a], r[b]] = [r[b], r[a]]; commit(r); }
  const rowStep = () => (big ? 1 : 2); // small view = two rows per line
  function moveRow(st, d, btn) { // the row walks, the button stays under the pointer (the page scrolls along)
    const y = btn.getBoundingClientRect().top; swapRows(strips.indexOf(st), strips.indexOf(st) + d * rowStep());
    if (!btn.disabled) btn.focus({ preventScroll: true }); window.scrollBy(0, btn.getBoundingClientRect().top - y);
  }
  function keyMove(e, st, i) {
    const d = { ArrowLeft: [0, -1], ArrowRight: [0, 1], ArrowUp: [-rowStep(), 0], ArrowDown: [rowStep(), 0] }[e.key]; if (!d || e.ctrlKey || e.metaKey || e.altKey) return;
    e.preventDefault(); const to = strips[strips.indexOf(st) + d[0]], j = i + d[1]; if (!to || j < 0 || j >= SZ_COLS) return;
    swapUnits(st, i, to, j); to.cells[j].name?.focus();
  }
  function makeStrip(r) {
    const th = TRIBES.find(([k]) => k === r.tr)[1], label = `${th} ร่าง ${r.f}`, st = { id: r.id, tr: r.tr, f: r.f, label, its: [], fs: [], sprs: [], cells: [], drag: -1 };
    st.cv = h('canvas', { class: 'szcv', width: SZ_COLS * SZ_COL, height: 300, role: 'img', 'aria-label': `แถว ${label}`,
      onpointerdown: (e) => { if (e.pointerType === 'touch') return; const q = st.cv.getBoundingClientRect(); dragFrom(e, st, Math.min(SZ_COLS - 1, Math.max(0, Math.floor((e.clientX - q.left) / q.width * SZ_COLS)))); } }); // touch scrolls the page here; its handle is the name
    st.box = h('div', { class: 'szcells' }); st.mark = h('div', { class: 'szdrop', hidden: true });
    st.upB = h('button', { class: 'szmv', title: 'ย้ายแถวขึ้น', 'aria-label': `ย้ายแถว ${label} ขึ้น`, onclick: () => moveRow(st, -1, st.upB) }, '▲');
    st.dnB = h('button', { class: 'szmv', title: 'ย้ายแถวลง', 'aria-label': `ย้ายแถว ${label} ลง`, onclick: () => moveRow(st, 1, st.dnB) }, '▼');
    st.el = h('div', { class: 'szstrip', style: `--tribe: var(--${r.tr})`, 'data-row': r.id, onpointerleave: () => grew(st) },
      h('div', { class: 'szform' }, h('div', { class: 'szgrip', title: 'ลากไปทับแถวอื่นเพื่อสลับแถว', onpointerdown: (e) => dragFrom(e, st, -1) }, h('b', {}, th), h('span', {}, `ร่าง ${r.f}`)), h('div', { class: 'szmvs' }, st.upB, st.dnB)),
      h('div', { class: 'szrow' }, st.cv, st.box, st.mark));
    return st;
  }
  function place() { // page = settings.sizeRows; only strips whose creatures changed are built again
    const rows = szRows(hub.settings.sizeRows), old = new Map(strips.map((st) => [st.id, st])), was = strips.map((st) => st.id).join();
    strips.length = 0;
    for (const r of rows) {
      const st = old.get(r.id) || makeStrip(r), key = r.c.join(); strips.push(st); st.fresh = st.key !== key; if (!st.fresh) continue;
      st.key = key; st.its = r.c.map((k) => hub.items[k.split('/')[0]] || null); st.fs = r.c.map((k) => Number(k.split('/')[1]) || 1); st.sprs = [];
      st.cells = st.its.map((_, i) => cell(st, i)); st.box.replaceChildren(...st.cells.map((c) => c.el));
    }
    const moved = was !== strips.map((st) => st.id).join();
    if (moved) wall.replaceChildren(...strips.map((st) => st.el));
    strips.forEach((st, n) => { st.upB.disabled = !strips[n - rowStep()]; st.dnB.disabled = !strips[n + rowStep()]; });
    strips.forEach((st, n) => { if (st.fresh || (moved && !big && st.up)) { for (const o of big ? [st] : strips.slice(n & ~1, (n & ~1) + 2)) o.up = 0; } }); // measured again below / in load(), so a pair can also get shorter
    for (const st of strips) { if (st.fresh) load(st); else if (st.sprs.length) { if (!st.up) layout(st); st.its.forEach((_, i) => syncCell(st, i)); drawStrip(st); } }
    syncUndo();
  }
  function load(st) {
    const key = st.key;
    Promise.all([bgP, ...st.its.map((it, i) => (it ? szSprite(it, st.fs[i]) : null))]).then(([, ...sprs]) => {
      if (!st.cv.isConnected || st.key !== key) return; st.sprs = sprs; layout(st); st.its.forEach((_, i) => syncCell(st, i)); drawStrip(st);
    });
  }
  function dragFrom(e, st, i) { // i = place in the row, -1 = the whole row. Drop on another one = the two swap; Esc or a drop outside = nothing
    if (e.button || (i >= 0 && !st.its[i]) || m.dataset.szdrag) return;
    const src = e.currentTarget, id = e.pointerId, x0 = e.clientX, y0 = e.clientY; let x = x0, y = y0, ghost = null, gx = 0, gy = 0, to = null, raf = 0;
    function begin() {
      m.dataset.szdrag = '1'; document.documentElement.classList.add('szdragging');
      if (i < 0) { ghost = h('div', { class: 'szghost row', style: `--tribe: var(--${st.tr})` }, st.label); st.el.classList.add('moving'); gx = 14; gy = 14; } else {
        const s = st.sprs[i], q = st.cv.getBoundingClientRect(), z = q.width / st.cv.width;
        if (s) { // same size as on the page, held where it was taken
          const k = szK(st.its[i], st.fs[i], s), sd = szShadow(st.its[i], st.fs[i], s); ghost = h('canvas', { class: 'szghost', width: s.w, height: s.h, style: `width:${s.w * k * z}px;height:${s.h * k * z}px` }); ghost.getContext('2d').drawImage(s.v, 0, 0);
          gx = q.left + ((i + 0.5) * SZ_COL - sd.feet[0] * s.w * k) * z - x0; gy = Math.min(q.top + (st.up - sd.feet[1] * s.h * k) * z - y0, -8 - s.h * k * z * 0.1);
        } else ghost = h('div', { class: 'szghost row' }, st.its[i].id);
        st.drag = i; drawStrip(st);
      }
      document.body.append(ghost); raf = requestAnimationFrame(tick);
    }
    function hit() {
      let n = null;
      for (const o of strips) { const r = (i < 0 ? o.el : o.el.querySelector('.szrow')).getBoundingClientRect(); if (y < r.top || y >= r.bottom || x < r.left || x >= r.right) continue; n = { st: o, j: i < 0 ? -1 : Math.min(SZ_COLS - 1, Math.floor((x - r.left) / r.width * SZ_COLS)) }; break; }
      if (n && n.st === st && n.j === i) n = null;
      if (n?.st === to?.st && n?.j === to?.j) return;
      if (to) to.st.mark.hidden = true; to = n;
      if (to) { to.st.mark.hidden = false; to.st.mark.style.left = i < 0 ? '0' : `${to.j * 100 / SZ_COLS}%`; to.st.mark.style.width = i < 0 ? '100%' : `${100 / SZ_COLS}%`; }
    }
    function tick() { // near the top or bottom edge the page scrolls along
      if (!st.el.isConnected) { end(); return; }
      const top = 120, d = y < top ? (y - top) / 6 : y > innerHeight - 70 ? (y - innerHeight + 70) / 4 : 0;
      if (d) window.scrollBy(0, Math.max(-24, Math.min(24, d)));
      ghost.style.transform = `translate(${x + gx}px, ${y + gy}px)`; hit(); raf = requestAnimationFrame(tick);
    }
    function move(ev) { if (ev.pointerId !== id) return; x = ev.clientX; y = ev.clientY; if (!ghost && Math.hypot(x - x0, y - y0) > 5) begin(); }
    function up(ev) { if (ev.pointerId !== id) return; x = ev.clientX; y = ev.clientY; if (ghost) hit(); const t2 = ghost && to; end(); if (t2) { if (i < 0) swapRows(strips.indexOf(st), strips.indexOf(t2.st)); else swapUnits(st, i, t2.st, t2.j); } }
    function key(ev) { if (ev.key === 'Escape') { ev.preventDefault(); ev.stopPropagation(); end(); } }
    function end() {
      cancelAnimationFrame(raf); removeEventListener('pointermove', move); removeEventListener('pointerup', up); removeEventListener('pointercancel', end); removeEventListener('keydown', key, true);
      if (to) to.st.mark.hidden = true; if (!ghost) return;
      ghost.remove(); delete m.dataset.szdrag; document.documentElement.classList.remove('szdragging'); st.el.classList.remove('moving'); if (i >= 0) { st.drag = -1; drawStrip(st); }
    }
    if (e.pointerType !== 'touch') e.preventDefault(); // no text selection
    try { src.setPointerCapture(id); } catch { /* pointer already gone */ }
    addEventListener('pointermove', move); addEventListener('pointerup', up); addEventListener('pointercancel', end); addEventListener('keydown', key, true);
  }

  const wall = h('div', { class: 'szwall ' + (big ? 'big' : 'small') });
  m.append(h('div', { class: 'row szhead' }, h('h2', {}, 'ปรับขนาด'), sizeViewSeg(), h('span', { class: 'sp' }),
    h('span', { class: 'seg' }, [['big', 'ภาพใหญ่'], ['small', 'ภาพเล็ก']].map(([v, l]) => h('button', { class: big === (v === 'big') ? 'on' : '', 'aria-pressed': String(big === (v === 'big')), onclick: () => { ui.sizeZoom = v; render(); } }, l))),
    h('button', { class: 'switch' + (t.showBg ? ' is-on' : ''), role: 'switch', 'aria-checked': String(t.showBg), onclick: () => { t.showBg = !t.showBg; saveSoon(); render(); } }, h('span', { class: 'knob' }), 'ฉากหลัง'), resetBtn, undoBtn, redoBtn),
  h('p', { class: 'small dim' }, 'ลากตัวละครไปวางทับอีกตัวเพื่อสลับที่กัน · ลากชื่อแถวหรือกด ▲ ▼ เพื่อสลับทั้งแถว · กด − หรือ + เพื่อปรับขนาด กดค้างได้ · การย้ายมีผลแค่หน้านี้ · บันทึกเอง · เสร็จแล้วกด "ส่งค่าเข้า Godot" ด้านบน'), wall);
  const bgP = loadImg(TEAM_BG).catch(() => loadImg(TEAM_BG_OLD)).then((i) => { bg = i; }).catch(() => {});
  place();
}
