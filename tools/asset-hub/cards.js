// Shop card tab ("การ์ดร้านค้า", set 342 · owner A1 B1 C1 E1). Loaded after app.js (shares its globals: hub, ui, h, $, toast,
// usedPic, mirrorOf, loadImg, saveSoon, render, gameInfo). Plain DOM + canvas, textContent only (HARD RULE 7).
// Draws each creature's shop card like Godot scenes/shop_card.tscn (r38port) — numbers in card units measured in the real shop by
// godot/tools/card3d_test/card_dump.gd (Card = 101 × 88) — and lets the owner place the picture inside its own card.
// items[ID].card (form 1) / card3 (form 3) = {x, y, k}: x, y = card units the picture's bottom centre moves from the game's auto fit
// (PicBox: fit keeping shape, feet on the box bottom, centred across), k = size × that fit. Absent = auto fit (today's look).
// Export: unit_shadows.json card / card_f3. CHANGE BOTH: cardPicRect here = PicBox.pic_rect in godot/scripts/ui/pic_box.gd.
// Card pieces = copies of r38port godot/data/ui_shop + ui_icons files in tools/asset-hub/card/ (read-only; re-copy when they change).
'use strict';

const CARD = {
  w: 101, h: 88, view: [-3, -2, 111, 98], // drawn area around the card (room for the soft shadow)
  shadow: [-2.465, -1.465, 109.93, 97.148], body: [0.5, 1.5, 98.79, 85], bodyM: 30, bodyD: 30 * 0.1365,
  pic: [4.96, 5.975, 91.08, 66], frame: [1, 2, 98, 85], glyph: [2.79, 9, 16, 16], glyph2: [2.79, 25.246, 16, 16],
  name: [5.06, 70.45, 62.94, 18], price: [79, 73.45, 12.5, 15], coin: [7, 6.3], chips: [49.6, 61.64],
};
const CARD_TRIBE = { 'เหล็กกล้า': 'steel', 'เพลิงเผา': 'fire', 'สายฟ้า': 'bolt', 'วายุ': 'wind', 'ภูติ': 'spirit', 'อสูร': 'fiend',
  steel: 'steel', fire: 'fire', storm: 'bolt', wind: 'wind', spirit: 'spirit', demon: 'fiend' };
const CARD_RAR = { 'ธรรมดา': 'mute', 'ไม่ธรรมดา': 'r-unc', 'หายาก': 'r-rare', 'หายากมาก': 'r-epic', 'ตำนาน': 'r-legend' };
const CARD_K = [0.3, 3]; // size range the hub allows (Godot clamps 0.2..4)
const CARD_XY = 60; // ± card units
const CHIP = { order: ['hp', 'atk', 'multi', 'burn', 'shock', 'armor', 'heal'], h: 9.555, gap: 0.904, iconX: 1.808, icon: 9.555, numX: 11.888, numY: 1.269, pad: 2.797, rowMax: 96, step: 10.46, dot: 0.735,
  col: { hp: '#54c462', atk: '#e84a50', armor: '#6ea8e2', heal: '#46be96', burn: '#f07828', shock: '#f0c832', multi: '#b99bff' } };
// px_num.gd glyphs (5×8, M 7×8)
const PXG = { 0: ['.WWW.', 'WW.WW', 'WW.WW', 'WW.WW', 'WW.WW', 'WW.WW', 'WW.WW', '.WWW.'], 1: ['..WW.', '.WWW.', 'WWWW.', '..WW.', '..WW.', '..WW.', '..WW.', 'WWWWW'],
  2: ['.WWW.', 'WW.WW', '...WW', '..WW.', '.WW..', 'WW...', 'WW...', 'WWWWW'], 3: ['WWWW.', '...WW', '...WW', '.WWW.', '...WW', '...WW', '...WW', 'WWWW.'],
  4: ['...WW', '..WWW', '.WWWW', 'WW.WW', 'WWWWW', '...WW', '...WW', '...WW'], 5: ['WWWWW', 'WW...', 'WW...', 'WWWW.', '...WW', '...WW', 'WW.WW', '.WWW.'],
  6: ['.WWW.', 'WW...', 'WW...', 'WWWW.', 'WW.WW', 'WW.WW', 'WW.WW', '.WWW.'], 7: ['WWWWW', '...WW', '...WW', '..WW.', '..WW.', '.WW..', '.WW..', '.WW..'],
  8: ['.WWW.', 'WW.WW', 'WW.WW', '.WWW.', 'WW.WW', 'WW.WW', 'WW.WW', '.WWW.'], 9: ['.WWW.', 'WW.WW', 'WW.WW', 'WW.WW', '.WWWW', '...WW', '...WW', '.WWW.'],
  K: ['WW.WW', 'WW.WW', 'WWWW.', 'WWW..', 'WWW..', 'WWWW.', 'WW.WW', 'WW.WW'], M: ['WW...WW', 'WWW.WWW', 'WWWWWWW', 'WW.W.WW', 'WW...WW', 'WW...WW', 'WW...WW', 'WW...WW'],
  '×': ['.....', '.....', 'WW.WW', '.WWW.', '..W..', '.WWW.', 'WW.WW', '.....'], '.': ['..', '..', '..', '..', '..', '..', 'WW', 'WW'] };

