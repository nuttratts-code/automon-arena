// Automon asset hub: rune objects tab "ไอเทม" (owner set 420, A1 B1 C1 D1 D2 D3). One card per rune: first set left, second set right;
// the owner picks the picture in use (★) or asks for a new drawing, types the new Thai / English name and a note. Saved by itself,
// one rune at a time, to art/hub/runes/latest.json (README "Rune objects tab"); nothing here goes into the game.
// Set 421 (owner A1 B1 C1 D1): the cards are grouped by tribe (by what the rune does, rest = กลาง) or by effect, one group can be shown alone,
// and the owner moves a rune to another tribe on its card.
// Loaded before app.js; uses its globals at call time (h, ui, saveFlash, TRIBES, tribeVar).
'use strict';

const RUNE_RAR = { common: 'ธรรมดา', rare: 'หายาก', legend: 'ตำนาน' };
const RUNE_SHOW = [['all', 'ทั้งหมด'], ['none', 'ยังไม่เลือก'], ['star', 'เลือกแล้ว'], ['redo', 'วาดใหม่'], ['old', 'ยังชื่อเดิม']];
const RUNE_ORDER = ['common', 'rare', 'legend'];
const RUNE_VIEW = [['tribe', 'ตามเผ่า'], ['eff', 'ตามผล']];
const runes = { list: null, groups: [], show: 'all', view: 'tribe', group: '', cards: new Map(), ui: null };

// groups of the view in use: [key, name, colour]; a rune is in exactly one of them
const runeTribes = () => [...TRIBES, ['mid', 'กลาง']];
const runeGroups = () => (runes.view === 'tribe' ? runeTribes().map(([k, th]) => [k, th, tribeVar(k === 'mid' ? '' : k)]) : runes.groups.map(([name]) => [name, name, 'var(--dim)']));
const runeGroup = (r) => (runes.view === 'tribe' ? r.v.tribe || r.tribe : r.group);

const runeIs = (r, show) => (show === 'all' ? true : show === 'star' ? r.v.star > 0 : show === 'redo' ? r.v.redo : show === 'old' ? !r.v.name : !r.v.star && !r.v.redo);
const runeName = (r) => r.v.name || r.name;

// one save at a time per rune; a change made while it runs is sent right after
function runeSend(r, leaving) {
  clearTimeout(r.timer); r.timer = 0;
  if (r.busy && !leaving) { r.again = true; return; }
  const rev = r.v.rev + (r.busy ? 1 : 0); // the page closes while a save runs: that one has taken the next rev
  r.busy = true; r.saving = runePost(r, rev, leaving);
}
async function runePost(r, rev, leaving) {
  const { star, redo, name, en, note, tribe } = r.v, say = r.say; r.say = '';
  try {
    const res = await fetch('/api/runes', { method: 'POST', keepalive: !!leaving, headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ id: r.id, rev, v: { star, redo, name, en, note, tribe } }) });
    const j = await res.json();
    if (res.status === 409) { const was = runeGroup(r); r.v = j.cur; r.again = false; runeFill(r); if (runeGroup(r) !== was) runeLayout(); saveFlash(`${r.id} ถูกแก้จากอีกแท็บ โหลดค่าล่าสุดแล้ว ให้แก้อีกครั้ง`, true); }
    else if (!res.ok) saveFlash('บันทึกไม่สำเร็จ: ' + (j.error || res.status), true);
    else { r.v.rev = j.rev; if (!r.again && !r.timer) saveFlash(say || 'บันทึกแล้ว'); }
  } catch { saveFlash('บันทึกไม่สำเร็จ Hub ปิดอยู่ เปิดใหม่แล้วแก้ช่องนี้อีกครั้ง', true); }
  r.busy = false;
  if (r.again) { r.again = false; runeSend(r); }
}
function runeLater(r) { clearTimeout(r.timer); r.timer = setTimeout(() => runeSend(r), 700); }
addEventListener('pagehide', () => { for (const r of runes.list || []) if (r.timer || r.again) runeSend(r, true); });
async function runesSaved() { for (const r of runes.list || []) { if (r.timer) runeSend(r); while (r.busy) await r.saving; } }

// what a card says about its own state; boxes the owner is typing in are never rewritten
function runePaint(r) {
  const c = runes.cards.get(r.id); if (!c) return;
  c.pics.forEach((b, i) => { if (b) { const on = r.v.star === i + 1; b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); } });
  c.redo.classList.toggle('on', r.v.redo); c.redo.setAttribute('aria-pressed', String(r.v.redo));
  const same = runes.list.filter((o) => o !== r && runeName(o) === runeName(r)).map((o) => o.id);
  c.was.replaceChildren(...[r.v.name ? h('span', {}, 'เดิม ' + r.name) : null, same.length ? h('span', { class: 'bad' }, 'ชื่อซ้ำกับ ' + same.join(', ')) : null].filter(Boolean));
}
function runeFill(r) { const c = runes.cards.get(r.id); if (c) { c.name.value = runeName(r); c.en.value = r.v.en; c.note.value = r.v.note; if (c.move) c.move.value = r.v.tribe || r.tribe; } runePaintAll(); }
function runePaintAll() {
  for (const r of runes.list) runePaint(r);
  for (const [b, v] of runes.ui?.tabs || []) {
    b.classList.toggle('on', runes.show === v); b.setAttribute('aria-pressed', String(runes.show === v));
    b.lastChild.textContent = String(runes.list.filter((r) => runeIs(r, v) && (!runes.group || runeGroup(r) === runes.group)).length);
  }
  for (const [b, g] of runes.ui?.chips || []) {
    b.classList.toggle('on', runes.group === g); b.setAttribute('aria-pressed', String(runes.group === g));
    b.lastChild.textContent = String(runes.list.filter((r) => runeIs(r, runes.show) && (!g || runeGroup(r) === g)).length);
  }
}
// the list is cut only when a filter is pressed, so a card never disappears under the pointer after a pick
function runeFilter() {
  for (const r of runes.list) runes.cards.get(r.id).el.hidden = !runeIs(r, runes.show) || (!!runes.group && runeGroup(r) !== runes.group);
  for (const s of runes.ui.sections) s.hidden = ![...s.querySelectorAll('.rune')].some((c) => !c.hidden);
  runes.ui.empty.hidden = runes.ui.sections.some((s) => !s.hidden);
}
// puts the cards (kept as they are, with what is typed in them) under the headings of the view in use; by tribe: common, rare, legend
function runeLayout() {
  const u = runes.ui, tribe = runes.view === 'tribe', groups = runeGroups(), y = scrollY;
  const order = tribe ? [...runes.list].sort((a, b) => RUNE_ORDER.indexOf(a.rarity) - RUNE_ORDER.indexOf(b.rarity)) : runes.list;
  u.sections = groups.map(([g, name, c]) => h('section', { class: tribe ? 'runetribe' : '', style: `--c: ${c}` }, h('h3', {}, name), h('div', { class: 'runegrid' }, order.filter((r) => runeGroup(r) === g).map((r) => runes.cards.get(r.id).el))));
  u.body.replaceChildren(...u.sections);
  runeFilter(); scrollTo(0, y);
}
// after a button of the bar: a page scrolled far down goes back to the first card shown; the bar stays at the top edge, under the pointer
function runeTop() {
  const y = runes.ui.body.getBoundingClientRect().top + scrollY - runes.ui.bar.offsetHeight;
  if (scrollY > y) scrollTo(0, y);
}
function runeView(view) {
  runes.view = view; runes.group = '';
  for (const [b, v] of runes.ui.views) { b.classList.toggle('on', v === view); b.setAttribute('aria-pressed', String(v === view)); }
  runes.ui.chips = [['', view === 'tribe' ? 'ทุกเผ่า' : 'ทุกกลุ่ม', 'var(--dim)'], ...runeGroups()].map(([g, name, c]) => [h('button', { 'data-g': g, style: `--c: ${c}`, onclick: () => { runes.group = g; runePaintAll(); runeFilter(); runeTop(); } }, name, h('b', {}, '0')), g]);
  runes.ui.chipBox.replaceChildren(...runes.ui.chips.map(([b]) => b));
  runeLayout(); runePaintAll();
}
// the owner moves a rune: the card goes to its new heading at once, the page stays where it is
function runeMove(r, to) {
  r.v.tribe = to === r.tribe ? '' : to; r.say = `ย้าย ${runeName(r)} ไปกลุ่ม ${runeTribes().find(([k]) => k === to)[1]} แล้ว`;
  if (runes.view === 'tribe') { runeLayout(); runes.cards.get(r.id).move.focus({ preventScroll: true }); }
  runePaintAll(); runeSend(r);
}