const cardImgs = new Map();
function cardImg(name) { // tools/asset-hub/card/<name>.png
  if (!cardImgs.has(name)) cardImgs.set(name, new Promise((ok) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => ok(null); i.src = '/card/' + encodeURIComponent(name) + '.png'; }));
  return cardImgs.get(name);
}
const cardSprCache = new Map();
function cardSprite(r) { // the picture as the game has it: export_pics.py crops to the pixels with alpha > 0 (no resize, no flip)
  if (!cardSprCache.has(r.id)) cardSprCache.set(r.id, loadImg(r.file).then((img) => {
    const c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = img.naturalHeight;
    const g = c.getContext('2d'); g.drawImage(img, 0, 0);
    const p = g.getImageData(0, 0, c.width, c.height).data;
    let x0 = c.width, y0 = c.height, x1 = -1, y1 = -1;
    for (let y = 0; y < c.height; y++) for (let x = 0; x < c.width; x++) if (p[(y * c.width + x) * 4 + 3] > 0) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    if (x1 < 0) return null;
    const o = document.createElement('canvas'); o.width = x1 - x0 + 1; o.height = y1 - y0 + 1;
    o.getContext('2d').drawImage(c, x0, y0, o.width, o.height, 0, 0, o.width, o.height);
    return o;
  }).catch(() => null));
  return cardSprCache.get(r.id);
}
const cardKey = (f) => (f === 3 ? 'card3' : 'card');
function cardPlace(it, f) { const v = it?.[cardKey(f)]; return v && typeof v === 'object' ? { x: +v.x || 0, y: +v.y || 0, k: Number.isFinite(+v.k) && +v.k > 0 ? +v.k : 1 } : { x: 0, y: 0, k: 1 }; }
// where the picture lands, in card units. Auto fit = PicBox.pic_rect (round on the centring gap only); place moves / scales around the bottom centre.
function cardPicRect(tw, th, pl) {
  const [bx, by, bw, bh] = CARD.pic, k0 = Math.min(bw / tw, bh / th), dw = tw * k0, dh = th * k0;
  const ax = bx + Math.round((bw - dw) / 2), cx = ax + dw / 2 + pl.x, bot = by + bh + pl.y, w = dw * pl.k, hh = dh * pl.k;
  return [cx - w / 2, bot - hh, w, hh];
}
function cardData(it) { // what the card shows: game data (godot/data/game.json via /api/game) + the hub name
  const g = gameInfo?.[it.id] || {};
  const tribes = [g.tribe || it.tribe, ...(Array.isArray(g.extraTribes) ? g.extraTribes : [])].map((t) => CARD_TRIBE[t] || 'steel');
  return { tribes, rar: CARD_RAR[g.rarity] || 'mute', name: it.name || g.name || it.id, price: g.price ?? '', vals: g.vals || {} };
}
function chipList(vals) {
  const out = [], n = (x) => (x === Math.floor(x) ? String(x) : String(Math.round(x * 10) / 10));
  for (const k of CHIP.order) { const x = +vals[k] || 0; if (k === 'multi') { if (x > 1) out.push([k, '×' + n(x)]); } else if (x !== 0) out.push([k, n(x)]); }
  return out;
}
function pxRows(text) { let rows = ['', '', '', '', '', '', '', ''], first = true; for (const ch of String(text).toUpperCase()) { const gl = PXG[ch]; if (!gl) continue; rows = rows.map((r, i) => r + (first ? '' : '.') + gl[i]); first = false; } return rows; }
function drawPxNum(g, text, x, y, d) { // px_num.gd look: shade 1 (light top 2 rows, dark bottom 2), 1-dot dark outline, soft shadow
  const rows = pxRows(text), w = rows[0].length, on = (cx, cy) => cy >= 0 && cy < 8 && cx >= 0 && cx < w && rows[cy][cx] !== '.';
  const edge = (cx, cy) => on(cx - 1, cy) || on(cx + 1, cy) || on(cx, cy - 1) || on(cx, cy + 1);
  const ox = x + d, oy = y + d;
  g.fillStyle = 'rgba(0,0,0,0.43)';
  for (let cy = -1; cy < 10; cy++) for (let cx = -1; cx < w + 2; cx++) if (on(cx - 1, cy - 1) || edge(cx - 1, cy - 1)) g.fillRect(ox + cx * d, oy + cy * d, d, d);
  for (let cy = -1; cy < 9; cy++) for (let cx = -1; cx < w + 1; cx++) {
    if (on(cx, cy)) g.fillStyle = cy < 2 ? '#fff' : cy >= 6 ? 'rgb(179,189,204)' : '#fff'; else if (edge(cx, cy)) g.fillStyle = '#0c1016'; else continue;
    g.fillRect(ox + cx * d, oy + cy * d, d, d);
  }
  return (w + 3) * d;
}
function drawNine(g, img, [x, y, w, hh], m, d) { // NineFrame.paint_nine: corners keep d units, the middle stretches
  const tw = img.naturalWidth, th = img.naturalHeight, sx = [0, m, tw - m, tw], sy = [0, m, th - m, th];
  d = Math.min(d, Math.min(w, hh) / 2);
  const dx = [x, x + d, x + w - d, x + w], dy = [y, y + d, y + hh - d, y + hh];
  for (let j = 0; j < 3; j++) for (let i = 0; i < 3; i++) g.drawImage(img, sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j], dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j]);
}
// one card into canvas cv at S screen px per card unit; pl = the placement to show (null = the saved one); returns the picture rect
async function drawCard(cv, it, f, S, pl, opt = {}) {
  const d = cardData(it), r = usedPic(it, f), spr = r ? await cardSprite(r) : null, mir = r ? mirrorOf(r) : false;
  const [body, frame, mask, shadow, glyph, glyph2, coin] = await Promise.all([cardImg('card_body_' + d.tribes[0]), cardImg('card_frame_' + d.rar), cardImg('card_mask'), cardImg('card_shadow'),
    cardImg('glyphol_' + d.tribes[0]), d.tribes[1] ? cardImg('glyphol_' + d.tribes[1]) : null, cardImg('coin_s336t')]);
  const chips = chipList(d.vals), icons = await Promise.all(chips.map(([k]) => cardImg('px12s_' + k)));
  const [vx, vy, vw, vh] = CARD.view;
  cv.width = Math.round(vw * S); cv.height = Math.round(vh * S);
  const g = cv.getContext('2d');
  g.setTransform(S, 0, 0, S, -vx * S, -vy * S);
  g.imageSmoothingEnabled = true; g.imageSmoothingQuality = 'high';
  if (shadow) g.drawImage(shadow, ...CARD.shadow);
  // window layer: tribe body + picture, clipped by the cut-corner mask (ClipMask clip_children)
  const L = document.createElement('canvas'); L.width = Math.ceil(CARD.w * S); L.height = Math.ceil(CARD.h * S);
  const lg = L.getContext('2d'); lg.setTransform(S, 0, 0, S, 0, 0); lg.imageSmoothingEnabled = true; lg.imageSmoothingQuality = 'high';
  if (body) drawNine(lg, body, CARD.body, CARD.bodyM, CARD.bodyD);
  let rect = null;
  if (spr) {
    rect = cardPicRect(spr.width, spr.height, pl || cardPlace(it, f));
    lg.imageSmoothingEnabled = false;
    lg.save();
    if (mir) { lg.translate(rect[0] * 2 + rect[2], 0); lg.scale(-1, 1); }
    lg.drawImage(spr, rect[0], rect[1], rect[2], rect[3]);
    lg.restore();
    lg.imageSmoothingEnabled = true;
  }
  if (mask) { lg.globalCompositeOperation = 'destination-in'; lg.drawImage(mask, 0, 0, CARD.w, CARD.h); lg.globalCompositeOperation = 'source-over'; }
  if (opt.ghost && spr && rect) { // editor: the part of the picture outside the window, faint (under the card), so the owner sees what is cut
    g.save(); g.globalAlpha = 0.25; g.imageSmoothingEnabled = false;
    if (mir) { g.translate(rect[0] * 2 + rect[2], 0); g.scale(-1, 1); }
    g.drawImage(spr, rect[0], rect[1], rect[2], rect[3]); g.restore();
  }
  g.drawImage(L, 0, 0, CARD.w, CARD.h);
  if (frame) g.drawImage(frame, ...CARD.frame);
  if (glyph) g.drawImage(glyph, ...CARD.glyph);
  if (glyph2) g.drawImage(glyph2, ...CARD.glyph2);
  // stat chips (level 1), one row centred on the Chips point, wrapping upward past rowMax
  const made = chips.map(([k, t], i) => { const nw = (pxRows(t)[0].length + 3) * CHIP.dot, pw = Math.ceil((CHIP.numX - CHIP.iconX + nw + CHIP.pad) / 0.452 - 0.01) * 0.452; return { k, t, pw, icon: icons[i] }; });
  const rows = [[]]; let rw = 0;
  for (const c of made) { if (rows[rows.length - 1].length && rw + CHIP.gap + c.pw > CHIP.rowMax) { rows.push([]); rw = 0; } rw += (rows[rows.length - 1].length ? CHIP.gap : 0) + c.pw; rows[rows.length - 1].push(c); }
  rows.forEach((row, ri) => {
    const tw = row.reduce((a, c) => a + c.pw, 0) + CHIP.gap * Math.max(row.length - 1, 0);
    let x = CARD.chips[0] - tw / 2; const y = CARD.chips[1] - CHIP.step * (rows.length - 1 - ri);
    for (const c of row) {
      g.fillStyle = '#0c1016'; g.fillRect(x, y, c.pw, CHIP.h);
      g.fillStyle = CHIP.col[c.k] || '#888'; g.fillRect(x + 0.452, y + 0.452, c.pw - 0.904, CHIP.h - 0.904);
      if (c.icon) { g.imageSmoothingEnabled = false; g.drawImage(c.icon, x + CHIP.iconX, y, CHIP.icon, CHIP.icon); g.imageSmoothingEnabled = true; }
      drawPxNum(g, c.t, x + CHIP.numX, y + CHIP.numY + (8.085 - 11 * CHIP.dot) / 2, CHIP.dot);
      x += c.pw + CHIP.gap;
    }
  });
  // name (bottom-left) + coin and price (bottom-right): CardPrice look = light text, dark brown outline
  const txt = (s, x, y, size, align) => {
    g.font = `600 ${size}px "IBM Plex Sans Thai", "Leelawadee UI", sans-serif`; g.textAlign = align; g.textBaseline = 'middle';
    g.lineJoin = 'round'; g.lineWidth = 3 * size / 9; g.strokeStyle = 'rgba(41,20,3,0.95)'; g.strokeText(s, x, y); g.fillStyle = '#f5f4ed'; g.fillText(s, x, y);
    return g.measureText(s).width;
  };
  { const [nx, ny, nw, nh] = CARD.name; let fs = 7; g.font = `600 ${fs}px "IBM Plex Sans Thai", "Leelawadee UI", sans-serif`; while (fs > 4 && g.measureText(d.name).width > nw) { fs -= 0.5; g.font = `600 ${fs}px "IBM Plex Sans Thai", "Leelawadee UI", sans-serif`; } txt(d.name, nx, ny + nh / 2, fs, 'left'); }
  { const [px, py, pw, ph] = CARD.price, s = String(d.price), w = txt(s, px + pw, py + ph / 2, 8, 'right'); if (coin) g.drawImage(coin, px + pw - w - 1.5 - CARD.coin[0], py + ph / 2 - CARD.coin[1] / 2, CARD.coin[0], CARD.coin[1]); }
  if (!spr) txt('ไม่มีภาพ', CARD.w / 2, 38, 8, 'center');
  g.setTransform(1, 0, 0, 1, 0, 0);
  return rect;
}

// ---------- the tab ----------
const cardUndo = [], cardRedo = [];
let cardApi = null;
function renderCards(m) {
  if (ui.cardForm !== 3) ui.cardForm = 1;
  const F = ui.cardForm;
  const chars = Object.values(hub.items).filter((it) => it.kind === 'character' && !it.boss).sort((a, b) => a.id.localeCompare(b.id, 'en', { numeric: true }));
  if (!hub.items[ui.cardSel]) ui.cardSel = (chars.find((it) => usedPic(it, F)) || chars[0])?.id;
  const cur = () => hub.items[ui.cardSel];
  const S = 6; // editor: 6 screen px per card unit (card 606 px wide)
  const cv = h('canvas', { class: 'card-cv', tabindex: 0, 'aria-label': 'การ์ดตัวที่เลือก ลากเพื่อย้ายภาพ หมุนล้อเพื่อย่อขยาย ลูกศรเลื่อนทีละ 1' });
  let rect = null, drag = null, live = null; // live = placement being dragged (not yet saved)
  const kIn = h('input', { type: 'range', min: CARD_K[0], max: CARD_K[1], step: 0.01, 'aria-label': 'ขนาดภาพ' });
  const kNum = h('input', { type: 'number', min: CARD_K[0], max: CARD_K[1], step: 0.01, class: 'num', 'aria-label': 'ขนาดภาพ (เท่าของขนาดพอดีเดิม)' });
  const xNum = h('input', { type: 'number', step: 0.5, min: -CARD_XY, max: CARD_XY, class: 'num', 'aria-label': 'เลื่อนซ้ายขวา' });
  const yNum = h('input', { type: 'number', step: 0.5, min: -CARD_XY, max: CARD_XY, class: 'num', 'aria-label': 'เลื่อนขึ้นลง' });
  const title = h('h2', { class: 'card-title' });
  const state = h('span', { class: 'small faint' });
  const undoBtn = h('button', { onclick: () => undo(), title: 'Ctrl+Z' }, 'ย้อนกลับ'), redoBtn = h('button', { onclick: () => redo(), title: 'Ctrl+Y' }, 'ทำซ้ำ');
  const resetBtn = h('button', { onclick: () => change(null), title: 'กลับไปขนาดและตำแหน่งพอดีอัตโนมัติ (แบบที่เกมใช้อยู่ตอนนี้)' }, 'รีเซ็ตเป็นพอดีอัตโนมัติ');
  const grid = h('div', { class: 'card-grid' });
  const tiles = new Map();
  const snap = (id) => JSON.stringify({ id, f: F, v: hub.items[id]?.[cardKey(F)] || null });
  function apply(s) { const o = JSON.parse(s), it = hub.items[o.id]; if (!it) return; const key = cardKey(o.f); if (o.v) it[key] = o.v; else delete it[key]; ui.cardSel = o.id; ui.cardForm = o.f; }
  function push() { cardUndo.push(snap(ui.cardSel)); if (cardUndo.length > 100) cardUndo.shift(); cardRedo.length = 0; }
  function clampPl(p) { const r2 = (v) => Math.round(v * 100) / 100; return { x: r2(Math.max(-CARD_XY, Math.min(CARD_XY, p.x))), y: r2(Math.max(-CARD_XY, Math.min(CARD_XY, p.y))), k: r2(Math.max(CARD_K[0], Math.min(CARD_K[1], p.k))) }; }
  function store(p) { const it = cur(); if (!it) return; const key = cardKey(F); if (!p || (p.x === 0 && p.y === 0 && p.k === 1)) delete it[key]; else it[key] = clampPl(p); }
  function change(p, noPush) { if (!cur()) return; if (!noPush) push(); store(p); live = null; saveSoon(); sync(); }
  function undo() { if (!cardUndo.length) { toast('ไม่มีอะไรให้ย้อนกลับ'); return; } const s = JSON.parse(cardUndo[cardUndo.length - 1]); cardRedo.push(JSON.stringify({ id: s.id, f: s.f, v: hub.items[s.id]?.[cardKey(s.f)] || null })); apply(cardUndo.pop()); saveSoon(); after(); }
  function redo() { if (!cardRedo.length) { toast('ไม่มีอะไรให้ทำซ้ำ'); return; } const s = JSON.parse(cardRedo[cardRedo.length - 1]); cardUndo.push(JSON.stringify({ id: s.id, f: s.f, v: hub.items[s.id]?.[cardKey(s.f)] || null })); apply(cardRedo.pop()); saveSoon(); after(); }
  function after() { if (ui.cardForm !== F || !tiles.has(ui.cardSel)) { render(); return; } sync(); for (const id of tiles.keys()) drawTile(id); }
  const plNow = () => live || cardPlace(cur(), F);
  async function sync() {
    const it = cur(), pl = plNow(), r = it ? usedPic(it, F) : null;
    title.textContent = it ? `${it.id} · ${cardData(it).name}${F === 3 ? ' · ร่าง 3' : ''}` : 'ไม่มีตัวละคร';
    kIn.value = String(pl.k); kNum.value = pl.k.toFixed(2); xNum.value = String(pl.x); yNum.value = String(pl.y);
    const has = !!it?.[cardKey(F)];
    state.textContent = !r ? 'ตัวนี้ยังไม่มีภาพที่ใช้อยู่ของร่างนี้' : has ? 'จัดเองแล้ว (เกมใช้ค่านี้หลังกด "ส่งค่าเข้า Godot")' : 'ยังเป็นพอดีอัตโนมัติ (แบบที่เกมใช้อยู่)';
    for (const el of [kIn, kNum, xNum, yNum, resetBtn]) el.disabled = !r;
    resetBtn.disabled = !r || !has;
    undoBtn.disabled = !cardUndo.length; redoBtn.disabled = !cardRedo.length;
    for (const [id, t] of tiles) t.el.classList.toggle('on', id === ui.cardSel);
    if (it) rect = await drawCard(cv, it, F, S, pl, { ghost: true });
    if (!live && it) drawTile(it.id);
  }
  async function drawTile(id) { const t = tiles.get(id), it = hub.items[id]; if (!t || !it) return; await drawCard(t.cv, it, F, 2.4, null); t.mark.hidden = !it[cardKey(F)]; }
  // editor input: drag = move · wheel = size around the feet (bottom centre) · arrows = 1 unit (Shift 5)
  const toUnits = (e) => { const b = cv.getBoundingClientRect(); return [(e.clientX - b.left) / b.width * CARD.view[2], (e.clientY - b.top) / b.height * CARD.view[3]]; };
  cv.addEventListener('pointerdown', (e) => { if (!rect) return; cv.setPointerCapture(e.pointerId); cv.focus(); drag = { at: toUnits(e), pl: { ...plNow() }, moved: false }; cv.classList.add('grabbing'); });
  cv.addEventListener('pointermove', (e) => {
    if (!drag) return; const [ux, uy] = toUnits(e), dx = ux - drag.at[0], dy = uy - drag.at[1];
    if (!drag.moved && Math.hypot(dx, dy) < 0.3) return;
    if (!drag.moved) { drag.moved = true; push(); }
    live = clampPl({ ...drag.pl, x: Math.round((drag.pl.x + dx) * 4) / 4, y: Math.round((drag.pl.y + dy) * 4) / 4 }); sync();
  });
  const end = () => { if (!drag) return; const moved = drag.moved; drag = null; cv.classList.remove('grabbing'); if (moved && live) change(live, true); };
  cv.addEventListener('pointerup', end); cv.addEventListener('pointercancel', end);
  let wheelT = 0, wheelBase = null;
  cv.addEventListener('wheel', (e) => {
    if (!rect) return; e.preventDefault();
    if (!wheelBase) { push(); wheelBase = true; }
    const p = plNow(); live = clampPl({ ...p, k: p.k * (e.deltaY < 0 ? 1.03 : 1 / 1.03) }); sync();
    clearTimeout(wheelT); wheelT = setTimeout(() => { wheelBase = null; if (live) change(live, true); }, 350);
  }, { passive: false });
  let kStart = false;
  kIn.addEventListener('input', () => { if (!kStart) { push(); kStart = true; } live = clampPl({ ...plNow(), k: +kIn.value }); sync(); });
  kIn.addEventListener('change', () => { kStart = false; if (live) change(live, true); });
  for (const [el, key] of [[kNum, 'k'], [xNum, 'x'], [yNum, 'y']]) el.addEventListener('change', () => { const v = parseFloat(el.value); if (!Number.isFinite(v)) { sync(); return; } change({ ...cardPlace(cur(), F), [key]: v }); });
  cardApi = { undo, redo, nudge: (dx, dy) => { if (!rect) return false; change({ ...cardPlace(cur(), F), x: cardPlace(cur(), F).x + dx, y: cardPlace(cur(), F).y + dy }); return true; } };
  // grid of every creature (click = edit it)
  for (const it of chars) {
    const tcv = h('canvas', { class: 'card-tcv' }), mark = h('span', { class: 'card-mark', title: 'จัดเองแล้ว' }, '●');
    const el = h('button', { class: 'card-tile', title: `${it.id} ${it.name || ''}`, onclick: () => { ui.cardSel = it.id; live = null; sync(); cv.focus({ preventScroll: true }); } }, tcv, h('span', { class: 'small' }, it.id), mark);
    tiles.set(it.id, { el, cv: tcv, mark }); grid.append(el);
  }
  const formSeg = h('span', { class: 'seg', role: 'group', 'aria-label': 'ร่าง' }, [1, 3].map((f) => h('button', { class: F === f ? 'on' : '', 'aria-pressed': String(F === f), onclick: () => { ui.cardForm = f; render(); } }, `ร่าง ${f}`)));
  const field = (label, ...kids) => h('label', { class: 'card-field' }, h('span', { class: 'lbl' }, label), ...kids);
  m.append(
    h('div', { class: 'row' }, h('h2', {}, 'การ์ดร้านค้า'), formSeg, h('span', { class: 'sp' }),
      h('span', { class: 'small dim' }, 'ลากภาพ = ย้าย · หมุนล้อ / แถบ = ย่อขยาย · ลูกศร = ทีละ 1 (Shift = 5) · Ctrl+Z ย้อนกลับ · บันทึกเอง · กด "ส่งค่าเข้า Godot" ด้านบนเมื่อพอใจ')),
    h('div', { class: 'card-layout' },
      h('div', { class: 'card-ed panel' }, title, h('div', { class: 'card-wrap' }, cv),
        h('div', { class: 'row' }, field('ขนาด', kIn, kNum, h('span', { class: 'small faint' }, '×'))),
        h('div', { class: 'row' }, field('ซ้าย-ขวา', xNum), field('ขึ้น-ลง', yNum), h('span', { class: 'small faint' }, 'หน่วยการ์ด (การ์ดกว้าง 101)')),
        h('div', { class: 'row' }, undoBtn, redoBtn, h('span', { class: 'sp' }), resetBtn), state,
        h('p', { class: 'small faint' }, 'ส่วนจาง ๆ นอกกรอบ = ส่วนของภาพที่ถูกตัดออกในเกม · แสดงค่าพลังเลเวล 1')),
      grid));
  sync();
  for (const id of tiles.keys()) drawTile(id);
}
// keys (bound once): Ctrl+Z / Ctrl+Y, arrows — not while typing in a field
document.addEventListener('keydown', (e) => {
  if (ui.tab !== 'cards' || !cardApi || e.target.closest?.('input, select, textarea, dialog')) return;
  if ((e.ctrlKey || e.metaKey) && e.code === 'KeyZ' && !e.shiftKey) { e.preventDefault(); cardApi.undo(); return; } // physical keys (Thai layout)
  if ((e.ctrlKey || e.metaKey) && (e.code === 'KeyY' || (e.code === 'KeyZ' && e.shiftKey))) { e.preventDefault(); cardApi.redo(); return; }
  const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[e.key];
  if (d) { const n = e.shiftKey ? 5 : 1; if (cardApi.nudge(d[0] * n, d[1] * n)) e.preventDefault(); }
});