function runePic(r, i) {
  const p = r.sets[i], set = i ? 'ชุดสอง' : 'ชุดแรก';
  if (!p?.pic) return h('div', { class: 'runepic none' }, h('span', { class: 'runetray' }, r.passed ? 'มีแบบเดียว' : 'ยังไม่ได้วาด'), h('span', { class: 'runeobj' }, p?.obj || ''));
  const img = (k, cls) => h('img', { src: p.pic, width: p.w * k, height: p.h * k, alt: '', class: cls, loading: 'lazy' });
  return h('button', { class: 'runepic', 'aria-label': `ใช้รูป${set} ${p.obj}`, onclick: () => { const v = r.v; v.star = v.star === i + 1 ? 0 : i + 1; if (v.star) v.redo = false; runePaintAll(); runeSend(r); } },
    h('span', { class: 'runetray' }, img(5, 'big'), img(1, 'real'), h('span', { class: 'runestar', 'aria-hidden': 'true' }, '★')), h('span', { class: 'runeobj' }, p.obj));
}
function runeCard(r) {
  const c = {}, text = (key, attrs, after) => h('input', { type: 'text', autocomplete: 'off', spellcheck: 'false', ...attrs, oninput: (e) => { const t = e.target.value.trim(); r.v[key] = key === 'name' && t === r.name ? '' : t; runePaintAll(); runeLater(r); }, onchange: () => { if (r.timer) runeSend(r); after?.(); } });
  c.name = text('name', { class: 'runename', maxlength: 16, value: runeName(r), 'aria-label': `ชื่อไทยของ ${r.id}` }, () => { c.name.value = runeName(r); });
  c.en = text('en', { maxlength: 24, value: r.v.en, placeholder: 'ชื่ออังกฤษ', 'aria-label': `ชื่ออังกฤษของ ${r.id}` });
  c.was = h('p', { class: 'runewas' });
  c.pics = [0, 1].map((i) => runePic(r, i));
  const row = h('div', { class: 'runepics' }, c.pics);
  c.pics = c.pics.map((b) => (b.tagName === 'BUTTON' ? b : null));
  c.redo = h('button', { class: 'runeredo', onclick: () => { r.v.redo = !r.v.redo; if (r.v.redo) r.v.star = 0; runePaintAll(); runeSend(r); } }, 'วาดใหม่');
  c.note = h('textarea', { rows: 1, maxlength: 300, placeholder: 'โน้ตถึง Claude', 'aria-label': `โน้ตของ ${r.id}`, oninput: (e) => { r.v.note = e.target.value.trim(); runeLater(r); }, onchange: () => { if (r.timer) runeSend(r); } });
  c.note.value = r.v.note;
  if (r.tribe) { // a hub server started before set 421 sends no tribe: the tab then works as it did
    c.move = h('select', { 'aria-label': `กลุ่มเผ่าของ ${r.id}`, onchange: (e) => runeMove(r, e.target.value) }, runeTribes().map(([k, th]) => h('option', { value: k }, th)));
    c.move.value = r.v.tribe || r.tribe;
  }
  c.el = h('article', { class: 'rune', 'data-id': r.id },
    h('div', { class: 'runenames' }, c.name, c.en), c.was,
    h('p', { class: 'runeeff' }, r.eff), row,
    h('div', { class: 'runefoot' }, c.redo, c.note),
    h('p', { class: 'runeid' }, r.id, h('span', { class: 'r-' + r.rarity }, RUNE_RAR[r.rarity] || ''), r.passed ? h('span', {}, 'รูปผ่านแล้ว') : null, c.move ? h('label', { class: 'runemove' }, 'กลุ่มเผ่า', c.move) : null));
  runes.cards.set(r.id, c);
  return c.el;
}

function renderRunes(m) {
  m.append(h('p', { class: 'dim' }, 'กำลังเปิดรายการไอเทม'));
  // what is still waiting to be saved goes out first, then the list is read again (new pictures show without a restart)
  runesSaved().then(() => fetch('/api/runes')).then((r) => { if (!r.ok) throw new Error(String(r.status)); return r.json(); })
    .then((j) => { const at = new Map(j.groups.flatMap(([name, ids]) => ids.map((id) => [id, name]))); runes.groups = j.groups; runes.list = j.runes; for (const r of runes.list) r.group = at.get(r.id); if (ui.tab === 'runes') runeDraw(m); })
    .catch(() => { if (ui.tab === 'runes') m.replaceChildren(h('p', { class: 'bad' }, 'เปิดรายการไอเทมไม่ได้ ให้เปิด Hub ใหม่แล้วลองอีกครั้ง')); });
}
function runeDraw(m) {
  runes.cards.clear(); runes.show = 'all';
  if (!runes.list.length) { m.replaceChildren(h('p', { class: 'dim' }, 'ไม่พบรูปไอเทมในเครื่องนี้ บอก Claude ให้ดึงรูปลงมา')); return; }
  const tabs = RUNE_SHOW.map(([v, label]) => [h('button', { 'data-v': v, onclick: () => { runes.show = v; runePaintAll(); runeFilter(); runeTop(); } }, label, h('b', {}, '0')), v]);
  const views = RUNE_VIEW.map(([v, label]) => [h('button', { 'data-view': v, onclick: () => { runeView(v); runeTop(); } }, label), v]);
  const chipBox = h('div', { class: 'chips', role: 'group', 'aria-label': 'แสดงทีละกลุ่ม' }), body = h('div', { class: 'runebody' }), known = !!runes.list[0].tribe;
  for (const r of runes.list) runeCard(r);
  const empty = h('p', { class: 'dim', hidden: true }, 'ไม่มีไอเทมในกลุ่มนี้');
  const bar = h('div', { class: 'runebar' }, h('div', { class: 'seg runeshow', role: 'group', 'aria-label': 'แสดงเฉพาะ' }, tabs.map(([b]) => b)),
    h('div', { class: 'runeby' }, known ? h('div', { class: 'seg runeview', role: 'group', 'aria-label': 'จัดกลุ่ม' }, views.map(([b]) => b)) : null, chipBox));
  m.replaceChildren(h('h2', {}, 'ไอเทมแทนรูน'),
    h('p', { class: 'dim runehelp' }, 'กดรูปที่จะใช้ในเกม ซ้ายคือชุดแรก ขวาคือชุดสอง ทุกอย่างบันทึกเอง ชื่อและรูปยังไม่เข้าเกมจนกว่าคุณจะบอก Claude ว่าเลือกครบแล้ว'),
    bar, empty, body);
  runes.ui = { tabs, views, chips: [], chipBox, bar, body, sections: [], empty };
  runeView(known ? runes.view : 'eff');
}
