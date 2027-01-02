// Automon asset hub page (set 240). Plain DOM, textContent only (HARD RULE 7), no outside scripts.
'use strict';

const TRIBES = [
  ['steel', 'เหล็กกล้า'], ['fire', 'เพลิงเผา'], ['storm', 'สายฟ้า'], ['wind', 'วายุ'], ['spirit', 'ภูติ'], ['demon', 'อสูร'],
];
const TRIBE_TH = Object.fromEntries(TRIBES);
// set 349c C1 (owner): a boss is a character item with boss: true, shown in its own tab "บอส" (all character tools apply)
const tabOf = (it) => (it.kind !== 'character' ? 'other' : it.boss ? 'bosses' : 'chars');
const ITEM_TABS = ['chars', 'bosses', 'other'];
const KIND_TH = { character: 'ตัวละคร', scene: 'ฉาก', prop3d: 'โมเดล 3D', effect: 'เอฟเฟกต์', ui: 'UI' };
const STATUS = [
  ['none', 'ยังไม่เริ่ม'], ['wait-still', 'รอภาพนิ่ง'], ['pick', 'รอเลือกภาพ'], ['wait-video', 'รอท่ายืน'],
  ['claude', 'รอ Claude ทำเฟรม'], ['done', 'เฟรมเสร็จ'], ['ingame', 'อยู่ในเกมแล้ว'],
];
const STATUS_TH = Object.fromEntries(STATUS);
const TASK_TH = { 'frames+shadow': 'ตัดเฟรม + สร้างเงา', 'check+veo': 'ตรวจภาพ + เขียนพรอมต์วิดีโอ', eyecheck: 'ดูภาพพิกเซลด้วยตา' };
const taskTh = (q) => TASK_TH[q.task] || 'งานอื่น';
// what the owner does once Claude has finished, per task
const NEXT_TH = { 'frames+shadow': 'ถึงตาคุณ: เปิดขั้น "เฟรม" ติดดาวถ้าโอเค แล้วเปิดขั้น "เงา" ปรับต่อ',
  'check+veo:pass': 'ถึงตาคุณ: เปิดแท็บ "พรอมต์" ส่วน "ภาพส่ง Veo" ดาวน์โหลดภาพ + คัดลอกพรอมต์วิดีโอ ไปเจนใน Veo แล้ววางวิดีโอในขั้น "วิดีโอ" ติดดาว แล้วกด "ตัดเฟรม + สร้างเงา"',
  'check+veo:fail': 'ถึงตาคุณ: เปิดขั้น "พรอมต์" คัดลอกรุ่นที่ Claude แก้ไปเจนภาพใหม่ วางในขั้น "ภาพนิ่ง" แล้วส่งตรวจอีกครั้ง',
  eyecheck: 'ถึงตาคุณ: ดูจุดที่ Claude วงไว้ แก้เองด้วย "แก้พิกเซล" หรือเจนภาพใหม่' };
const nextTh = (q) => NEXT_TH[q.task === 'check+veo' ? `${q.task}:${q.result || 'pass'}` : q.task] || '';
const veoPrompt = (it, form) => it.prompts.filter((p) => p.kind === 'veo' && (p.form || 1) === form).pop();
// owner flow (set 240): still → "ส่งให้ Claude ตรวจ" → Claude checks the rules → pass: cut (3) + Veo input (4) + Veo prompt · fail: reasons + fixed Gemini prompt
function sendCheck(it, still) {
  hub.queue.push({ id: uid('q'), item: it.id, task: 'check+veo', still: still.id, step: 'still', form: ui.form, t: new Date().toISOString(),
    text: `ตรวจภาพนิ่งร่าง ${ui.form} (${fmtDate(still.t)}) ตามกฎ ถ้าผ่าน ตัดพื้น + ทำภาพส่ง Veo + เขียนพรอมต์วิดีโอ`, state: 'open', reply: '' });
  save().then(() => { toast('ส่งแล้ว พิมพ์ "ดูคิว" ในแชทให้ Claude ตรวจ'); render(); });
}
function checkBar(it) {
  const st = pick(it, 'still', ui.form) || latest(it, 'still', ui.form), waiting = openJobs(it.id).some((q) => q.task === 'check+veo');
  return h('div', { class: 'tools' },
    h('button', { class: 'primary', disabled: !st || waiting, onclick: () => sendCheck(it, st) }, 'ส่งให้ Claude ตรวจ + เขียนพรอมต์วิดีโอ'),
    h('span', { class: 'small dim' }, waiting ? 'ส่งแล้ว รอ Claude (พิมพ์ "ดูคิว" ในแชท)' : st ? `จะส่งภาพ${st.star ? 'ที่ติดดาว' : 'ล่าสุด'} (${fmtDate(st.t)}) · ผ่าน = ได้ภาพตัดพื้น + ภาพส่ง Veo + พรอมต์วิดีโอ · ไม่ผ่าน = เหตุผล + พรอมต์ Gemini รุ่นแก้` : 'วางภาพนิ่งก่อน ปุ่มนี้จึงจะกดได้'));
}
function veoPanel(it) {
  const p = veoPrompt(it, ui.form), pic = pick(it, 'veoin', ui.form) || latest(it, 'veoin', ui.form);
  const box = h('div', { class: 'panel', style: 'margin-bottom:12px' }, h('h3', { style: 'margin-top:0' }, `พรอมต์วิดีโอ (Veo) ร่าง ${ui.form}`));
  if (!p && !pic) { box.append(h('p', { class: 'dim small' }, 'ยังไม่มี — วางภาพนิ่งแล้วกด "ส่งให้ Claude ตรวจ + เขียนพรอมต์วิดีโอ" ในขั้นภาพนิ่ง')); return box; }
  box.append(h('div', { class: 'tools' },
    pic ? h('a', { class: 'btn primary', href: fileUrl(pic.file), download: `${it.id}_veo_input_f${ui.form}.png` }, 'ดาวน์โหลดภาพส่ง Veo') : null,
    p ? h('button', { class: 'primary', onclick: () => copy(p.text) }, 'คัดลอกพรอมต์วิดีโอ') : null,
    h('span', { class: 'small dim' }, 'ตั้งค่า Veo: 3.1 · Frames · 16:9 · 1080p · อัปโหลดภาพนี้ ไม่ใช่ภาพต้นฉบับ')));
  if (p) box.append(h('pre', { class: 'prompt' }, p.text), h('p', { class: 'small faint' }, `Claude เขียน ${fmtDate(p.t)} จากภาพนิ่งที่ตรวจผ่าน`));
  return box;
}
// set 262: jobs of the old video flow (check+veo, frames+shadow) are hidden with the switch off; free-text jobs always show
const OLD_TASKS = ['check+veo', 'frames+shadow'];
const jobShown = (q) => showOld || !OLD_TASKS.includes(q.task);
const openJobs = (id) => (hub.queue || []).filter((q) => q.item === id && q.state === 'open' && jobShown(q));
// owner A1: "ตัดเฟรม + สร้างเงา" runs on this computer right away (server calls Claude's scripts), no chat needed
let job = {};
async function pollJob() {
  const was = job.state;
  try { job = await api('/api/job'); } catch { return; }
  if (job.state === 'run') { if (was !== 'run') render(); else { const st = document.getElementById('jobStep'); if (st) st.textContent = job.step || ''; } setTimeout(pollJob, 1000); return; }
  if (was === 'run') {
    try { hub = await api('/api/hub'); } catch {}
    if (job.state === 'done') { ui.item = job.item; ui.step = 'frames'; ui.form = job.form || 1; ui.move = job.move || 'idle'; ui.sel = job.round || null; toast(job.warn ? 'ตัดเฟรมเสร็จ มีคำเตือน ดูแถบด้านบน' : 'ตัดเฟรมเสร็จ'); }
    else toast('ตัดเฟรมไม่สำเร็จ: ' + job.msg);
    render();
  }
}
async function startFrames(it, vid) {
  try { job = await api(`/api/frames?item=${encodeURIComponent(it.id)}&round=${encodeURIComponent(vid.id)}&form=${ui.form}&move=${encodeURIComponent(ui.move)}`, { method: 'POST' }); }
  catch (e) { toast(e.message); return; }
  render(); setTimeout(pollJob, 1000);
}
function autoFramesBar(it) {
  const vid = pick(it, 'video', ui.form, ui.move), busy = job.state === 'run';
  return h('div', { class: 'tools' },
    h('button', { class: 'primary', disabled: !vid || busy, onclick: () => startFrames(it, vid) }, 'ตัดเฟรม + สร้างเงา'),
    h('span', { class: 'small dim' }, busy ? 'กำลังทำงานอยู่ รอสักครู่' : vid ? `โปรแกรมจะแตกวิดีโอที่ติดดาว (ร่าง ${ui.form} ท่า${moveTh(ui.move)}) เป็น 32 เฟรม แล้ววางเงาบนเฟรมชุดใหม่ให้เอง ~10–60 วิ` : 'ติดดาววิดีโอของร่าง/ท่านี้ในขั้น "วิดีโอ" ก่อน ปุ่มนี้จึงจะกดได้'));
}
// owner C1 (set 246): the rarely used prompt + Veo-input steps are one "พรอมต์" tab at the end (ui.step 'veoin' opens it)
const STEPS = [
  ['still', 'ภาพนิ่ง + ตัดพื้น', 'คุณวางภาพ · ตัดพื้น · ไอคอน'],
  ['video', 'วิดีโอ', 'คุณวางวิดีโอ'],
  ['frames', 'เฟรม', 'กดปุ่ม โปรแกรมทำ'],
  ['shadow', 'เงา', 'คุณปรับ · เลือกเฟรม'],
  ['file', 'ไฟล์อื่น', '.pxo ฯลฯ'],
  ['prompt', 'พรอมต์', 'ภาพ + ภาพส่ง Veo'],
];
const BGS = [['checker', 'ตาราง'], ['magenta', 'ม่วงแดง'], ['black', 'ดำ'], ['white', 'ขาว'], ['arena', 'ฉาก']];
const STILL_CHECKS = [
  'อ่านออกว่าเผ่าอะไรจากสีและรูปทรง',
  'ดูเป็นสัตว์แฟนตาซี ไม่ใช่สัตว์ธรรมดา',
  'หน้าไม่ดุเกินไป',
  'ไม่มีสีชมพูบนตัว',
  'เห็นเต็มตัว หันซ้าย เท้าแตะพื้น (ภูติลอยได้)',
  'ไม่มีกรอบ เงา หรือพื้นติดมา',
];
// game numbers mirrored from godot/scripts/ui/stage3d.gd (TILE, SPR_H) — preview only
const TILE = 1.8, SPR_H = 1.7, RING_R = 0.84;
// sun: stage3d.gd sun (0.55, -0.72, -0.42) -> ground direction + shadow length per unit of height; the direction is one value for
// every creature (hub.settings.sunAngle, degrees, x right / z toward the camera) because there is one sun.
const SUN_DEFAULT_ANGLE = +(Math.atan2(-0.42, 0.55) * 180 / Math.PI).toFixed(1);
const SUN_REACH = Math.min(Math.hypot(0.55, 0.42) / 0.72, 1.4);
const sunDir = () => { const a = (hub.settings.sunAngle ?? SUN_DEFAULT_ANGLE) * Math.PI / 180; return { x: Math.cos(a), z: Math.sin(a) }; };
const SHADOW_DEFAULT = { feet: [0.5, 1], oval: { on: false, dx: 0, dy: 0, w: 0.8, h: 0.45, a: 1 }, cast: { len: 1, str: 0.5, ox: 0, oy: 0, blur: 0.3, k: null } };

let hub = null;
// set 262 (owner): parts outside the current flow (still batch → /pick → ★ → idle brief → PixelLab 8×150 ms → ★ → icon + shadow)
// are hidden from the screen only; data, files and old rounds stay. Switch "แสดงส่วนที่ซ่อน" (per browser) shows them again.
let showOld = false; try { showOld = localStorage.getItem('hubShowOld') === '1'; } catch { /* storage off */ }
const OLD_STEPS = ['video', 'file', 'prompt'];
// owner set 355 A1: every idle-frame display is hidden while the owner makes new frames; files + data are kept. The header switch
// "แสดงเฟรม" (hub.settings.showFrames, saved in hub.json) brings them back; the Godot export follows it (B1: no per-frame shadows while off).
const framesOn = () => hub?.settings?.showFrames === true;
const FRAME_FLOW = ['frames', 'framesStar'];
const ui = { tab: 'chars', item: null, step: 'still', form: 1, boardForm: 1, move: 'idle', bg: 'checker', sel: null, cmp: [], tribe: '', status: '', q: '', showArch: false };
try { if (localStorage.getItem('hubBoardForm') === '3') ui.boardForm = 3; } catch { /* storage off */ } // owner set 281: board shows ร่าง 1 or ร่าง 3

// ---------- helpers ----------
const $ = (id) => document.getElementById(id);
function h(tag, attrs, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) {
    if (v == null || v === false) continue;
    if (k === 'class') e.className = v;
    else if (k === 'style') e.style.cssText = v;
    else if (k.startsWith('on')) e.addEventListener(k.slice(2), v);
    else if (k === 'text') e.textContent = v;
    else e.setAttribute(k, v === true ? '' : v);
  }
  for (const k of kids.flat()) if (k != null && k !== false) e.append(k instanceof Node ? k : document.createTextNode(String(k)));
  return e;
}
const fileUrl = (rel) => '/f/' + rel.split('/').map(encodeURIComponent).join('/');
const isVideo = (f) => /\.(mp4|webm|mov)$/i.test(f);
const isImage = (f) => /\.(png|jpe?g|webp|gif)$/i.test(f);
const fmtDate = (t) => (t ? t.slice(0, 10) : '');
const uid = (p) => p + Math.random().toString(36).slice(2, 10);
// set 348 B1 (F8): an open dialog sits in the top layer, so a message under <body> would hide behind it → move the message into the dialog
function msgHost(el) { const host = document.querySelector('dialog[open]') || document.body; if (el.parentNode !== host) host.append(el); }
// set 399: a small question over whatever is open (also over the pixel editor); choices = [[value, label, class]…], Esc = '' (nothing done)
function askDlg(title, lines, choices) {
  return new Promise((ok) => {
    const d = h('dialog', { class: 'ask', 'aria-label': title }, h('h3', {}, title), lines.map((t) => h('p', {}, t)),
      h('div', { class: 'row' }, choices.map(([v, label, cls]) => h('button', { class: cls, onclick: () => d.close(v) }, label))));
    for (const ev of ['keydown', 'keyup']) d.addEventListener(ev, (e) => e.stopPropagation()); // the editor under it must not take these keys
    d.addEventListener('close', () => { d.remove(); ok(d.returnValue); });
    document.body.append(d); d.showModal();
  });
}
function toast(msg) { const t = $('toast'); msgHost(t); t.textContent = msg; t.classList.add('show'); clearTimeout(toast.k); toast.k = setTimeout(() => t.classList.remove('show'), 2200); }
const tribeVar = (t) => (t ? `var(--${t})` : 'var(--dim)');

async function api(path, opts = {}) {
  const r = await fetch(path, opts);
  const j = await r.json().catch(() => ({}));
  if (r.status === 409) { hub = j.hub; render(); throw new Error('ไฟล์ถูกแก้จากที่อื่น โหลดข้อมูลล่าสุดแล้ว ลองอีกครั้ง'); }
  if (r.status === 404 && j.error === 'not found') throw new Error('เซิร์ฟเวอร์คลังงานยังเป็นรุ่นเก่า ปิดแล้วเปิดใหม่ (npm run assets)');
  if (!r.ok) { if (opts.method === 'POST') saveFlash('บันทึกไม่สำเร็จ: ' + (j.error || r.statusText), true); throw new Error(j.error || r.statusText); }
  if (opts.method === 'POST') saveFlash(FLASH_TH[path.split('?')[0]] || 'บันทึกแล้ว');
  return j;
}
// big save notice (owner D1, set 247): green "✓ saved" at the bottom centre for 1.5 s after every write; a failure stays red until closed
const FLASH_TH = { '/api/sketch': 'ส่งให้ GPT ร่างแล้ว', '/api/sketchstyle': 'เปลี่ยนภาพแบบเส้นแล้ว', '/api/frames': 'เริ่มทำเฟรมแล้ว', '/api/export': 'ส่งเข้า Godot แล้ว', '/api/star': 'บันทึกแล้ว · ใช้อันนี้' };
function saveFlash(msg, bad) {
  let el = $('saveFlash');
  if (!el) el = h('div', { id: 'saveFlash', role: 'status', 'aria-live': 'polite' });
  msgHost(el);
  clearTimeout(saveFlash.k);
  el.className = 'show' + (bad ? ' bad' : '');
  el.replaceChildren(...[h('span', { class: 'ic' }, bad ? '!' : '✓'), h('span', {}, msg), bad ? h('button', { class: 'ghost', 'aria-label': 'ปิด', onclick: () => el.classList.remove('show') }, '×') : null].filter(Boolean));
  if (!bad) saveFlash.k = setTimeout(() => el.classList.remove('show'), 1500);
}
// header save light (set 246 UI pass): the owner sees every change land
function saveState(t, cls) { const s = $('saveState'); if (s) { s.textContent = t; s.className = 'small ' + (cls || 'faint'); } }
async function save() {
  // keep the same hub object (open editors hold references into it); only take the new rev
  clearTimeout(saveT); saveT = 0; saveState('กำลังบันทึก…');
  try { const j = await api('/api/hub', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(hub) }); hub.rev = j.rev; saveState('บันทึกแล้ว ' + new Date().toTimeString().slice(0, 5), 'ok'); return true; }
  catch (e) { toast(e.message); saveState('บันทึกไม่สำเร็จ', 'bad'); return false; }
}
let saveT = 0;
async function flushSave() { if (!saveT) return true; clearTimeout(saveT); saveT = 0; return save(); } // a waiting autosave goes out before the page takes the server's copy
// set 348 F1: take the server's whole hub IN PLACE — open editors keep their item / round objects, every other server change (e.g. a Claude frames round) is kept
function syncObj(old, nu) { for (const k of Object.keys(old)) if (!(k in nu)) delete old[k]; return Object.assign(old, nu); }
function adoptHub(fresh) {
  const plain = (v) => v && typeof v === 'object' && !Array.isArray(v);
  for (const k of Object.keys(hub.items)) if (!fresh.items[k]) delete hub.items[k];
  for (const [k, fi] of Object.entries(fresh.items)) {
    const old = hub.items[k];
    if (!old) { hub.items[k] = fi; continue; }
    const byId = new Map(old.rounds.map((x) => [x.id, x]));
    syncObj(old, { ...fi, rounds: fi.rounds.map((x) => (byId.has(x.id) ? syncObj(byId.get(x.id), x) : x)) });
  }
  for (const [k, v] of Object.entries(fresh)) if (k !== 'items') { if (plain(v) && plain(hub[k])) syncObj(hub[k], v); else hub[k] = v; }
}
async function hubRefresh() { await flushSave(); adoptHub(await api('/api/hub')); }
// set 348 F2 + D1 (F13): the page keeps watching a GPT sketch job after the editor closes; an error shows once, only for a run this page started
const skRuns = { mine: new Set(), seen: new Set(), ack: new Set(), editor: false }; // job.t of runs started here · results handled · errors already shown · a sketch editor is open (it shows the result itself)
let skWatchT = 0;
async function skLand(job) { // idempotent: the finished round enters the page once
  if (job.state !== 'done' || !job.round || !hub.items[job.item] || hub.items[job.item].rounds.some((x) => x.id === job.round)) return false;
  try { await hubRefresh(); } catch (e) { toast('โหลดภาพร่างไม่ได้: ' + e.message); return false; }
  return true;
}
async function skWatch() {
  clearTimeout(skWatchT);
  let s; try { s = await api('/api/sketch'); } catch { skWatchT = setTimeout(skWatch, 5000); return; }
  const j = s.job || {};
  if (j.state === 'run') { skWatchT = setTimeout(skWatch, 3000); return; }
  if (!skRuns.mine.has(j.t) || skRuns.seen.has(j.t)) return;
  if (skRuns.editor) { skWatchT = setTimeout(skWatch, 3000); return; } // the open editor's own poll lands it; keep watching in case the editor closes first
  skRuns.seen.add(j.t);
  if (j.state === 'done' && (await skLand(j))) { if (!document.querySelector('dialog[open]')) render(); toast(`GPT ร่างเส้นให้ ${j.item} เสร็จแล้ว`); }
  else if (j.state === 'error') { skRuns.ack.add(j.t); toast(`ร่างเส้นให้ ${j.item} ไม่สำเร็จ: ${j.msg}`); }
}
function saveSoon() { clearTimeout(saveT); saveState('มีการแก้ไข…'); saveT = setTimeout(save, 600); }

// ---------- model ----------
const live = (it, slot) => it.rounds.filter((r) => r.slot === slot && !r.archived);
function pick(it, slot, form, move) {
  const rs = live(it, slot).filter((r) => (!form || (r.form || 1) === form) && (!move || !r.move || r.move === move));
  return rs.filter((r) => r.star).pop() || null;
}
function latest(it, slot, form, move) {
  const rs = live(it, slot).filter((r) => (!form || (r.form || 1) === form) && (!move || !r.move || r.move === move));
  return rs.filter((r) => r.star).pop() || rs[rs.length - 1] || null;
}
// set 262 (owner A1 B1 C1 D1): overview progress = the current flow in 8 steps; status = the next step not done
// set 281 (owner A1): every step is per form (f = 1 or 3); form 3 has its own idle brief (brief.idle3), concept stays shared
// [key, done label (bar), next-step text, whose turn, test(it, f)]
const FLOW = [
  ['still', 'มีภาพนิ่ง', 'เลือกภาพที่ /pick', 'owner', (it, f) => live(it, 'still').some((r) => (r.form || 1) === f)],
  ['star', '★ ภาพนิ่ง', 'ติดดาวภาพนิ่ง', 'owner', (it, f) => !!(pick(it, 'still', f) || pick(it, 'cut', f))],
  ['brief', 'ร่างท่ายืน', 'Claude ร่างท่ายืน', 'claude', (it, f) => !!(it.brief?.[fk('idle', f)]?.th || '').trim()],
  ['briefOk', 'ยืนยันท่ายืน', 'ยืนยันร่างท่ายืน', 'owner', (it, f) => !!it.brief?.[fk('idle', f)]?.ok],
  ['frames', 'เฟรมท่ายืน', 'โคลน ★ เป็น 8 เฟรมแล้ววาดเอง', 'owner', (it, f) => live(it, 'frames').some((r) => (r.form || 1) === f && (!r.move || r.move === 'idle'))],
  ['framesStar', '★ เฟรม', 'ดู GIF แล้วติดดาวเฟรม', 'owner', (it, f) => !!pick(it, 'frames', f, 'idle')],
  ['icon', 'ไอคอน', 'ทำไอคอน', 'owner', (it, f) => live(it, 'icon').some((r) => (r.form || 1) === f)],
  ['shadow', 'เงา', 'ปรับเงา', 'owner', (it, f) => !!it[fk('shadow', f)]],
];
const FLOW_ST = Object.fromEntries(FLOW.map(([k, , next, who]) => ['f-' + k, { next, who }]));
const FLOW_STATUS = [...FLOW.map(([k, , next]) => ['f-' + k, 'ถัดไป: ' + next]), ['f-done', 'ครบทุกขั้น'], ['ingame', 'อยู่ในเกมแล้ว']];
const flowList = () => (framesOn() ? FLOW : FLOW.filter(([k]) => !FRAME_FLOW.includes(k))); // set 355 A1: frame steps leave the flow while frames are hidden
const flowDone = (it, f = 1) => flowList().map((x) => x[4](it, f));
const useFlow = (it) => !showOld && it.kind === 'character';
const statusTh = (st) => (FLOW_ST[st] ? 'ถัดไป: ' + FLOW_ST[st].next : st === 'f-done' ? 'ครบทุกขั้น' : STATUS_TH[st] || st);
const dotCls = (st) => 'dot ' + (FLOW_ST[st] ? 'who-' + FLOW_ST[st].who : st === 'f-done' ? 'st-done' : 'st-' + st);
const flowMissing = (it, f = 1) => { const d = flowDone(it, f), miss = flowList().filter((f, i) => !d[i]).map((f) => f[1]); return miss.length ? 'ขาด: ' + miss.join(' · ') : 'ครบทุกขั้น'; };
const statusOk = (it, v, f = 1) => !v || (v.startsWith('who-') ? FLOW_ST[status(it, f)]?.who === v.slice(4) : status(it, f) === v);
function flowBar(it, mini, f = 1) {
  const d = flowDone(it, f), nx = d.indexOf(false);
  return h('div', { class: 'flowbar' + (mini ? ' mini' : ''), title: (f === 3 ? 'ร่าง 3 · ' : '') + flowMissing(it, f), 'aria-label': 'ความคืบหน้า ' + d.filter(Boolean).length + '/' + d.length },
    flowList().map(([, label, , who], i) => h('i', { class: (d[i] ? 'on' : '') + (i === nx ? ' nx who-' + who : ''), title: `${i + 1} ${label} ${d[i] ? '✓' : '—'}` })));
}
function status(it, f = 1) {
  if (useFlow(it)) { if (it.inGame) return 'ingame'; const i = flowDone(it, f).indexOf(false); return i < 0 ? 'f-done' : 'f-' + flowList()[i][0]; }
  if (it.inGame) return 'ingame';
  if (it.kind !== 'character') return it.rounds.some((r) => !r.archived) ? 'done' : 'none';
  if (framesOn() && pick(it, 'frames', f, 'idle')) return 'done';
  if (live(it, 'video').length) return 'claude';
  if (pick(it, 'still', f)) return 'wait-video';
  if (live(it, 'still').length) return 'pick';
  if (it.prompts.length) return 'wait-still';
  return 'none';
}
// board picture (owner set 241): the round the owner picked ("ใช้เป็นภาพหน้าภาพรวม"), else the cut (★ first, form 1),
// else the newest starred still / idle frames, so a new ★ shows on the board at once
function thumbRound(it, f = 1) {
  if (f === 3) return it.kind === 'character' ? usedPic(it, 3) : null; // set 281: board on ร่าง 3 = the form-3 picture in use (the board pin is form 1)
  const own = it.thumb && it.rounds.find((r) => r.id === it.thumb && !r.archived && isImage(r.file));
  if (own) return own;
  if (it.kind === 'character') { const u = usedPic(it, 1); if (u) return u; }
  const byTime = (a, b) => (a.t || '').localeCompare(b.t || '');
  const cuts = it.rounds.filter((r) => !r.archived && r.slot === 'cut' && (r.form || 1) === 1 && isImage(r.file)).sort(byTime);
  if (cuts.length) return cuts.filter((r) => r.star).pop() || cuts.pop();
  const pics = it.rounds.filter((r) => !r.archived && (framesOn() ? ['still', 'frames'] : ['still']).includes(r.slot) && (r.form || 1) === 1 && (!r.move || r.move === 'idle') && isImage(r.file));
  return pics.filter((r) => r.star).sort(byTime).pop() || pics.sort(byTime).pop() || it.rounds.find((r) => !r.archived && isImage(r.file));
}
// The picture every page uses (owner set 248 A1): ONE ★ across the original stills and their cuts of a form, picked in the
// still step (the server keeps a single ★ across both slots). No ★ = the cut of the newest still, else that still.
function usedPic(it, form = 1) {
  if (!it) return null;
  const byT = (a, b) => (a.t || '').localeCompare(b.t || '');
  const rs = it.rounds.filter((r) => (r.slot === 'still' || r.slot === 'cut') && !r.archived && (r.form || 1) === form && isImage(r.file)).sort(byT);
  const st = rs.filter((r) => r.star).pop();
  if (st) return st;
  const still = rs.filter((r) => r.slot === 'still').pop();
  return cutOf(it, still) || still || rs.pop() || null;
}
// set 267 (owner A1 B1 C1): per-form data on an item — form 1 keeps the old key, form 3 adds '3' (shadow3, scale3, iconCrop3)
const fk = (base, f) => (f === 3 ? base + '3' : base);
function itemOfRound(r) { for (const it of Object.values(hub.items)) if (it.rounds.includes(r)) return it; return null; }
// Facing (owner set 248, round 2): what the still step shows is what every page and the game (our side) show. A still / cut is
// drawn as its file, mirrored when ⇋ กลับข้าง is on; every other picture of a creature (video, frames, Veo input, icon) turns the
// same way as the picture in use. Files are never changed.
function mirrorOf(r) {
  if (!r) return false;
  const it = itemOfRound(r);
  if (!it || it.kind !== 'character' || r.slot === 'still' || r.slot === 'cut') return !!r.flip;
  return !!usedPic(it, r.form || 1)?.flip;
}
const flipped = (el, r) => { if (mirrorOf(r)) el.classList.add('flipx'); return el; };
function mirrorCanvas(c) { const o = document.createElement('canvas'); o.width = c.width; o.height = c.height; const g = o.getContext('2d'); g.translate(c.width, 0); g.scale(-1, 1); g.drawImage(c, 0, 0); return o; }
function stepHas(it, step) {
  if (step === 'still') return it.rounds.some((r) => ['still', 'cut'].includes(r.slot) && r.star && !r.archived);
  if (step === 'prompt') return it.prompts.length > 0;
  if (step === 'shadow') return !!it[fk('shadow', ui.form)];
  return it.rounds.some((r) => r.slot === step && r.star && !r.archived);
}

// ---------- images ----------
const imgCache = new Map();
function loadImg(rel) {
  if (!imgCache.has(rel)) imgCache.set(rel, new Promise((ok, bad) => { const i = new Image(); i.onload = () => ok(i); i.onerror = bad; i.src = fileUrl(rel); }));
  return imgCache.get(rel);
}
// a picture with a flat green (or magenta) background → transparent canvas; pictures with alpha pass through.
// Same rule as key_alpha() in veo_prep.py — change both: only background touching the picture edge is removed, plus
// enclosed gaps whose colour is mostly close to the background; key-coloured paint inside the body (runes, stripes) stays.
function keyAlpha(p, w, hh) {
  const N = w * hh, bd = [[], [], []];
  const take = (x, y) => { const i = (y * w + x) * 4; bd[0].push(p[i]); bd[1].push(p[i + 1]); bd[2].push(p[i + 2]); };
  for (let y = 0; y < hh; y++) for (let x = 0; x < w; x++) { if (y < 4 || y >= hh - 4 || x < 4 || x >= w - 4) take(x, y); else x = w - 5; }
  const med = bd.map((a) => a.sort((u, v) => u - v)[a.length >> 1]);
  const mag = med[1] < Math.min(med[0], med[2]);
  const [lo, hi] = mag ? [40, 110] : [24, 70];
  if ((mag ? Math.min(med[0], med[2]) - med[1] : med[1] - Math.max(med[0], med[2])) <= lo) return null; // border is not a key colour
  const k = new Int16Array(N);
  for (let j = 0, i = 0; j < N; j++, i += 4) k[j] = mag ? Math.min(p[i], p[i + 2]) - p[i + 1] : p[i + 1] - Math.max(p[i], p[i + 2]);
  const lab = new Int32Array(N), stack = new Int32Array(N), bgComp = [0];
  let n = 0;
  for (let s0 = 0; s0 < N; s0++) {
    if (lab[s0] || k[s0] <= lo) continue;
    n++; let top = 0, size = 0, close = 0, edge = false; stack[top++] = s0; lab[s0] = n;
    while (top) {
      const j = stack[--top], x = j % w, y = (j / w) | 0, i = j * 4; size++;
      if (Math.hypot(p[i] - med[0], p[i + 1] - med[1], p[i + 2] - med[2]) < 65) close++;
      if (x === 0 || y === 0 || x === w - 1 || y === hh - 1) edge = true;
      if (x > 0 && !lab[j - 1] && k[j - 1] > lo) { lab[j - 1] = n; stack[top++] = j - 1; }
      if (x < w - 1 && !lab[j + 1] && k[j + 1] > lo) { lab[j + 1] = n; stack[top++] = j + 1; }
      if (y > 0 && !lab[j - w] && k[j - w] > lo) { lab[j - w] = n; stack[top++] = j - w; }
      if (y < hh - 1 && !lab[j + w] && k[j + w] > lo) { lab[j + w] = n; stack[top++] = j + w; }
    }
    bgComp[n] = edge || (close * 2 > size && size >= 20) ? 1 : 0;
  }
  const a = new Uint8ClampedArray(N).fill(255), bg = new Uint8Array(N);
  for (let j = 0; j < N; j++) if (bgComp[lab[j]]) { bg[j] = 1; a[j] = Math.round(255 * Math.min(1, Math.max(0, (hi - k[j]) / (hi - lo)))); }
  let ring = bg; // despill ring = background grown by 2 px
  for (let it = 0; it < 2; it++) {
    const nx = ring.slice();
    for (let j = 0; j < N; j++) if (!ring[j]) { const x = j % w; if ((x > 0 && ring[j - 1]) || (x < w - 1 && ring[j + 1]) || (j >= w && ring[j - w]) || (j < N - w && ring[j + w])) nx[j] = 1; }
    ring = nx;
  }
  return { a, ring, mag };
}
function keyed(img, sx = 0, sy = 0, sw = img.naturalWidth, sh = img.naturalHeight) {
  const c = document.createElement('canvas'); c.width = sw; c.height = sh;
  const g = c.getContext('2d', { willReadFrequently: true });
  g.drawImage(img, sx, sy, sw, sh, 0, 0, sw, sh);
  const d = g.getImageData(0, 0, sw, sh), p = d.data;
  if (p[3] < 250) return c; // already transparent
  const ka = keyAlpha(p, sw, sh);
  if (!ka) return c;
  for (let j = 0, i = 0; j < ka.a.length; j++, i += 4) {
    p[i + 3] = ka.a[j];
    if (!ka.ring[j]) continue;
    const r = p[i], gg = p[i + 1], b = p[i + 2];
    if (ka.mag) { p[i] = Math.min(r, Math.max(gg, b) * 1.05); p[i + 2] = Math.min(b, Math.max(gg, r) * 1.05); }
    else p[i + 1] = Math.min(gg, Math.max(r, b) * 1.05);
  }
  g.putImageData(d, 0, 0);
  return c;
}
// the cut made from a still: cuts carry `from`; older owner uploads share the still's file hash
const fileHash = (f) => (String(f).match(/_([0-9a-f]{8})\.\w+$/) || [])[1];
function cutOf(it, st) {
  if (!st || st.slot !== 'still') return null;
  const hs = fileHash(st.file);
  const cs = it.rounds.filter((r) => r.slot === 'cut' && !r.archived && (r.form || 1) === (st.form || 1) && (r.from === st.id || (!r.from && hs && fileHash(r.file) === hs)));
  return cs.filter((r) => r.star).pop() || cs[cs.length - 1] || null;
}
// ตัดพื้น button: cut the still in the page, save it as a new "cut" round linked to the still (the still is kept)
async function makeCut(it, st) {
  toast('กำลังตัดพื้น…');
  try {
    const img = await loadImg(st.file), c = keyed(img);
    const p = c.getContext('2d').getImageData(0, 0, c.width, c.height).data;
    if (p[3] > 8 && p[p.length - 1] > 8) { toast('ตัดไม่ได้: ขอบภาพไม่ใช่พื้นเขียวหรือม่วงแดงเรียบ'); return; }
    let x0 = c.width, y0 = c.height, x1 = -1, y1 = -1;
    for (let y = 0; y < c.height; y++) for (let x = 0; x < c.width; x++) if (p[(y * c.width + x) * 4 + 3] > 8) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    if (x1 < 0) { toast('ตัดไม่ได้: ไม่เหลือตัวละครหลังตัดพื้น'); return; }
    const o = document.createElement('canvas'); o.width = x1 - x0 + 1; o.height = y1 - y0 + 1;
    o.getContext('2d').drawImage(c, x0, y0, o.width, o.height, 0, 0, o.width, o.height);
    const blob = await new Promise((ok) => o.toBlob(ok, 'image/png'));
    const q = new URLSearchParams({ item: it.id, slot: 'cut', name: (st.orig || 'still').replace(/\.\w+$/, '') + '_cut.png', from: st.id });
    if (it.kind === 'character') q.set('form', String(st.form || ui.form));
    hub = await api('/api/upload?' + q, { method: 'POST', body: blob });
    const nc = hub.items[it.id].rounds.at(-1), src = hub.items[it.id].rounds.find((x) => x.id === st.id);
    if (src?.flip && nc) { nc.flip = true; await save(); }
    if (nc) ui.sel = nc.id; toast('ตัดพื้นแล้ว ภาพตัดพื้นนี้คือภาพที่ใช้ตอนนี้ (ภาพต้นฉบับยังอยู่)');
  } catch (e) { toast('ตัดพื้นไม่ได้: ' + e.message); }
  render();
}
// owner set 257 D1: meta.pingpong = play 1→n→2 (n frames kept once; PixelLab idles do not loop by themselves). Returns frame indexes of one loop.
function frameSeq(meta) {
  const n = meta?.n || (meta?.cols || 1) * (meta?.rows || 1), a = [...Array(n).keys()];
  return meta?.pingpong && n > 2 ? a.concat(a.slice(1, -1).reverse()) : a;
}
// set 371b (owner): every frame of an idle loop lasts the same ms (drops the set 298 C2 first-frame hold ×3)
function holdMs(ms) { return ms; }
function seqAt(seq, ms, t) { return seq[Math.floor(t / ms) % seq.length] ?? seq[0]; } // frame index at time t (ms)
function sheetFrame(img, meta, i) {
  const n = meta.n || meta.cols * meta.rows, k = i % n;
  return [(k % meta.cols) * meta.fw, Math.floor(k / meta.cols) * meta.fh, meta.fw, meta.fh];
}
// auto check of a still (feature 5): background colour, body inside the middle 80 %, pink on the body
function analyse(img) {
  const W = 256, s = W / img.naturalWidth, H = Math.max(1, Math.round(img.naturalHeight * s));
  const c = document.createElement('canvas'); c.width = W; c.height = H;
  const g = c.getContext('2d', { willReadFrequently: true }); g.drawImage(img, 0, 0, W, H);
  const p = g.getImageData(0, 0, W, H).data;
  const px = (x, y) => { const i = (y * W + x) * 4; return [p[i], p[i + 1], p[i + 2], p[i + 3]]; };
  // border pixels (2 px inside, so a thin painted frame shows up as "not flat")
  const edge = [];
  for (let x = 0; x < W; x += 2) for (const y of [2, H - 3]) edge.push(px(x, y));
  for (let y = 0; y < H; y += 2) for (const x of [2, W - 3]) edge.push(px(x, y));
  const out = [];
  const med = (k) => edge.map((e) => e[k]).sort((a, b) => a - b)[edge.length >> 1];
  const bgc = [med(0), med(1), med(2), med(3)];
  const dist = (q) => Math.abs(q[0] - bgc[0]) + Math.abs(q[1] - bgc[1]) + Math.abs(q[2] - bgc[2]);
  const flat = edge.filter((e) => (bgc[3] < 20 ? e[3] < 20 : dist(e) < 60)).length / edge.length;
  const [R, G, B] = bgc;
  if (bgc[3] < 20) out.push(['ok', 'พื้นโปร่งใสแล้ว']);
  else if (flat < .85) out.push(['bad', 'พื้นไม่เรียบ หรือมีกรอบ/เงา/พื้นติดมา']);
  else if (G > 220 && R < 60 && B < 60) out.push(['ok', 'พื้นเขียว #00FF00 สะอาด']);
  else if (G - Math.max(R, B) > 40) out.push(['warn', 'พื้นเขียวแต่ไม่ใช่ #00FF00 แท้ (ตัดได้ ระวังขอบ)']);
  else if (Math.min(R, B) - G > 60) out.push([R > 230 && B > 230 && G < 40 ? 'ok' : 'warn', R > 230 && B > 230 && G < 40 ? 'พื้นม่วงแดง #FF00FF สะอาด' : 'พื้นม่วงแดงแต่ไม่ใช่ #FF00FF แท้']);
  else out.push(['warn', 'พื้นเป็นสีเรียบ แต่ไม่ใช่เขียวหรือม่วงแดง']);
  let x0 = W, y0 = H, x1 = -1, y1 = -1, pink = 0, body = 0;
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const q = px(x, y), [r, gg, b, a] = q;
    const bg = a < 20 || (bgc[3] >= 20 && dist(q) < 90);
    if (bg) continue;
    body++; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y;
    if (r > 200 && b > 140 && gg < 150 && r - gg > 70) pink++;
  }
  if (x1 >= 0) {
    const m = Math.min(x0 / W, (W - 1 - x1) / W, y0 / H, (H - 1 - y1) / H);
    out.push(m >= .08 ? ['ok', `ตัวอยู่ในกรอบกลาง เหลือขอบ ${Math.round(m * 100)}%`] : ['warn', `ตัวชิดขอบ (เหลือ ${Math.round(m * 100)}%) อาจโดนตัดตอนทำวิดีโอ`]);
    const pr = pink / Math.max(1, body);
    out.push(pr < .002 ? ['ok', 'ไม่เจอสีชมพูบนตัว'] : ['warn', `เจอสีชมพู ${(pr * 100).toFixed(1)}% ของตัว`]);
  }
  return out;
}

// ---------- rail ----------
function renderRail() {
  const chips = $('tribeChips'); chips.replaceChildren();
  chips.append(h('button', { class: ui.tribe ? '' : 'on', style: '--c: var(--dim)', onclick: () => { ui.tribe = ''; render(); } }, 'ทุกเผ่า'));
  for (const [t, th] of TRIBES) chips.append(h('button', { class: ui.tribe === t ? 'on' : '', style: `--c: ${tribeVar(t)}`, onclick: () => { ui.tribe = ui.tribe === t ? '' : t; render(); } }, th));
  const sf = $('statusFilter');
  if (!sf.options.length) { sf.append(h('option', { value: '' }, 'ทุกสถานะ')); for (const [k, v] of STATUS) sf.append(h('option', { value: k }, v)); }
  sf.value = ui.status;
  const list = $('list'); list.replaceChildren();
  // owner B1 (set 246 UI pass): the rail only shows while a creature is open, as a quick switcher (own search, no board filters)
  const rq = (ui.railQ || '').trim().toLowerCase();
  const items = Object.values(hub.items).filter((it) => tabOf(it) === ui.tab
    && (!rq || it.id.toLowerCase().includes(rq) || (it.name || '').toLowerCase().includes(rq)));
  const groups = ui.tab === 'other' ? Object.keys(KIND_TH).filter((k) => k !== 'character').map((k) => [k, KIND_TH[k], 'var(--dim)']) : TRIBES.map(([t, th]) => [t, th, tribeVar(t)]);
  for (const [g, label, c] of groups) {
    const rows = items.filter((it) => (ui.tab === 'other' ? it.kind : it.tribe) === g);
    if (!rows.length) continue;
    list.append(h('div', { class: 'grp', style: `--c: ${c}` }, label));
    for (const it of rows) {
      const st = status(it, ui.form);
      list.append(h('button', { class: ui.item === it.id ? 'on' : '', title: `${it.id} ${it.name || ''} · ${statusTh(st)}`, onclick: () => openItem(it.id) },
        h('span', { class: dotCls(st) }), h('span', { class: 'id' }, it.id), h('span', { class: 'nm' }, it.name || ''),
        openJobs(it.id).length ? h('span', { class: 'badge', title: openJobs(it.id).map(taskTh).join(', ') }, 'รอ Claude') : null,
        useFlow(it) ? flowBar(it, true, ui.form) : null)); // set 262 (owner): the rail shows the same 8-step bar
    }
  }
  if (ui.tab === 'other') list.append(h('button', { class: 'ghost', onclick: newItemDialog }, '+ เพิ่มรายการใหม่'));
}
function filtered(kindOk) {
  const q = ui.q.trim().toLowerCase();
  return Object.values(hub.items).filter((it) => kindOk(it)
    && (!ui.tribe || it.tribe === ui.tribe || it.tribe2 === ui.tribe)
    && statusOk(it, ui.status, ui.boardForm)
    && (!q || it.id.toLowerCase().includes(q) || (it.name || '').toLowerCase().includes(q)));
}
function openItem(id) { ui.item = id; ui.sel = null; ui.cmp = []; const it = hub.items[id]; if (it.kind !== 'character' && ['prompt', 'shadow', 'cut', 'veoin', 'frames'].includes(ui.step)) ui.step = 'file'; render(); window.scrollTo(0, 0); }

// ---------- main views ----------
function render() {
  document.querySelectorAll('#tabs button').forEach((b) => b.classList.toggle('on', b.dataset.tab === ui.tab));
  const open = hub.queue.filter((q) => q.state === 'open').length;
  $('qCount').textContent = open ? String(open) : '';
  const it = ui.item && hub.items[ui.item];
  const itemOpen = !!it && ITEM_TABS.includes(ui.tab) && tabOf(it) === ui.tab;
  $('rail').hidden = !itemOpen;
  document.querySelector('.shell').style.gridTemplateColumns = $('rail').hidden ? '1fr' : '';
  if (itemOpen) renderRail();
  const m = $('main'); m.replaceChildren();
  document.documentElement.style.setProperty('--tribe', it && it.kind === 'character' ? tribeVar(it.tribe) : 'var(--dim)');
  if (ui.tab === 'library') return renderLibrary(m);
  if (ui.tab === 'queue') return renderQueue(m);
  if (ui.tab === 'team') return renderTeam(m);
  if (ui.tab === 'cards') return renderCards(m); // set 342: cards.js
  if (ui.tab === 'vfx') return renderVfx(m); // set 411zh: vfx.js
  if (ui.tab === 'runes') return renderRunes(m); // set 420: runes.js
  if (it && tabOf(it) === ui.tab) return renderItem(m, it);
  renderBoard(m);
}

// owner A1 (set 246 UI pass): one row of 8 per tribe, quiet empty tiles; search + tribe + status filters on top (filter in place, typing keeps focus)
function renderBoard(m) {
  const other = ui.tab === 'other';
  const items = Object.values(hub.items).filter((it) => tabOf(it) === (ITEM_TABS.includes(ui.tab) ? ui.tab : 'chars'));
  const oneForm = other || ui.tab === 'bosses'; // set 349c: bosses have one form
  const F = oneForm ? 1 : ui.boardForm; // set 281 (owner): ร่าง 1 / ร่าง 3 for the whole board — pictures, bars, status and filters
  const counts = {}; for (const it of items) { const s = status(it, F); counts[s] = (counts[s] || 0) + 1; }
  const n3 = oneForm ? 0 : items.filter((it) => usedPic(it, 3)).length;
  const formSeg = oneForm ? null : h('span', { class: 'seg boardform', role: 'group', 'aria-label': 'แสดงร่าง' }, [1, 3].map((f) => h('button', {
    class: F === f ? 'on' : '', 'aria-pressed': String(F === f), title: f === 3 ? `มีภาพร่าง 3 แล้ว ${n3}/${items.length} ตัว` : '',
    onclick: () => { ui.boardForm = f; try { localStorage.setItem('hubBoardForm', String(f)); } catch { /* storage off */ } render(); } }, f === 3 ? `ร่าง 3 (${n3}/${items.length})` : 'ร่าง 1')));
  const unverified = Object.values(hub.items).filter((it) => it.inGame && it.rounds.some((r) => r.star && /UNVERIFIED/.test(r.licence || ''))).length;
  m.append(h('div', { class: 'row' }, h('h2', {}, other ? 'ฉาก โมเดล 3D เอฟเฟกต์ และ UI' : ui.tab === 'bosses' ? 'ภาพรวมบอส' : 'ภาพรวมตัวละคร'), formSeg, h('span', { class: 'sp' }),
    other ? h('button', { onclick: newItemDialog }, '+ เพิ่มรายการใหม่') : null));
  const tiles = [], sections = [];
  const empty = h('p', { class: 'dim', hidden: true }, 'ไม่มีตัวที่ตรงกับตัวกรอง');
  function apply() {
    const q = ui.q.trim().toLowerCase();
    for (const t of tiles) t.el.hidden = !((!ui.tribe || t.it.tribe === ui.tribe || t.it.tribe2 === ui.tribe) && statusOk(t.it, ui.status, F)
      && (!q || t.it.id.toLowerCase().includes(q) || (t.it.name || '').toLowerCase().includes(q)));
    for (const s of sections) s.hidden = s.querySelectorAll('.tile:not([hidden])').length === 0;
    empty.hidden = tiles.some((t) => !t.el.hidden) || !items.length;
    chipBox.querySelectorAll('button').forEach((b) => b.classList.toggle('on', (b.dataset.t || '') === ui.tribe));
  }
  const search = h('input', { type: 'search', placeholder: 'ค้นหา ID หรือชื่อ', value: ui.q, 'aria-label': 'ค้นหา', oninput: (e) => { ui.q = e.target.value; apply(); } });
  const chipBox = h('div', { class: 'chips' }, h('button', { 'data-t': '', style: '--c: var(--dim)', onclick: () => { ui.tribe = ''; apply(); } }, 'ทุกเผ่า'),
    other ? null : TRIBES.map(([t, th]) => h('button', { 'data-t': t, style: `--c: ${tribeVar(t)}`, onclick: () => { ui.tribe = ui.tribe === t ? '' : t; apply(); } }, th)));
  const flow = !other && !showOld;
  if (flow) for (const it of items) { const w = FLOW_ST[status(it, F)]?.who; if (w) counts['who-' + w] = (counts['who-' + w] || 0) + 1; }
  const stList = flow ? [['who-owner', 'ถึงตาคุณ'], ['who-claude', 'ถึงตา Claude'], ...FLOW_STATUS.filter(([k]) => framesOn() || !FRAME_FLOW.includes(k.slice(2)))] : STATUS;
  if (ui.status && !stList.some(([k]) => k === ui.status)) ui.status = '';
  const stSel = h('select', { 'aria-label': 'กรองตามสถานะ', onchange: (e) => { ui.status = e.target.value; apply(); } },
    h('option', { value: '' }, 'ทุกสถานะ'), stList.map(([k, v]) => h('option', { value: k, selected: ui.status === k }, `${v} (${counts[k] || 0})`)));
  m.append(h('div', { class: 'filters' }, search, chipBox, stSel));
  m.append(h('div', { class: 'legend' }, flow
    ? [h('span', {}, h('i', { class: 'dot who-owner' }), 'ถึงตาคุณ'), h('span', {}, h('i', { class: 'dot who-claude' }), 'ถึงตา Claude'), h('span', {}, h('i', { class: 'dot st-done' }), 'ครบทุกขั้น'),
      h('span', { class: 'faint' }, 'แถบใต้รูป: ' + flowList().map(([, l], i) => `${i + 1} ${l}`).join(' · '))]
    : STATUS.map(([k, v]) => h('span', {}, h('i', { class: 'dot st-' + k }), v)),
    unverified ? h('span', { class: 'warn' }, `ในเกมแต่ยังเป็นภาพ AI ไม่ยืนยันสิทธิ์: ${unverified} ตัว`) : null));
  const groups = other ? Object.keys(KIND_TH).filter((k) => k !== 'character').map((k) => [k, KIND_TH[k], 'var(--dim)', (it) => it.kind === k])
    : TRIBES.map(([t, th]) => [t, th, tribeVar(t), (it) => it.tribe === t]);
  for (const [, label, c, ok] of groups) {
    const rows = items.filter(ok);
    if (!rows.length) continue;
    const box = h('div', { class: 'tiles' + (other ? '' : ' row8') });
    for (const it of rows) {
      const th = h('div', { class: 'th' });
      const r = thumbRound(it, F);
      if (r) thumbInto(th, r, 96);
      const st = status(it, F), jobs = openJobs(it.id), sk = [F, F === 3 ? 1 : 3].find((f) => skippedFrames(it, f)); // set 399 C1: the form on the board first, else the other one
      const el = h('button', { class: 'tile' + (r ? '' : ' empty'), style: `--tribe: ${tribeVar(it.tribe)}`, title: `${it.id} ${it.name || ''}${F === 3 ? ' · ร่าง 3' : ''} · ${statusTh(st)}`,
        onclick: () => { if (!other) ui.form = F; openItem(it.id); } }, th,
        h('div', { class: 'row nm' }, h('span', { class: dotCls(st) }), h('b', {}, it.id), h('span', { class: 'dim small ell' }, it.name || '')),
        useFlow(it) ? flowBar(it, false, F) : null,
        h('div', { class: 'small ' + (FLOW_ST[st] ? 'nxt who-' + FLOW_ST[st].who : 'faint') }, statusTh(st)),
        jobs.length ? h('span', { class: 'badge corner', title: 'รอ Claude: ' + jobs.map(taskTh).join(', ') }, 'รอ Claude') : null,
        sk ? h('span', { class: 'badge corner skipfr' + (jobs.length ? ' low' : ''), title: `ร่าง ${sk}: ภาพนิ่งใหม่กว่าเฟรม ★ เฟรมจึงไม่ถูกใช้ เปิดตัวนี้เพื่อแก้` }, `${sk === F ? '' : `ร่าง ${sk} `}เฟรม ★ ไม่ถูกใช้`) : null);
      tiles.push({ el, it, st }); box.append(el);
    }
    const sec = h('section', { class: 'board-grp', style: `--c: ${c}` }, h('h3', {}, `${label} (${rows.length})`), box);
    sections.push(sec); m.append(sec);
  }
  m.append(empty);
  if (!items.length) m.append(h('p', { class: 'dim' }, other ? 'ยังไม่มีรายการ กด "เพิ่มรายการใหม่" เพื่อเริ่ม' : 'ยังไม่มีตัวละคร'));
  apply();
}

function thumbInto(box, r, max) {
  if (r.slot === 'frames' && r.meta) {
    loadImg(r.file).then((img) => { const [sx, sy, sw, sh] = sheetFrame(img, r.meta, 0); const c = keyed(img, sx, sy, sw, sh); box.append(flipped(c, r)); }).catch(() => {});
  } else if (isImage(r.file)) box.append(flipped(h('img', { src: fileUrl(r.file), alt: '', loading: 'lazy', onload: (e) => { if (e.target.naturalHeight <= 256) e.target.classList.add('px'); } }), r));
  else if (isVideo(r.file)) box.append(flipped(h('video', { src: fileUrl(r.file) + '#t=0.5', muted: true, preload: 'metadata' }), r));
  else box.append(h('span', { class: 'small faint' }, r.file.split('.').pop().toUpperCase()));
}

// ---------- item ----------
function renderItem(m, it) {
  const st = status(it, it.kind === 'character' ? ui.form : 1);
  const isChar = it.kind === 'character';
  m.append(h('div', { class: 'head' },
    h('div', {}, h('div', { class: 'meta' }, isChar ? `${TRIBE_TH[it.tribe] || ''}${it.tribe2 ? ' + ' + TRIBE_TH[it.tribe2] : ''} · ${it.rarity || ''}` : KIND_TH[it.kind]),
      h('h2', {}, `${it.id}  ${it.name || ''}`)),
    h('span', { class: 'pill' }, h('span', { class: dotCls(st) }), (isChar && ui.form === 3 ? 'ร่าง 3 · ' : '') + statusTh(st)),
    h('span', { class: 'sp' }),
    h('label', { class: 'pill' }, h('input', { type: 'checkbox', checked: it.inGame, onchange: (e) => { it.inGame = e.target.checked; save().then(render); } }), 'อยู่ในเกมแล้ว'),
    h('button', { onclick: () => queueDialog(it) }, 'ส่งงานให้ Claude')));
  for (const q of openJobs(it.id)) m.append(h('div', { class: 'job slim' },
    h('b', {}, `รอ Claude: ${taskTh(q)}`), h('span', { class: 'small dim' }, `ส่งเมื่อ ${fmtDate(q.t)} · พิมพ์ "ดูคิว" ในแชท`),
    h('span', { class: 'sp' }), h('button', { class: 'ghost small-btn', onclick: () => { q.state = 'cancel'; save().then(render); } }, 'ยกเลิกงานนี้')));
  if (job.state === 'run' && job.item === it.id) m.append(h('div', { class: 'job' }, h('b', {}, 'โปรแกรมกำลังตัดเฟรม + สร้างเงา'), h('span', { class: 'small', id: 'jobStep' }, job.step || ''), h('span', { class: 'spin' })));
  if (job.state === 'error' && job.item === it.id) m.append(h('div', { class: 'job bad-job' }, h('b', {}, 'ตัดเฟรมไม่สำเร็จ'), h('span', { class: 'small' }, job.msg), h('span', { class: 'sp' }), h('button', { class: 'ghost', onclick: () => { job = {}; render(); } }, 'ปิด')));
  const lastDone = (hub.queue || []).filter((q) => q.item === it.id && q.state === 'done' && !q.seen && jobShown(q)).pop();
  if (lastDone) m.append(h('details', { class: 'job done slim' },
    h('summary', {}, h('b', {}, `${lastDone.by === 'auto' ? 'โปรแกรม' : 'Claude '}ทำเสร็จแล้ว: ${taskTh(lastDone)}${lastDone.result === 'fail' ? ' (ไม่ผ่าน)' : ''}`),
      nextTh(lastDone) ? h('span', { class: 'small next-inline' }, nextTh(lastDone)) : null, h('span', { class: 'sp' }), h('span', { class: 'small faint' }, 'กดดูรายละเอียด'),
      h('button', { class: 'ghost small-btn', onclick: (e) => { e.preventDefault(); lastDone.seen = true; save().then(render); } }, 'รับทราบ')),
    h('div', { class: 'small', style: 'white-space:pre-wrap;padding-top:6px' }, lastDone.reply || ''),
    lastDone.replyFile ? h('a', { href: fileUrl(lastDone.replyFile), target: '_blank', rel: 'noopener' }, h('img', { class: 'replyimg', src: fileUrl(lastDone.replyFile), alt: 'ภาพที่ Claude วงจุดไว้' })) : null));
  const steps = isChar ? STEPS.filter(([k]) => (showOld || !OLD_STEPS.includes(k)) && (k !== 'frames' || framesOn())) : STEPS.filter(([k]) => ['still', 'video', 'file'].includes(k));
  const labels = isChar ? (showOld ? null : { still: 'ภาพนิ่ง' }) : { still: 'ภาพ', video: 'วิดีโอ', file: 'ไฟล์ (.glb ฯลฯ)' };
  const subs = isChar && !showOld ? { still: 'คุณติดดาว · ไอคอน', frames: 'โคลน ★ แล้ววาดเอง', ...(framesOn() ? {} : { shadow: 'คุณปรับ' }) } : {};
  if (isChar && !showOld) ui.move = 'idle';
  m.append(h('nav', { class: 'pipe' }, steps.map(([k, label, sub], i) => h('button', {
    class: (ui.step === k ? 'on ' : '') + (stepHas(it, k) ? 'has' : ''), onclick: () => { ui.step = k; ui.sel = null; ui.cmp = []; render(); }, title: subs[k] || sub,
  }, h('span', { class: 'n' }, String(i + 1)), h('b', {}, labels?.[k] || label), h('span', { class: 's' }, subs[k] || sub)))));
  if (ui.step === 'cut') ui.step = 'still'; // step merged into ภาพนิ่ง
  if (ui.step === 'veoin') ui.step = 'prompt'; // merged into the พรอมต์ tab (owner C1)
  if (!steps.some(([k]) => k === ui.step)) ui.step = steps[0][0];
  // form + move switches (F1 / F3, idle / attack …)
  if (isChar) { // set 267 C1: the shadow step has the ร่าง 1/3 switch too
    const bar = h('div', { class: 'tools' });
    if (ui.step !== 'prompt' || true) bar.append(h('span', { class: 'seg' }, [1, 3].map((f) => h('button', { class: ui.form === f ? 'on' : '', onclick: () => { ui.form = f; ui.sel = null; render(); } }, `ร่าง ${f}`))));
    if (showOld && ['video', 'frames', 'file'].includes(ui.step)) bar.append(h('span', { class: 'seg' }, hub.settings.moves.map((mv) => h('button', { class: ui.move === mv ? 'on' : '', onclick: () => { ui.move = mv; ui.sel = null; render(); } }, moveTh(mv)))));
    m.append(bar);
    const sk = ['still', 'frames', 'shadow'].includes(ui.step) ? skippedFrames(it, ui.form) : null; // set 399 C1: under the ร่าง switch, so that switch never moves
    if (sk) m.append(skippedBar(it, ui.form, sk));
  }
  if (showOld && isChar && ['video', 'frames'].includes(ui.step)) m.append(autoFramesBar(it));
  if (isChar && ui.step === 'still') m.append(charInfo(it), showOld ? checkBar(it) : '');
  if (ui.step === 'prompt') { // image prompt, then the Veo input picture + video prompt underneath
    renderPrompt(m, it);
    if (isChar) { m.append(h('h3', { class: 'sect' }, 'ภาพส่ง Veo + พรอมต์วิดีโอ')); m.append(veoPanel(it)); renderSlot(m, it, 'veoin'); }
    return;
  }
  if (ui.step === 'shadow') return renderShadow(m, it);
  renderSlot(m, it, ui.step);
}
const moveTh = (mv) => ({ idle: 'หายใจ', attack: 'โจมตี', hit: 'โดนตี', die: 'ล้ม' }[mv] || mv);

function renderPrompt(m, it) {
  const mine = it.prompts.filter((p) => (p.form || 1) === ui.form && p.kind !== 'veo');
  const cur = mine[mine.length - 1];
  const work = h('div', { class: 'work' });
  const left = h('div', {});
  left.append(h('div', { class: 'row' }, h('h3', {}, `พรอมต์ร่าง ${ui.form} ล่าสุด`), h('span', { class: 'sp' }),
    cur ? h('button', { class: 'primary', onclick: () => copy(cur.text) }, 'คัดลอกพรอมต์') : null));
  if (cur) left.append(h('pre', { class: 'prompt' }, cur.text), h('p', { class: 'small faint' }, `${cur.by === 'claude' ? 'Claude เขียน' : 'คุณเขียน'} · ${fmtDate(cur.t)} · ภาพที่วางหลังจากนี้จะผูกกับพรอมต์นี้`));
  else left.append(h('p', { class: 'dim' }, 'ยังไม่มีพรอมต์สำหรับร่างนี้ กด "ส่งงานให้ Claude" เพื่อขอให้เขียน หรือพิมพ์เองด้านล่าง'));
  const ta = h('textarea', { placeholder: 'พิมพ์พรอมต์ใหม่ของคุณ (จะเก็บเป็นรุ่นใหม่ รุ่นเก่ายังอยู่)', rows: 5 });
  left.append(h('h3', {}, 'เพิ่มรุ่นใหม่'), ta, h('div', { class: 'tools' }, h('button', {
    onclick: () => { const t = ta.value.trim(); if (!t) return; it.prompts.push({ id: uid('p'), t: new Date().toISOString(), by: 'owner', form: ui.form, text: t }); save().then(render); },
  }, 'บันทึกเป็นรุ่นใหม่')));
  if (hub.settings.starter) {
    left.append(h('details', {}, h('summary', {}, 'ข้อความเริ่มต้นสำหรับ Gemini (ส่งครั้งแรกของแชท พร้อมแนบภาพฉาก)'),
      h('div', { class: 'tools' }, h('button', { onclick: () => copy(hub.settings.starter) }, 'คัดลอกข้อความเริ่มต้น')), h('pre', { class: 'prompt' }, hub.settings.starter)));
  }
  const right = h('div', {});
  right.append(h('h3', {}, 'ประวัติพรอมต์'));
  if (!mine.length) right.append(h('p', { class: 'dim small' }, 'ยังไม่มี'));
  for (const p of mine.slice().reverse()) {
    const used = it.rounds.filter((r) => r.promptId === p.id);
    right.append(h('div', { class: 'panel', style: 'margin-bottom:8px' },
      h('div', { class: 'row small' }, h('b', {}, p.by === 'claude' ? 'Claude' : 'คุณ'), h('span', { class: 'faint' }, fmtDate(p.t)), h('span', { class: 'sp' }),
        h('span', { class: 'faint' }, `ใช้กับ ${used.length} รอบ${used.some((r) => r.star) ? ' · มีรอบที่เลือก ★' : ''}`)),
      h('div', { class: 'small dim', style: 'white-space:pre-wrap;max-height:90px;overflow:hidden' }, p.text),
      h('button', { class: 'ghost', style: 'margin-top:4px', onclick: () => copy(p.text) }, 'คัดลอก')));
  }
  if (it.notes != null) {
    right.append(h('h3', {}, 'โน้ตของตัวนี้'));
    right.append(h('textarea', { placeholder: 'เช่น ชอบหน้าแบบรอบ 2 แต่สีรอบ 3', oninput: (e) => { it.notes = e.target.value; saveSoon(); } }, it.notes || ''));
  }
  work.append(left, right);
  m.append(work);
}
async function copy(t) { try { await navigator.clipboard.writeText(t); toast('คัดลอกแล้ว'); } catch { toast('คัดลอกไม่ได้ เลือกข้อความแล้วกด Ctrl+C'); } }

function slotRounds(it, slot) {
  return it.rounds.filter((r) => r.slot === slot && (it.kind !== 'character' || (r.form || 1) === ui.form)
    && (!['video', 'frames', 'file'].includes(slot) || it.kind !== 'character' || !r.move || r.move === ui.move)
    && (ui.showArch || !r.archived));
}

function renderSlot(m, it, slot) {
  // still step (owner set 248 C1): originals and their cuts are two separate lists; one ★ across both = the picture every page uses
  const pics = slot === 'still';
  const rs = slotRounds(it, slot), cuts = pics ? slotRounds(it, 'cut') : [];
  const all = [...rs, ...cuts];
  const used = pics && it.kind === 'character' ? usedPic(it, ui.form) : null;
  let sel = all.find((r) => r.id === ui.sel) || (used && all.includes(used) ? used : null) || rs.filter((r) => r.star).pop() || rs[rs.length - 1] || cuts[cuts.length - 1];
  const work = h('div', { class: 'work' });
  const left = h('div', {});
  if (pics && it.kind === 'character') left.append(usedBanner(it, used, sel));
  if (slot === 'frames' && it.kind === 'character') left.append(cloneBar(it, rs.length));
  // viewer
  if (sel) {
    // set 246 UI pass: "how you look at it" (quiet, above the picture) is kept apart from "what it does" (actions + on/off switches, below)
    const canCut = sel.slot === 'still' && isImage(sel.file);
    const viewbar = h('div', { class: 'viewbar' }, h('span', { class: 'lbl' }, 'พื้นหลัง'), h('span', { class: 'seg' }, BGS.map(([k, v]) => h('button', { class: ui.bg === k ? 'on' : '', 'aria-pressed': String(ui.bg === k), onclick: () => { ui.bg = k; render(); } }, v))));
    if (pics) viewbar.append(h('span', { class: 'pill' + (sel.slot === 'cut' ? ' cutpill' : '') }, sel.slot === 'cut' ? 'กำลังดู: ภาพตัดพื้น' : 'กำลังดู: ภาพต้นฉบับ'));
    const actbar = h('div', { class: 'actbar' });
    if (canCut && showOld) actbar.append(h('button', { class: cutOf(it, sel) ? '' : 'primary', title: 'ตัดพื้นเขียว/ม่วงแดงออก ภาพต้นฉบับยังเก็บไว้ ภาพตัดพื้นใหม่จะเป็นภาพที่ใช้ทันที', onclick: () => makeCut(it, sel) }, cutOf(it, sel) ? 'ตัดพื้นใหม่' : 'ตัดพื้น'));
    else if (sel.slot === 'cut') { const from = it.rounds.find((x) => x.id === sel.from); actbar.append(h('span', { class: 'small dim' }, from ? `ตัดจากภาพต้นฉบับ ${fmtDate(from.t)}` : 'ภาพตัดพื้นที่ไม่มีภาพต้นฉบับในคลัง')); }
    if (isImage(sel.file) && slot !== 'veoin' && !(sel.slot === 'frames' && sel.meta)) actbar.append(h('button', { title: 'แก้เม็ดพิกเซลง่ายๆ บนเว็บ (ภาพไม่เกิน 256 px) บันทึกเป็นรอบใหม่และใช้ทันที', onclick: () => pixelEditor(it, sel) }, 'แก้พิกเซล'));
    const sw = (on, label, title, fn) => h('button', { class: 'switch' + (on ? ' is-on' : ''), role: 'switch', 'aria-checked': String(on), title, onclick: fn }, h('span', { class: 'knob' }), label);
    if ((isImage(sel.file) || isVideo(sel.file)) && (it.kind !== 'character' || pics)) actbar.append(sw(!!sel.flip, 'กลับข้างซ้าย-ขวา', it.kind === 'character' ? 'ทุกหน้าและในเกม (ฝั่งเรา) หันตามที่เห็นตรงนี้ ภาพต้นฉบับกับภาพตัดพื้นของมันกลับไปด้วยกัน' : 'กลับภาพซ้าย-ขวา', () => {
      const on = !sel.flip, group = new Set([sel, cutOf(it, sel), it.rounds.find((x) => x.id === sel.from)].filter(Boolean));
      for (const r of it.rounds) if (r.slot === 'cut' && r.from && group.has(it.rounds.find((x) => x.id === r.from))) group.add(r);
      for (const r of group) { if (on) r.flip = true; else delete r.flip; }
      save().then(render); }));
    else if (it.kind === 'character' && (isImage(sel.file) || isVideo(sel.file))) actbar.append(h('span', { class: 'small dim' }, 'หันซ้าย-ขวาตามภาพที่ใช้อยู่ในขั้นภาพนิ่ง'));
    if (isImage(sel.file) && slot !== 'veoin') {
      const isOn = it.thumb === sel.id;
      actbar.append(sw(isOn, 'ใช้เป็นภาพหน้าภาพรวม', 'ใช้ภาพนี้แสดงในหน้าภาพรวม (ปิด = ใช้ภาพที่ทุกหน้าใช้)', () => { it.thumb = isOn ? undefined : sel.id; save().then(render); }));
    }
    const stage = h('div', { class: 'stage bg-' + ui.bg });
    if (ui.bg === 'arena') stage.style.backgroundImage = `url("${fileUrl(hub.settings.arenaBg || TEAM_BG)}")`; // no picked arena yet → the battle scene of the team tab
    left.append(viewbar, stage, actbar);
    viewer(stage, left, sel);
    if (isImage(sel.file) && slot !== 'veoin') { // set 296: pixel check (D1 = on press only)
      const on = pxOpen.has(sel.id);
      actbar.prepend(h('button', { class: 'pxbtn' + (on ? ' on' : ''), 'aria-expanded': String(on), title: 'ตรวจสี ขอบดำ เงา เม็ดหลุด จุดโปร่ง' + (sel.slot === 'frames' ? ' เม็ดกระพริบ เท้าขยับ ทุกเฟรม' : ''), onclick: () => { if (on) pxOpen.delete(sel.id); else pxOpen.add(sel.id); render(); } }, on ? 'ซ่อนผลตรวจ' : 'ตรวจภาพ'));
      if (on) left.append(pxPanel(it, sel, stage));
    }
    if (ui.cmp.length === 2) left.append(h('div', { class: 'tools' }, h('button', { class: 'primary', onclick: () => compareDialog(it) }, 'เทียบ 2 รอบที่เลือก')));
    else left.append(h('p', { class: 'small faint' }, 'ติ๊ก "เทียบ" ที่ 2 รอบเพื่อดูคู่กันหรือเลื่อนแถบทับกัน'));
    if (pics && it.kind === 'character') left.append(iconBox(it));
    if (showOld && pics && sel.slot === 'still') left.append(stillChecks(it, sel));
  } else left.append(h('p', { class: 'dim' }, emptyText(slot)));
  // owner set 356b C1: briefs right under the icon box in the left column (set 262 had them below the long rounds list), idle first
  if (pics && it.kind === 'character') left.append(h('h3', { class: 'sect' }, 'ท่ายืน + คอนเซป'), briefBox(it));
  // drop zone + rounds
  const right = h('div', {});
  right.append(dropZone(it, slot));
  right.append(h('div', { class: 'row small', style: 'margin:10px 0 6px' }, h('span', { class: 'sp' }),
    h('label', {}, h('input', { type: 'checkbox', checked: ui.showArch, onchange: (e) => { ui.showArch = e.target.checked; render(); } }), ' แสดงรอบที่ซ่อน')));
  const group = (title, list, empty) => {
    right.append(h('h3', { class: 'rgroup' }, title, h('span', { class: 'faint small' }, ` ${list.length} รอบ`)));
    const box = h('div', { class: 'rounds' });
    for (const r of list.slice().reverse()) box.append(roundRow(it, r, r === sel));
    if (!list.length) box.append(h('p', { class: 'small faint' }, empty));
    right.append(box);
  };
  if (pics) { group('ภาพต้นฉบับ', rs, showOld ? 'ยังไม่มี วางภาพจาก Gemini ที่ช่องด้านบน' : 'ยังไม่มี ภาพที่คุณเลือกที่หน้าเลือกภาพจะมาอยู่ที่นี่'); if (showOld || cuts.length) group('ภาพตัดพื้น', cuts, 'ยังไม่มี เลือกภาพต้นฉบับแล้วกด "ตัดพื้น"'); }
  else group(STEPS.find((x) => x[0] === slot)?.[1] || 'รอบ', rs, emptyText(slot));
  work.append(left, right);
  m.append(work);
}
// owner set 248 round 4: name (editable, Godot shows it after "ส่งค่าเข้า Godot") + the game's skill texts, read-only
let gameInfo = null;
function charInfo(it) {
  const g = gameInfo?.[it.id];
  const lv = h('span', { class: 'small faint' });
  const orig = h('span', { class: 'small dim' });
  const back = h('button', { class: 'ghost', title: 'ใช้ชื่อเดิมจากข้อมูลเกม', onclick: () => { it.name = g.name; inp.value = g.name; sync(); saveSoon(); render(); } }, 'คืนชื่อเดิม');
  const inp = h('input', { type: 'text', class: 'nameIn', maxlength: 24, value: it.name || '', 'aria-label': 'ชื่อตัวละคร', title: 'Godot ใช้ชื่อนี้หลังกด "ส่งค่าเข้า Godot" ด้านบน · สกิลด้านล่างมาจากข้อมูลเกม (แก้ที่นี่ไม่ได้)',
    oninput: (e) => { it.name = e.target.value; sync(); saveSoon(); }, onchange: () => { it.name = (it.name || '').trim(); inp.value = it.name; sync(); render(); } });
  function sync() {
    lv.textContent = `${[...(it.name || '')].length}/24`;
    const diff = g && g.name && (it.name || '').trim() !== g.name;
    orig.textContent = diff ? `ชื่อเดิมในเกม: ${g.name}` : ''; back.hidden = !diff;
  }
  sync();
  const skills = h('div', { class: 'skills' });
  if (!gameInfo) skills.append(h('span', { class: 'small faint' }, 'กำลังโหลดสกิล…'));
  else if (!g) skills.append(h('span', { class: 'small faint' }, 'ตัวนี้ยังไม่มีในข้อมูลเกม'));
  else if (!g.skills.length) skills.append(h('span', { class: 'small faint' }, 'ไม่มีสกิล'));
  else for (const t of g.skills) {
    const same = t.every((x) => x === t[0]);
    skills.append(h('div', { class: 'skill' }, same ? h('div', {}, t[0]) : t.map((x, i) => h('div', {}, h('b', { class: 'lv' }, `Lv${i + 1}`), ' ', x))));
  }
  return h('div', { class: 'charinfo' },
    h('div', { class: 'row' }, h('label', { class: 'lbl' }, 'ชื่อ'), inp, lv, orig, back, h('span', { class: 'sp' }),
      g ? h('span', { class: 'small dim' }, `${g.tribe}${g.rarity ? ' · ' + g.rarity : ''}`) : null),
    skills); // owner set 262: compact — no hint line / skill label (hint is the name box tooltip), skills in one small row
}
// owner set 258: Thai briefs the owner reviews (concept + 8-frame idle). Claude drafts, the owner edits and ticks;
// Claude generates only from a ticked brief (translates to English itself). Editing a ticked brief clears the tick (C1).
// it.brief = { concept: {th, ok, okT, by, t}, idle: {...}, used: [{kind, en, round, t}] } — used = English prompts that worked.
const BRIEFS = [ // owner set 356b C1: idle box first
  ['idle', 'ท่ายืน 8 เฟรม (PixelLab)', 'เช่น หายใจเบาๆ อกยุบ-ยก ปากปิด ขาไม่ขยับ', 'ภาพแรกและภาพสุดท้าย = ภาพนิ่ง ★ · เติมขอบใสก่อนเจนเสมอ · ทิศหันตามภาพนิ่ง'],
  ['concept', 'คอนเซปตัวละคร', 'เช่น สัตว์อะไร นิสัย จุดเด่นของเผ่า สีหลัก ท่ายืน', 'ใช้ทำภาพนิ่ง'],
];
function briefBox(it) {
  it.brief ||= {};
  const wrap = h('div', { class: 'briefs' });
  for (const [base, title0, hint, sub] of BRIEFS) {
    const kind = base === 'idle' ? fk('idle', ui.form) : base; // set 281 (owner A1): form 3 has its own idle brief (idle3); concept is shared
    const title = kind === 'idle3' ? title0 + ' · ร่าง 3' : title0;
    const b = it.brief[kind] || {};
    const card = h('div', { class: 'brief' + (b.ok ? ' is-ok' : '') });
    const stamp = h('button', { class: 'stamp', 'aria-pressed': String(!!b.ok), disabled: !(b.th || '').trim(),
      title: b.ok ? 'กดอีกครั้งเพื่อยกเลิกการตรวจ' : 'กดเมื่ออ่านแล้วพร้อมให้ Claude เจน',
      onclick: () => { const x = it.brief[kind] ||= {}; x.ok = !x.ok; if (x.ok) x.okT = new Date().toISOString(); else delete x.okT; save().then(render); } },
    b.ok ? `✓ ตรวจแล้ว ${fmtDate(b.okT)}` : 'กดเมื่อตรวจแล้ว');
    const ta = h('textarea', { rows: 6, placeholder: hint, 'aria-label': title,
      oninput: (e) => {
        const x = it.brief[kind] ||= {};
        x.th = e.target.value; x.by = 'owner'; x.t = new Date().toISOString();
        if (x.ok) { x.ok = false; delete x.okT; card.classList.remove('is-ok'); stamp.textContent = 'กดเมื่อตรวจแล้ว'; stamp.setAttribute('aria-pressed', 'false'); }
        stamp.disabled = !x.th.trim();
        saveSoon();
      } }, b.th || '');
    const who = b.th ? h('span', { class: 'small faint' }, `${b.by === 'claude' ? 'Claude ร่าง' : 'คุณแก้'} ${fmtDate(b.t)}`) : null;
    card.append(h('div', { class: 'row' }, h('b', {}, title), h('span', { class: 'sp' }), who),
      h('div', { class: 'small faint' }, sub), ta, h('div', { class: 'row' }, stamp));
    const used = (it.brief.used || []).filter((u) => u.kind === kind);
    if (used.length) {
      const det = h('details', {}, h('summary', { class: 'small' }, `พรอมต์อังกฤษที่ใช้ได้ผล (${used.length})`));
      for (const u of used.slice().reverse()) det.append(h('div', { class: 'usedp' },
        h('div', { class: 'row small' }, h('span', { class: 'faint' }, `${fmtDate(u.t)}${u.round ? ' · รอบ ' + u.round : ''}`), h('span', { class: 'sp' }),
          h('button', { class: 'ghost', onclick: () => copy(u.en) }, 'คัดลอก')),
        h('div', { class: 'small dim' }, u.en)));
      card.append(det);
    }
    wrap.append(card);
  }
  return wrap;
}
// owner set 248: the one picture every page (team, shadow, icon, frames, Godot) uses, always shown at the top of the still step
function usedBanner(it, used, sel) {
  const box = h('div', { class: 'usedbar' + (used ? '' : ' none') });
  if (!used) { box.append(h('b', {}, 'ยังไม่มีภาพที่ใช้'), h('span', { class: 'small dim' }, 'วางภาพต้นฉบับ หรือกด "ใช้รอบนี้" ที่ภาพใดภาพหนึ่ง')); return box; }
  const th = h('span', { class: 'usedth' }); thumbInto(th, used, 30);
  box.append(th, h('div', { class: 'usedtx' }, h('b', {}, 'ทุกหน้าใช้ภาพนี้'),
    h('div', { class: 'small dim' }, `${used.slot === 'cut' ? 'ภาพตัดพื้น' : 'ภาพต้นฉบับ'} ${fmtDate(used.t)}${used.flip ? ' · กลับข้าง' : ''} · ปรับขนาด เงา ไอคอน เฟรม และเกมใช้ภาพนี้และหันตามนี้`)), h('span', { class: 'sp' }));
  if (sel && sel !== used && isImage(sel.file)) box.append(h('button', { class: 'primary', onclick: () => star(it, sel) }, `ใช้${sel.slot === 'cut' ? 'ภาพตัดพื้น' : 'ภาพต้นฉบับ'}ที่กำลังดูแทน`));
  else if (sel !== used) box.append(h('button', { onclick: () => { ui.sel = used.id; render(); } }, 'ดูภาพนี้'));
  return box;
}
function emptyText(slot) {
  return {
    still: 'ยังไม่มีภาพนิ่ง ลากภาพมาวางที่ช่องด้านขวา',
    veoin: 'ยังไม่มีภาพเตรียมส่ง Veo Claude จะทำจากภาพตัดพื้น',
    video: 'ยังไม่มีวิดีโอ ลากไฟล์ .mp4 จาก Veo มาวางที่ช่องด้านขวา',
    frames: 'ยังไม่มีเฟรม Claude จะแตกเฟรมจากวิดีโอที่ติดดาว',
    file: 'ยังไม่มีไฟล์ วางไฟล์อื่นที่เกี่ยวข้องได้ เช่น .pxo หรือ .glb',
  }[slot];
}

function viewer(stage, left, r) {
  if (r.slot === 'frames' && r.meta) return sheetPlayer(stage, left, r);
  if (isVideo(r.file)) return videoTools(stage, left, r);
  if (isImage(r.file)) {
    loadImg(r.file).then((img) => {
      const keyNeeded = ui.bg !== 'checker' || r.slot !== 'still';
      const el = flipped(keyNeeded ? keyed(img) : img.cloneNode(), r);
      // small pixel sprites (set 246 UI pass): blow up by a whole number so every pixel stays square, label the zoom
      if (img.naturalHeight <= 256) {
        const room = (stage.clientWidth || 700) - 24;
        // owner set 262: the whole picture fits the first screen — height room = window below the stage top minus the button row
        const top = stage.getBoundingClientRect().top + window.scrollY, roomH = Math.max(200, Math.min(420, window.innerHeight - top - 56));
        const z = Math.max(1, Math.floor(Math.min(room / img.naturalWidth, roomH / img.naturalHeight)));
        el.style.width = img.naturalWidth * z + 'px'; el.style.height = img.naturalHeight * z + 'px'; el.classList.add('px');
        if (z > 1 && !stage.querySelector('.zoomtag')) stage.append(h('span', { class: 'zoomtag' }, `ขยาย ×${z} · ภาพจริง ${img.naturalWidth}×${img.naturalHeight}`));
      }
      stage.append(el);
    }).catch(() => stage.append(h('p', { class: 'dim' }, 'เปิดไฟล์ไม่ได้')));
    return;
  }
  stage.append(h('p', { class: 'dim' }, `ไฟล์ ${r.file.split('/').pop()} — เปิดดูด้วยโปรแกรมของมัน`));
}

// set 356d (owner A1 B1 C1 D1 E1): idle = the ★ still cloned into 8 frames, the owner animates them by hand (PixelLab idles stopped)
const CLONE_N = 8, CLONE_MS = 150, CLONE_PAD = [12, 12, 12, 2]; // ms (ค่าเสนอ) · pad left, top, right, bottom = room to move past the still's edges, same as the PixelLab sheets (set 258)
async function starStill(it, f, flipTo) { // the ★ still (or ★ cut) of form f on a transparent canvas, mirrored when its ⇋ differs from the sheet's
  const s = usedPic(it, f);
  if (!s?.star) throw new Error(`ร่าง ${f} ยังไม่มีภาพนิ่ง ★`);
  const k = keyed(await loadImg(s.file));
  if (flipTo === undefined || !!s.flip === !!flipTo) return { s, k };
  const c = document.createElement('canvas'); c.width = k.width; c.height = k.height;
  const g = c.getContext('2d'); g.translate(c.width, 0); g.scale(-1, 1); g.drawImage(k, 0, 0);
  return { s, k: c };
}
async function saveSheet(it, f, out, meta, name, note, flip, star) { // new frames round, unstarred unless asked (owner D1)
  const blob = out instanceof Blob ? out : await new Promise((ok) => out.toBlob(ok, 'image/png')); // set 399: a file as it is, or a canvas
  hub = await api('/api/upload?' + new URLSearchParams({ item: it.id, slot: 'frames', name, form: String(f), move: 'idle', nostar: '1' }), { method: 'POST', body: blob });
  const nr = hub.items[it.id].rounds.at(-1);
  nr.meta = meta; nr.note = note; if (flip) nr.flip = true;
  await save();
  if (star) hub = await api(`/api/star?item=${encodeURIComponent(it.id)}&round=${encodeURIComponent(nr.id)}&on=1`, { method: 'POST' });
  return hub.items[it.id].rounds.find((x) => x.id === nr.id);
}
async function cloneFrames(it, f) {
  const { s, k } = await starStill(it, f), [l, t, rr, b] = CLONE_PAD, fw = k.width + l + rr, fh = k.height + t + b;
  const out = document.createElement('canvas'); out.width = fw * CLONE_N; out.height = fh;
  const g = out.getContext('2d'); for (let i = 0; i < CLONE_N; i++) g.drawImage(k, i * fw + l, t);
  return saveSheet(it, f, out, { cols: CLONE_N, rows: 1, fw, fh, n: CLONE_N, ms: CLONE_MS, pad: [...CLONE_PAD] }, `clone_${CLONE_N}_from_still.png`,
    `โคลนภาพนิ่ง ★ ${fmtDate(s.t)} เป็น ${CLONE_N} เฟรมเหมือนกัน · เผื่อขอบ ${CLONE_PAD.join('/')} · ${CLONE_MS} ms ค่าเสนอ`, !!s.flip, false);
}
async function reframe(it, r, to, from) { // set 359 (owner A1 B2 C1): frame `to` (0-based) ← the newest ★ still (from = 'star') or frame `from` of the same sheet; the other frames + meta stay
  const f = r.form || 1, m = r.meta, img = await loadImg(r.file), [x, y, fw, fh] = sheetFrame(img, m, to);
  const out = document.createElement('canvas'); out.width = img.naturalWidth; out.height = img.naturalHeight;
  const g = out.getContext('2d'); g.drawImage(img, 0, 0); g.clearRect(x, y, fw, fh);
  let src;
  if (from === 'star') {
    if (!m.pad) throw new Error('ชุดนี้ไม่มีค่าเผื่อขอบ (ไม่ได้มาจากภาพนิ่ง) ใช้ปุ่มโคลนแทน');
    const { s, k } = await starStill(it, f, !!r.flip), [l, t] = m.pad;
    if (l + k.width > fw || t + k.height > fh) throw new Error(`ภาพนิ่ง ★ (${k.width}×${k.height}) ใหญ่กว่าเฟรมชุดนี้ ใช้ปุ่มโคลนใหม่แทน`);
    g.drawImage(k, x + l, y + t); src = `ภาพนิ่ง ★ ${fmtDate(s.t)}`;
  } else {
    if (from === to) throw new Error('เฟรมต้นแบบกับเฟรมที่จะแทนเป็นเฟรมเดียวกัน');
    g.drawImage(img, ...sheetFrame(img, m, from), x, y, fw, fh); src = `เฟรม ${from + 1} ของชุดเดียวกัน`;
  }
  return saveSheet(it, f, out, { ...m }, (r.orig || 'frames').replace(/\.\w+$/, '') + `_f${to + 1}.png`, `รีเฟรม ${to + 1} จาก${src} · เฟรมอื่นจากชุด ${fmtDate(r.t)}`, !!r.flip, !!r.star);
}
let playerStop = null; // set 359: frame the next sheet player stops on (after a re-frame, so the owner can go on with the next frame)
function cloneBar(it, have) {
  const f = ui.form, s = usedPic(it, f), ok = !!s?.star;
  const b = h('button', { class: have ? '' : 'primary', disabled: !ok, title: ok ? `ทำชุดเฟรมใหม่ ${CLONE_N} เฟรมจากภาพนิ่ง ★ แล้วแก้แต่ละเฟรมเองด้วย "แก้พิกเซลเฟรมนี้" · ไม่ติดดาว · ชุดเดิมยังอยู่` : `ร่าง ${f} ยังไม่มีภาพนิ่ง ★`,
    onclick: async () => { b.disabled = true; try { const nr = await cloneFrames(it, f); ui.sel = nr.id; toast(`โคลนเป็น ${CLONE_N} เฟรมแล้ว (ยังไม่ติดดาว)`); render(); } catch (e) { toast('โคลนไม่ได้: ' + e.message); b.disabled = false; } } }, `โคลนภาพ ★ เป็น ${CLONE_N} เฟรม`);
  return h('div', { class: 'tools clonebar' }, b, h('span', { class: 'small dim' }, ok ? `จากภาพนิ่ง ★ ${fmtDate(s.t)} · ทุกเฟรมเหมือนกัน แล้ววาดท่าเอง` : `ร่าง ${f} ยังไม่มีภาพนิ่ง ★ ไปติดดาวที่ขั้นภาพนิ่งก่อน`));
}

function sheetPlayer(stage, left, r) {
  // owner set 257: C1 = "แก้พิกเซลเฟรมนี้" edits the frame you stopped on + a strip of every frame (click = stop there) · D1 = ไป-กลับ switch (meta.pingpong)
  const c = document.createElement('canvas'); stage.append(flipped(c, r));
  const n = r.meta.n || 1;
  let i = 0, step = 0, playing = true, seq = frameSeq(r.meta);
  if (playerStop !== null) { i = Math.min(playerStop, n - 1); step = Math.max(0, seq.indexOf(i)); playing = false; playerStop = null; }
  const msIn = h('input', { type: 'number', min: 30, max: 1000, step: 1, value: r.meta.ms || 190, style: 'width:80px', onchange: (e) => { r.meta.ms = Math.max(30, Math.min(1000, Number(e.target.value) || 190)); saveSoon(); } });
  const info = h('span', { class: 'small dim finfo' });
  const go = (k) => { playing = false; i = (k + n) % n; step = Math.max(0, seq.indexOf(i)); draw(); };
  const ppB = h('button', { class: 'switch' + (r.meta.pingpong ? ' is-on' : ''), role: 'switch', 'aria-checked': String(!!r.meta.pingpong), title: 'เล่น 1→สุดท้าย→2 แล้ววนใหม่ (ไฟล์เก็บเฟรมละครั้งเดียว) · ในเกมเล่นแบบเดียวกัน', onclick: () => {
    if (r.meta.pingpong) delete r.meta.pingpong; else r.meta.pingpong = true;
    seq = frameSeq(r.meta); step = Math.max(0, seq.indexOf(i)); ppB.classList.toggle('is-on', !!r.meta.pingpong); ppB.setAttribute('aria-checked', String(!!r.meta.pingpong)); draw(); saveSoon();
  } }, h('span', { class: 'knob' }), 'เล่นไป-กลับ');
  const it0 = itemOfRound(r), st0 = it0 && usedPic(it0, r.form || 1), starOk = !!(r.meta.pad && st0?.star);
  // set 359 (owner A1 B2 C1): re-frame the frame you stopped on, from the ★ still or any frame of this sheet (replaces "รีเฟรม 1 จากภาพ ★")
  const rfSel = h('select', { class: 'rfsrc', title: 'ต้นแบบที่จะเอามาแทนเฟรมที่หยุดดูอยู่', onchange: () => draw() },
    h('option', { value: 'star', disabled: !starOk }, starOk ? `ภาพ ★ (${fmtDate(st0.t)})` : !r.meta.pad ? 'ภาพ ★ (ชุดนี้ไม่มีค่าเผื่อขอบ)' : 'ภาพ ★ (ยังไม่มี)'),
    ...[...Array(n).keys()].map((j) => h('option', { value: String(j) }, `เฟรม ${j + 1}`)));
  rfSel.value = starOk ? 'star' : String(n > 1 ? 1 : 0);
  const rfFrom = () => rfSel.value === 'star' ? 'star' : Number(rfSel.value);
  const rfB = h('button', { class: 'rfbtn', onclick: async () => { const to = i, from = rfFrom(); rfB.disabled = true; playing = false; try { const nr = await reframe(it0, r, to, from); ui.sel = nr.id; playerStop = to; toast(`รีเฟรม ${to + 1} แล้ว (ชุดเดิมยังอยู่ในรายการ)`); render(); } catch (e) { toast('รีเฟรมไม่ได้: ' + e.message); rfB.disabled = false; } } });
  const rfSync = () => { const from = rfFrom(); rfB.textContent = `รีเฟรมเฟรม ${i + 1} จาก`; rfB.disabled = from === i || (from === 'star' && !starOk);
    rfB.title = from === i ? 'เลือกต้นแบบเป็นเฟรมอื่น (ตอนนี้เป็นเฟรมเดียวกัน)' : `เอา${from === 'star' ? 'ภาพนิ่ง ★' : 'เฟรม ' + (from + 1)} มาแทนเฟรม ${i + 1} · เฟรมอื่นคงไว้ · บันทึกเป็นชุดเฟรมรอบใหม่ (ชุดเดิมยังอยู่)`; };
  rfSync();
  const pxB = h('button', { title: 'แก้เม็ดพิกเซลของเฟรมที่หยุดดูอยู่ บันทึกเป็นชุดเฟรมรอบใหม่ (ชุดเดิมยังอยู่)', onclick: () => { playing = false; draw(); const it = itemOfRound(r); if (it) pixelEditor(it, r, { frame: i }); } }, 'แก้พิกเซลเฟรมนี้');
  left.append(h('div', { class: 'tools' }, h('button', { onclick: () => { playing = !playing; } }, 'เล่น/หยุด'),
    h('button', { onclick: () => go(i - 1) }, '◀ เฟรม'),
    h('button', { onclick: () => go(i + 1) }, 'เฟรม ▶'),
    h('label', { class: 'small', title: 'ทุกเฟรมค้างเท่ากัน (set 371b)' }, 'มิลลิวินาที/เฟรม ', msIn), ppB, pxB, h('span', { class: 'rfgroup' }, rfB, rfSel), info));
  let img = null, cells = [];
  const strip = h('div', { class: 'fstrip' });
  if (n <= 64) left.append(h('div', { class: 'fstrip-wrap' }, h('div', { class: 'row' }, h('b', {}, `ทุกเฟรม (${n})`), h('span', { class: 'small dim' }, 'คลิกเฟรม = หยุดที่เฟรมนั้น แล้วกด "แก้พิกเซลเฟรมนี้" หรือ "รีเฟรมเฟรม…" ได้')), strip));
  const scale = () => Math.max(1, Math.floor(Math.min(560 / r.meta.fw, 420 / r.meta.fh)));
  function draw() {
    if (!img) return;
    const [sx, sy, sw, sh] = sheetFrame(img, r.meta, i);
    const k = keyed(img, sx, sy, sw, sh), s = scale();
    c.width = sw * s; c.height = sh * s;
    const g = c.getContext('2d'); g.imageSmoothingEnabled = r.meta.n < 32 ? false : true; g.drawImage(k, 0, 0, c.width, c.height);
    info.textContent = `เฟรม ${i + 1}/${n} · ${r.meta.fw}×${r.meta.fh} px${r.meta.pingpong ? ' · ไป-กลับ' : ''}`;
    cells.forEach((b, j) => b.classList.toggle('on', j === i));
    rfSync();
    stage._pxAfterDraw?.(i); // set 296: red marks follow the frame on screen
  }
  stage._pxGo = go; stage._pxFrame = () => i;
  loadImg(r.file).then((im) => {
    img = im;
    if (n <= 64) cells = [...Array(n).keys()].map((j) => {
      const k = keyed(im, ...sheetFrame(im, r.meta, j)), tc = flipped(h('canvas', { width: k.width, height: k.height }), r); tc.getContext('2d').drawImage(k, 0, 0);
      return h('button', { class: 'fcell', title: `เฟรม ${j + 1}`, 'aria-label': `เฟรม ${j + 1}`, onclick: () => go(j) }, tc, h('span', { class: 'n' }, String(j + 1)));
    });
    strip.replaceChildren(...cells); draw();
  }).catch(() => info.textContent = 'เปิดไฟล์ไม่ได้');
  let last = 0;
  const tick = (t) => { if (!c.isConnected) return; if (playing && img && t - last >= holdMs(r.meta.ms || 190, step)) { last = t; step = (step + 1) % seq.length; i = seq[step]; draw(); } requestAnimationFrame(tick); };
  requestAnimationFrame(tick);
}

function videoTools(stage, left, r) {
  const v = h('video', { src: fileUrl(r.file), controls: true, loop: true, muted: true, autoplay: true, playsinline: true });
  stage.append(flipped(v, r));
  const out = h('div', { class: 'auto' });
  const step = (d) => { v.pause(); v.currentTime = Math.max(0, Math.min(v.duration || 0, v.currentTime + d / 24)); };
  left.append(h('div', { class: 'tools' },
    h('button', { onclick: () => step(-1) }, '◀ เฟรม'), h('button', { onclick: () => step(1) }, 'เฟรม ▶'),
    h('span', { class: 'seg' }, [0.25, 0.5, 1].map((s) => h('button', { onclick: (e) => { v.playbackRate = s; e.target.parentNode.querySelectorAll('button').forEach((b) => b.classList.toggle('on', b === e.target)); } }, `×${s}`))),
    h('button', { onclick: () => { v.currentTime = Math.max(0, (v.duration || 0) - 0.4); v.play(); } }, 'ดูรอยต่อตอนวน'),
    h('button', { onclick: () => driftCheck(v, out) }, 'ตรวจกล้องขยับ/ซูม')), out);
}
// sample 6 moments, find the creature box on the green background, report zoom (height change) and pan (centre move)
async function driftCheck(v, out) {
  out.replaceChildren(h('span', { class: 'dim' }, 'กำลังตรวจ…'));
  v.pause();
  const W = 320, H = Math.round(W * (v.videoHeight / v.videoWidth || 9 / 16));
  const c = document.createElement('canvas'); c.width = W; c.height = H;
  const g = c.getContext('2d', { willReadFrequently: true });
  const boxes = [];
  for (const f of [0.02, 0.2, 0.4, 0.6, 0.8, 0.98]) {
    v.currentTime = f * v.duration;
    await new Promise((ok) => v.addEventListener('seeked', ok, { once: true }));
    g.drawImage(v, 0, 0, W, H);
    const p = g.getImageData(0, 0, W, H).data;
    let x0 = W, y0 = H, x1 = -1, y1 = -1;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const i = (y * W + x) * 4; if (p[i + 1] - Math.max(p[i], p[i + 2]) < 30) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; } }
    if (x1 >= 0) boxes.push({ h: (y1 - y0) / H, cx: (x0 + x1) / 2 / W, by: y1 / H });
  }
  out.replaceChildren();
  if (boxes.length < 2) { out.append(h('span', { class: 'warn' }, 'หาตัวบนพื้นเขียวไม่เจอ (พื้นไม่ใช่สีเขียว?)')); return; }
  const hs = boxes.map((b) => b.h), zoom = (Math.max(...hs) - Math.min(...hs)) / Math.max(...hs);
  const pan = Math.max(...boxes.map((b) => b.cx)) - Math.min(...boxes.map((b) => b.cx));
  const feet = Math.max(...boxes.map((b) => b.by)) - Math.min(...boxes.map((b) => b.by));
  out.append(h('span', { class: zoom < 0.04 ? 'ok' : 'bad' }, `ขนาดตัวเปลี่ยน ${(zoom * 100).toFixed(1)}% ${zoom < 0.04 ? '(ปกติ หายใจ)' : '(กล้องน่าจะซูม)'}`),
    h('span', { class: pan < 0.02 ? 'ok' : 'bad' }, `ตัวเลื่อนซ้ายขวา ${(pan * 100).toFixed(1)}% ${pan < 0.02 ? '' : '(กล้องน่าจะแพน)'}`),
    h('span', { class: feet < 0.015 ? 'ok' : 'warn' }, `เท้าขยับขึ้นลง ${(feet * 100).toFixed(1)}%`));
}

// ---------- pixel check (set 296, owner A1+A3 · B1 still + frames · C1 list + red marks · D1 on button · E1 Claude eye check) ----------
const pxRes = new Map(); // round id → result (kept while the page is open)
const PXL = { bad: 'ต้องแก้', warn: 'ควรดู', ok: 'ผ่าน' };
function pxPixels(img, sx, sy, sw, sh, mirror) {
  const c = document.createElement('canvas'); c.width = sw; c.height = sh;
  const g = c.getContext('2d', { willReadFrequently: true });
  if (mirror) { g.translate(sw, 0); g.scale(-1, 1); }
  g.drawImage(img, sx, sy, sw, sh, 0, 0, sw, sh);
  return g.getImageData(0, 0, sw, sh).data;
}
async function pxRun(it, r) {
  if (pxRes.has(r.id)) return pxRes.get(r.id);
  const img = await loadImg(r.file), mirror = !!mirrorOf(r);
  let res;
  if (r.slot === 'frames' && r.meta) {
    const n = r.meta.n || r.meta.cols * r.meta.rows, frames = [];
    for (let i = 0; i < n; i++) { const [sx, sy, sw, sh] = sheetFrame(img, r.meta, i); frames.push({ d: pxPixels(img, sx, sy, sw, sh, mirror), W: sw, H: sh }); }
    let still = null; const sp = usedPic(it, r.form || 1);
    if (sp && isImage(sp.file)) try { const si = await loadImg(sp.file); const a = PXC.analyse(pxPixels(si, 0, 0, si.naturalWidth, si.naturalHeight, false), si.naturalWidth, si.naturalHeight); still = a.palette?.map((p) => p.hex); } catch { /* still missing */ }
    res = PXC.analyseFrames(frames, still); res.frames = frames; res.pixel = res.per[0].pixel;
  } else {
    const d = pxPixels(img, 0, 0, img.naturalWidth, img.naturalHeight, mirror);
    res = PXC.analyse(d, img.naturalWidth, img.naturalHeight); res.src = { d, W: img.naturalWidth, H: img.naturalHeight };
  }
  pxRes.set(r.id, res);
  return res;
}
// red boxes over the picture on the stage; pts are in analysed pixels (already mirrored like the screen)
function pxMarks(stage, res, pts) {
  stage.querySelector('canvas.pxmark')?.remove();
  if (!pts || !pts.length) return;
  const tgt = [...stage.children].find((e) => (e.tagName === 'IMG' || e.tagName === 'CANVAS') && !e.classList.contains('pxmark'));
  if (!tgt) return;
  const w = tgt.offsetWidth, hh = tgt.offsetHeight, s = w / res.W;
  const c = h('canvas', { class: 'pxmark', width: w, height: hh, 'aria-hidden': 'true' });
  c.style.left = tgt.offsetLeft + 'px'; c.style.top = tgt.offsetTop + 'px';
  const g = c.getContext('2d'); g.lineWidth = Math.max(2, Math.round(s / 5)); g.strokeStyle = '#ff2a2a';
  g.fillStyle = 'rgba(255,42,42,.28)';
  const pad = Math.max(1, s * 0.15);
  for (const [x, y] of pts) { g.fillRect(x * s, y * s, s, s); g.strokeRect(x * s - pad, y * s - pad, s + pad * 2, s + pad * 2); }
  stage.append(c);
}
function pxView(d, W, H, mode, z) { // small look-at views: grey value · solid silhouette · real size
  const c = h('canvas', { width: W, height: H, class: 'px' }), g = c.getContext('2d'), o = g.createImageData(W, H);
  for (let i = 0; i < d.length; i += 4) {
    const a = d[i + 3]; let r = d[i], gg = d[i + 1], b = d[i + 2];
    if (mode === 'grey') { const v = Math.round(PXC.lum(r, gg, b) * 255); r = gg = b = v; } else if (mode === 'sil') { r = gg = b = 16; }
    o.data[i] = r; o.data[i + 1] = gg; o.data[i + 2] = b; o.data[i + 3] = mode === 'sil' && a ? 255 : a;
  }
  g.putImageData(o, 0, 0); c.style.width = W * z + 'px'; c.style.height = H * z + 'px';
  return c;
}
const pxOpen = new Set(); // round ids whose check panel is open
function pxPanel(it, r, stage) {
  const box = h('section', { class: 'panel pxc', 'aria-label': 'ผลตรวจภาพ' }, h('p', { class: 'dim small' }, 'กำลังตรวจ…'));
  pxRun(it, r).then((res) => {
    box.replaceChildren();
    const frames = r.slot === 'frames' && r.meta;
    let cur = null; // key of the issue whose marks show
    const issues = res.issues.slice().sort((a, b) => ({ bad: 0, warn: 1, ok: 2 }[a.lvl] - { bad: 0, warn: 1, ok: 2 }[b.lvl]));
    const n = (l) => issues.filter((i) => i.lvl === l).length;
    const waiting = openJobs(it.id).some((q) => q.task === 'eyecheck' && q.round === r.id);
    box.append(h('div', { class: 'pxc-head' },
      h('b', {}, frames ? `ตรวจท่ายืน ${r.meta.n} เฟรม` : 'ตรวจภาพ'),
      h('span', { class: 'small' }, h('span', { class: 'bad' }, `${PXL.bad} ${n('bad')}`), ' · ', h('span', { class: 'warn' }, `${PXL.warn} ${n('warn')}`), ' · ', h('span', { class: 'ok' }, `${PXL.ok} ${n('ok')}`)),
      h('span', { class: 'sp' }),
      h('button', { class: 'primary', disabled: waiting, title: 'Claude ดูภาพนี้ด้วยตา ตอบเป็นภาษาไทยพร้อมภาพวงจุดที่ควรแก้ (ไม่แก้ภาพให้)', onclick: () => pxSend(it, r, res, stage) }, waiting ? 'ส่งแล้ว รอ Claude' : 'ส่งให้ Claude ดูด้วยตา'),
      h('button', { class: 'ghost', onclick: () => { pxOpen.delete(r.id); render(); } }, 'ปิด')));
    if (!res.pixel) { box.append(h('p', { class: 'warn small' }, res.issues[0].text)); return; }
    const showMarks = (i) => {
      stage._pxAfterDraw = null;
      if (!i) return pxMarks(stage, res, null);
      if (frames && i.frames) {
        const fs = Object.keys(i.frames).map(Number);
        stage._pxAfterDraw = (fi) => pxMarks(stage, res, i.frames[fi] || []);
        if (fs.length && stage._pxGo) stage._pxGo(fs[0]); else stage._pxAfterDraw(stage._pxFrame ? stage._pxFrame() : 0);
      } else pxMarks(stage, res, i.pts);
    };
    const row = (i) => {
      const can = i.pts.length || (i.frames && Object.keys(i.frames).length);
      const b = h(can ? 'button' : 'div', { class: 'pxi ' + i.lvl, ...(can ? { 'aria-pressed': 'false', title: 'กด = วงแดงจุดนี้บนภาพ กดอีกครั้ง = ซ่อน' } : {}) },
        h('span', { class: 'lv' }, PXL[i.lvl]), h('span', { class: 'tx' }, i.text), can ? h('span', { class: 'mk' }, 'ดูจุด') : null);
      if (can) b.onclick = () => {
        cur = cur === i.key ? null : i.key;
        box.querySelectorAll('.pxi[aria-pressed]').forEach((x) => x.setAttribute('aria-pressed', 'false'));
        if (cur) b.setAttribute('aria-pressed', 'true');
        showMarks(cur ? i : null);
      };
      return b;
    };
    const probs = issues.filter((i) => i.lvl !== 'ok'), oks = issues.filter((i) => i.lvl === 'ok');
    box.append(h('div', { class: 'pxlist' }, ...(probs.length ? probs.map(row) : [h('p', { class: 'ok small' }, 'ไม่พบปัญหาที่ตรวจอัตโนมัติได้ (ยังควรดูด้วยตาเรื่องอ่านออกไหม)')])));
    if (oks.length) box.append(h('details', { class: 'pxok' }, h('summary', { class: 'small dim' }, `ข้อที่ผ่าน (${oks.length})`), h('div', { class: 'pxlist' }, ...oks.map(row))));
    // look-at views (frame 1 for a sheet)
    const src = frames ? res.frames[0] : res.src;
    if (src && res.k === 1) {
      const z = Math.max(1, Math.min(3, Math.floor(120 / Math.max(src.W, src.H))));
      const arena = h('div', { class: 'pxarena' }, pxView(src.d, src.W, src.H, 'rgb', 1), pxView(src.d, src.W, src.H, 'rgb', 2));
      arena.style.backgroundImage = `url("${fileUrl(hub.settings.arenaBg || TEAM_BG)}")`;
      box.append(h('div', { class: 'pxviews' },
        h('figure', {}, pxView(src.d, src.W, src.H, 'grey', z), h('figcaption', {}, 'ขาวดำ (ดูความสว่าง)')),
        h('figure', {}, pxView(src.d, src.W, src.H, 'sil', z), h('figcaption', {}, 'เงาดำ (ดูรูปทรง)')),
        h('figure', {}, arena, h('figcaption', {}, 'ขนาดจริง ×1 ×2 บนฉาก'))));
    }
    if (res.palette?.length) box.append(h('div', { class: 'pxpal', 'aria-label': 'สีในภาพ' }, h('span', { class: 'small dim' }, `สีในภาพ (${res.palette.length})${frames ? ' เฟรม 1' : ''}`),
      ...res.palette.map((p) => { const s = h('span', { class: 'sw' + (p.hex === res.outline ? ' ol' : ''), title: `${p.hex} · ${p.n} เม็ด${p.hex === res.outline ? ' · สีเส้นขอบ' : ''}` }); s.style.background = p.hex; return s; })));
  }).catch(() => box.replaceChildren(h('p', { class: 'bad small' }, 'เปิดภาพไม่ได้ ตรวจไม่ได้')));
  return box;
}
function pxSend(it, r, res, stage) {
  const fi = r.slot === 'frames' && stage._pxFrame ? stage._pxFrame() : undefined;
  const sum = res.issues.filter((i) => i.lvl !== 'ok').map((i) => `- ${PXL[i.lvl]}: ${i.text}`).join('\n') || '- ตรวจอัตโนมัติไม่พบปัญหา';
  hub.queue.push({ id: uid('q'), item: it.id, task: 'eyecheck', round: r.id, frame: fi, step: ui.step, form: r.form || ui.form, t: new Date().toISOString(), state: 'open', reply: '',
    text: `ดูภาพ${r.slot === 'frames' ? `ท่ายืน (เฟรม ${fi + 1} ที่หยุดดูอยู่ + ทุกเฟรม)` : 'นิ่ง'} ${fmtDate(r.t)} ด้วยตา: อ่านออกไหม สี ขอบดำ เงา\nผลตรวจอัตโนมัติ:\n${sum}` });
  save().then(() => { toast('ส่งแล้ว พิมพ์ "ดูคิว" ในแชทให้ Claude ดู'); render(); });
}

function stillChecks(it, r) {
  r.check = r.check || {};
  const box = h('div', { class: 'panel', style: 'margin-top:12px' }, h('b', {}, 'ตรวจภาพนิ่ง (ข้อ P1)'));
  const checks = h('div', { class: 'checks' });
  STILL_CHECKS.forEach((t, i) => checks.append(h('label', {}, h('input', { type: 'checkbox', checked: !!r.check[i], onchange: (e) => { r.check[i] = e.target.checked; saveSoon(); } }), t)));
  const auto = h('div', { class: 'auto' }, h('span', { class: 'dim' }, 'ตรวจอัตโนมัติ…'));
  box.append(checks, auto);
  loadImg(r.file).then((img) => { auto.replaceChildren(h('b', { class: 'small' }, 'ตรวจอัตโนมัติ'), ...analyse(img).map(([k, t]) => h('span', { class: k }, (k === 'ok' ? '✓ ' : '! ') + t))); }).catch(() => auto.replaceChildren());
  return box;
}

function dropZone(it, slot) {
  const inp = h('input', { type: 'file', multiple: true, hidden: true, accept: slot === 'video' ? 'video/*' : slot === 'file' ? '' : 'image/*', onchange: (e) => upload(it, slot, [...e.target.files]) });
  const z = h('div', { class: 'drop', tabindex: 0, role: 'button', onclick: () => inp.click(), onkeydown: (e) => { if (e.key === 'Enter' || e.key === ' ') inp.click(); } },
    h('b', {}, slot === 'video' ? 'ลากวิดีโอมาวาง' : slot === 'file' ? 'ลากไฟล์มาวาง' : 'ลากภาพมาวาง'), h('div', { class: 'small' }, 'หรือคลิกเพื่อเลือกไฟล์'), inp);
  z.addEventListener('dragover', (e) => { e.preventDefault(); z.classList.add('over'); });
  z.addEventListener('dragleave', () => z.classList.remove('over'));
  z.addEventListener('drop', (e) => { e.preventDefault(); z.classList.remove('over'); upload(it, slot, [...e.dataTransfer.files]); });
  return z;
}
async function upload(it, slot, files) {
  for (const f of files) {
    toast(`กำลังอัปโหลด ${f.name}…`);
    const q = new URLSearchParams({ item: it.id, slot, name: f.name });
    if (it.kind === 'character') { q.set('form', String(ui.form)); if (['video', 'frames', 'file'].includes(slot)) q.set('move', ui.move); }
    try { hub = await api('/api/upload?' + q, { method: 'POST', body: f }); ui.sel = it.rounds.length ? hub.items[it.id].rounds.at(-1).id : null; }
    catch (e) { toast('อัปโหลดไม่ได้: ' + e.message); return; }
  }
  toast('เก็บแล้ว'); render();
}

function roundRow(it, r, isSel) {
  const th = h('button', { class: 'th', title: 'ดูรอบนี้', onclick: () => { ui.sel = r.id; render(); } });
  thumbInto(th, r, 72);
  const lic = h('select', { onchange: (e) => { r.licence = e.target.value; saveSoon(); }, 'aria-label': 'สถานะสิทธิ์' }, hub.settings.licences.map((l) => h('option', { value: l, selected: r.licence === l }, l)));
  const p = it.prompts.find((x) => x.id === r.promptId);
  // set 246 UI pass: one clear row = picture · date · who · "ใช้รอบนี้"; note / licence / hide / delete live under "เพิ่มเติม"
  const more = h('details', { class: 'more' }, h('summary', {}, 'เพิ่มเติม'),
    h('label', { class: 'fld' }, 'โน้ต', h('input', { type: 'text', value: r.note || '', placeholder: 'เช่น หน้าดุไป', oninput: (e) => { r.note = e.target.value; noteEl.textContent = r.note; noteEl.hidden = !r.note; saveSoon(); } })),
    h('label', { class: 'fld' }, 'สิทธิ์ภาพ', lic),
    p ? h('div', { class: 'faint', title: p.text }, `ทำจากพรอมต์วันที่ ${fmtDate(p.t)}`) : null,
    h('div', { class: 'acts' },
      h('button', { class: 'ghost', disabled: r.star && !r.archived, title: r.archived ? 'แสดงอีกครั้ง' : r.star ? 'รอบที่ใช้อยู่ซ่อนไม่ได้ เลือกรอบอื่นก่อน' : 'ซ่อนรอบนี้ (ไฟล์ไม่ถูกลบ)', onclick: () => { r.archived = !r.archived; save().then(render); } }, r.archived ? 'เลิกซ่อน' : 'ซ่อนรอบนี้'),
      h('button', { class: 'ghost danger', disabled: r.star, title: r.star ? 'รอบที่ใช้อยู่ลบไม่ได้ เลือกรอบอื่นก่อน' : 'ลบรอบนี้ออกจากคลังงาน', onclick: () => delRound(it, r) }, 'ลบถาวร')),
    r.star ? h('div', { class: 'faint' }, 'รอบที่ใช้อยู่ซ่อนหรือลบไม่ได้') : null);
  const noteEl = h('div', { class: 'note', hidden: !r.note }, r.note || '');
  return h('div', { class: `round${isSel ? ' sel' : ''}${r.star ? ' star' : ''}${r.archived ? ' arch' : ''}` }, th,
    h('div', { class: 'info' },
      h('div', { class: 'row' }, h('b', {}, fmtDate(r.t) || 'ไม่มีวันที่'), h('span', { class: 'faint' }, r.by === 'claude' ? 'Claude' : 'คุณ'),
        r.slot === 'cut' && ui.step === 'still' ? h('span', { class: 'pill' }, 'ตัดพื้น') : cutOf(it, r) ? h('span', { class: 'faint' }, '· ตัดพื้นแล้ว') : null,
        r.meta?.n ? h('span', { class: 'faint' }, `${r.meta.n} เฟรม`) : null, r.archived ? h('span', { class: 'pill' }, 'ซ่อนอยู่') : null),
      noteEl,
      h('div', { class: 'acts' },
        h('button', { class: r.star ? 'starred' : '', 'aria-pressed': String(!!r.star), title: r.star ? 'รอบนี้คือตัวที่ใช้อยู่ กดอีกครั้งเพื่อเลิกใช้' : 'ใช้รอบนี้เป็นตัวหลัก (คัดลอกเข้าคลังถาวร)', onclick: () => star(it, r) }, r.star ? '★ ใช้อยู่' : 'ใช้รอบนี้'),
        h('label', { class: 'small chk' }, h('input', { type: 'checkbox', checked: ui.cmp.includes(r.id), onchange: (e) => { ui.cmp = e.target.checked ? [...ui.cmp, r.id].slice(-2) : ui.cmp.filter((x) => x !== r.id); render(); } }), 'เทียบ'),
        r.star && !r.library && !String(r.file).startsWith('lib/') ? h('span', { class: 'faint small', title: 'จะคัดลอกเข้าคลังถาวรตอนกด "ส่งค่าเข้า Godot"' }, 'ยังไม่เข้าคลัง') : null),
      more));
}
// ลบ: removes an unstarred round + its file in art/hub/files (a still takes its unstarred cut with it).
// The permanent copy in art/library (made when a round was starred) is never deleted (set 221).
async function delRound(it, r) {
  const cut = cutOf(it, r), withCut = cut && !cut.star;
  if (!confirm(`ลบรอบ ${fmtDate(r.t)} ถาวร?${withCut ? '\nภาพตัดพื้นของภาพนี้จะถูกลบด้วย' : ''}\nไฟล์ในคลังงานจะหายและกู้คืนไม่ได้ (สำเนาในคลังถาวร art/library ถ้ามี ยังอยู่)`)) return;
  try {
    for (const x of withCut ? [cut, r] : [r]) hub = await api(`/api/delete?item=${encodeURIComponent(it.id)}&round=${encodeURIComponent(x.id)}`, { method: 'POST' });
    ui.sel = null; ui.cmp = ui.cmp.filter((x) => x !== r.id); toast('ลบแล้ว');
  } catch (e) { toast('ลบไม่ได้: ' + e.message); }
  render();
}
async function star(it, r) {
  try {
    const on = r.star ? 0 : 1; // owner set 248: one ★ across originals + cuts, the server clears the other one
    hub = await api(`/api/star?item=${encodeURIComponent(it.id)}&round=${encodeURIComponent(r.id)}&on=${on}`, { method: 'POST' });
    // set 261: a new ★ still/cut drops an older board pin ("ใช้เป็นภาพหน้าภาพรวม"), else the board kept showing the pinned old picture
    const cur = hub.items[it.id];
    if (on && cur && cur.kind === 'character' && ['still', 'cut'].includes(r.slot) && cur.thumb && cur.thumb !== r.id) { delete cur.thumb; await save(); }
    toast(r.star ? 'เลิกเลือกแล้ว' : 'เลือกแล้ว และเก็บเข้าคลังถาวร');
  } catch (e) { toast(e.message); }
  render();
}

function mediaEl(r, cls) {
  if (r.slot === 'frames' && r.meta) { const c = flipped(h('canvas', { class: cls }), r); loadImg(r.file).then((img) => { const [sx, sy, sw, sh] = sheetFrame(img, r.meta, 0); const k = keyed(img, sx, sy, sw, sh); c.width = sw; c.height = sh; c.getContext('2d').drawImage(k, 0, 0); }).catch(() => c.classList.add('broken')); return c; }
  if (isVideo(r.file)) return flipped(h('video', { class: cls, src: fileUrl(r.file), autoplay: true, loop: true, muted: true, playsinline: true }), r);
  return flipped(h('img', { class: cls, src: fileUrl(r.file), alt: '' }), r);
}
function compareDialog(it) {
  const [a, b] = ui.cmp.map((id) => it.rounds.find((r) => r.id === id));
  if (!a || !b) return;
  let mode = 'side';
  const body = $('dlgBody');
  const draw = () => {
    body.replaceChildren();
    const bar = h('div', { class: 'tools' }, h('span', { class: 'seg' },
      h('button', { class: mode === 'side' ? 'on' : '', onclick: () => { mode = 'side'; draw(); } }, 'วางคู่กัน'),
      h('button', { class: mode === 'slide' ? 'on' : '', onclick: () => { mode = 'slide'; draw(); } }, 'เลื่อนแถบทับกัน')),
    h('span', { class: 'sp' }), h('button', { onclick: () => $('dlg').close() }, 'ปิด'));
    body.append(bar);
    const cap = (r) => `${fmtDate(r.t)} ${r.note || ''}`;
    if (mode === 'side') body.append(h('div', { class: 'cmp-side' }, [a, b].map((r) => h('div', {}, mediaEl(r), h('div', { class: 'small dim' }, cap(r))))));
    else {
      const top = mediaEl(b, 'layer');
      const rng = h('input', { type: 'range', min: 0, max: 100, value: 50, style: 'width:100%', oninput: (e) => { top.style.clipPath = `inset(0 0 0 ${e.target.value}%)`; } });
      top.style.clipPath = 'inset(0 0 0 50%)';
      body.append(h('div', { class: 'cmp bg-checker' }, mediaEl(a, 'layer'), top), rng, h('div', { class: 'row small dim' }, h('span', {}, 'ซ้าย: ' + cap(a)), h('span', { class: 'sp' }), h('span', {}, 'ขวา: ' + cap(b))));
    }
  };
  draw();
  $('dlg').showModal();
}

// ---------- shadow editor (E1: feet + ground line + one oval + sun-cast) ----------
// owner set 248 B: idle frames made from the picture in use (each frame can get its own shadow), else the picture in use itself.
// Frames older than the picture in use belong to an earlier picture (e.g. old painted frames under a new pixel still) and are skipped.
// set 264: the ★ frames win over the round the shadow was saved on (a frame pixel edit = new ★ round; the tab kept showing the old sheet).
function shadowSource(it, f = 1) {
  if (!framesOn()) return usedPic(it, f); // set 355 A1: frames hidden = the shadow tab works on the picture in use
  const sh = it[fk('shadow', f)];
  const set = sh?.round && it.rounds.find((r) => r.id === sh.round && !r.archived && r.slot === 'frames' && (r.form || 1) === f); // Claude sets it on new frames
  const fr = pick(it, 'frames', f, 'idle') || set || latest(it, 'frames', f, 'idle'), u = usedPic(it, f);
  return fr && (!u || (fr.t || '') >= (u.t || '')) ? fr : u || fr;
}
// set 399 (owner B1 C1): the ★ idle frames shadowSource leaves out because the picture in use is newer (null = nothing is skipped)
function skippedFrames(it, f = 1) {
  if (!framesOn() || it.kind !== 'character') return null;
  const fr = pick(it, 'frames', f, 'idle'), u = usedPic(it, f);
  return fr && u && (fr.t || '') < (u.t || '') ? fr : null;
}
// feet, shadow and size set on another picture of the same creature move onto a sheet by the known padding (a still = 0, a sheet = meta.pad)
function carryFeet(it, f, nr) {
  const m = nr.meta, sh = it[fk('shadow', f)], sc = it[fk('scale', f)], size = [m.fw, m.fh];
  if (sc) { sc.size = [...size]; sc.round = nr.id; } // k = size of one pixel, the same on every sheet
  if (!sh || !Array.isArray(sh.feet)) return true;
  if (sameSheet(it, sh.round, nr)) { sh.round = nr.id; return true; }
  const from = it.rounds.find((r) => r.id === sh.round), padOf = (r) => (r?.slot === 'still' || r?.slot === 'cut' ? [0, 0, 0, 0] : Array.isArray(r?.meta?.pad) && r.meta.pad.length === 4 ? r.meta.pad : null);
  const a = padOf(from), b = padOf(nr);
  if (!a || !b || !Array.isArray(sh.size) || !(sh.size[0] > 0) || !(sh.size[1] > 0)) return false;
  sh.feet = [0, 1].map((i) => +((sh.feet[i] * sh.size[i] - a[i] + b[i]) / size[i]).toFixed(4));
  sh.size = [...size]; sh.round = nr.id; delete sh.frames; // per-frame shadows belong to the other sheet
  return true;
}
// "ใช้เฟรม ★ ชุดนี้ต่อ" = the same file as a new ★ frames round (no pixel change), so it is newer than the picture again (done by hand in set 396)
async function reuseFrames(it, f, fr) {
  const res = await fetch(fileUrl(fr.file)); if (!res.ok) throw new Error('เปิดไฟล์เฟรมไม่ได้');
  if (!(await flushSave())) return; // a waiting autosave goes out first (its own message is already on screen)
  const nr = await saveSheet(it, f, await res.blob(), { ...fr.meta }, fr.orig && /\.\w+$/.test(fr.orig) ? fr.orig : fr.file.split('/').pop(), `ใช้เฟรมชุดเดิม (${fmtDate(fr.t)}) ต่อกับภาพนิ่งใหม่ ไม่แก้พิกเซล${fr.note ? ' · ' + fr.note : ''}`, !!fr.flip, true);
  const feetOk = carryFeet(hub.items[it.id], f, nr); await save();
  ui.sel = ui.step === 'frames' ? nr.id : null;
  toast(feetOk ? 'ใช้เฟรม ★ ชุดนี้แล้ว จุดเท้าและเงาย้ายตามมาให้แล้ว' : 'ใช้เฟรม ★ ชุดนี้แล้ว แต่ย้ายจุดเท้าให้ไม่ได้ เช็กในแท็บเงา'); render();
}
function skippedBar(it, f, fr) {
  const u = usedPic(it, f), day = fmtDate(fr.t) !== fmtDate(u.t), hm = (r, n) => new Date(r.t).toTimeString().slice(0, n), when = (r) => (day ? fmtDate(r.t) : hm(r, hm(u, 5) === hm(fr, 5) ? 8 : 5)); // same day = the clock time
  const b = h('button', { class: 'primary', title: 'บันทึกเฟรมชุดเดิมเป็นรอบ ★ ใหม่ ไม่แก้พิกเซล', onclick: async () => { b.disabled = true; try { await reuseFrames(it, f, fr); } catch (e) { toast('ใช้เฟรมชุดนี้ไม่ได้: ' + e.message); } finally { b.disabled = false; } } }, 'ใช้เฟรม ★ ชุดนี้ต่อ');
  return h('div', { class: 'job skipfr', role: 'status' }, h('div', { class: 'skipfr-t' }, h('b', {}, `เฟรม ★ ร่าง ${f} ไม่ถูกใช้`),
    h('span', { class: 'small' }, `ภาพนิ่งที่ใช้อยู่ (${when(u)}) ใหม่กว่าเฟรม ★ (${when(fr)}) เงา ขนาด และค่าที่ส่งเข้า Godot จึงใช้ภาพนิ่งแทน`),
    h('span', { class: 'small dim' }, 'ถ้าเฟรมยังตรงกับภาพนิ่งนี้ กดปุ่มใช้ต่อได้เลย ถ้าไม่ตรง ให้โคลนภาพ ★ ใหม่ในขั้นเฟรม')), b);
}
// per-frame shadows follow a frames round onto an edited copy of the same sheet (same grid + frame size), set 264
function sameSheet(it, id, r) {
  if (!r || r.slot !== 'frames') return false;
  if (id === r.id) return true;
  const o = it.rounds.find((x) => x.id === id && x.slot === 'frames'), a = o?.meta, b = r.meta;
  return !!(a && b && ['cols', 'rows', 'fw', 'fh', 'n'].every((k) => a[k] === b[k]));
}
function guessFeet(k) {
  const g = k.getContext('2d', { willReadFrequently: true }), W = k.width, H = k.height;
  const p = g.getImageData(0, 0, W, H).data;
  let bottom = -1;
  for (let y = H - 1; y >= 0 && bottom < 0; y--) for (let x = 0; x < W; x++) if (p[(y * W + x) * 4 + 3] > 128) { bottom = y; break; }
  if (bottom < 0) return [0.5, 1];
  // x = middle between leftmost and rightmost solid pixel of the bottom 12 % (a mean got pulled onto one big fist)
  const band = Math.max(2, Math.round(H * 0.12));
  let x0 = W, x1 = -1;
  for (let y = Math.max(0, bottom - band); y <= bottom; y++) for (let x = 0; x < W; x++) if (p[(y * W + x) * 4 + 3] > 128) { if (x < x0) x0 = x; if (x > x1) x1 = x; }
  return [+(x1 >= 0 ? (x0 + x1 + 1) / 2 / W : 0.5).toFixed(4), +((bottom + 1) / H).toFixed(4)];
}
function renderShadow(m, it) {
  const F = ui.form, SK = fk('shadow', F); // set 267 C1: form 3 has its own shadow (it[SK]3)
  const src = shadowSource(it, F);
  if (!src) { m.append(h('p', { class: 'dim' }, 'ต้องมีภาพนิ่ง ภาพตัดพื้น หรือเฟรมก่อน จึงจะตั้งเงาได้')); return; }
  const work = h('div', { class: 'work' });
  const left = h('div', { class: 'shadow-ed' });
  const cv = h('canvas', { width: 900, height: 560, 'aria-label': 'ตัวแก้เงา: ลากตัวละครเพื่อวางเท้าบนจุดกลางช่อง ลากวงเงาเพื่อย้าย ลากจุดขอบเพื่อปรับขนาด' });
  left.append(cv, h('p', { class: 'small faint' }, 'เงาตามตัว: ลากจุดส้มกลมที่ปลายเงาเพื่อปรับทิศและความยาว · ลากสี่เหลี่ยมส้มที่มุมเพื่อยืด/ให้ฐานชนเท้าหน้าและเท้าหลัง · ลากตัวเงาเพื่อเลื่อน · ลากตัวละครให้เท้าแตะกากบาท (เงาเริ่มที่เท้า) · ภาพนี้คือตัวอย่างโดยประมาณ ของจริงให้ดูในเกม'));
  const right = h('div', {});
  work.append(left, right);
  m.append(work);
  const hit = document.createElement('canvas'); hit.width = cv.width; hit.height = cv.height;
  const hitG = hit.getContext('2d', { willReadFrequently: true });
  let s = it[SK] ? JSON.parse(JSON.stringify(it[SK])) : null, base = null; // s = what the handles edit: base (every frame) or one frame's own shadow
  let ov = {}, editK = null; // owner set 248 B: ov[i] = frame i's own shadow (same shape as base); editK = the frame being edited, null = every frame
  if (s) { if (s.frames && sameSheet(it, it[SK].round, src)) for (const [k, v] of Object.entries(s.frames)) ov[k] = v; delete s.frames; delete s.face; }
  let frames = [], fi = 0, playing = true, bg = null, size = [0, 0];
  const pitch = () => hub.settings.camPitch || 40;
  const mir = mirrorOf(src); // the editor shows the creature the way the still step shows it (owner set 248); feet below are in that view
  const feetPic = (o = s) => [mir ? +(1 - o.feet[0]).toFixed(4) : o.feet[0], o.feet[1]];
  const commit = () => {
    if (editK != null) ov[editK] = s; else base = s;
    const fr = Object.entries(ov).map(([k, v]) => [k, { feet: feetPic(v), cast: v.cast }]);
    it[SK] = { ...base, feet: feetPic(base), size, round: src.id, ...(fr.length ? { frames: Object.fromEntries(fr) } : {}) };
    saveSoon(); stripOwn();
  };
  // sliders
  const sl = h('div', { class: 'sliders' });
  const vals = {};
  const slider = (label, get, set, min, max, stepv, fmt = (v) => v.toFixed(2)) => {
    const out = h('span', { class: 'small dim' });
    const r = h('input', { type: 'range', min, max, step: stepv, oninput: (e) => { set(Number(e.target.value)); out.textContent = fmt(Number(e.target.value)); commit(); draw(); } });
    vals[label] = () => { r.value = get(); out.textContent = fmt(get()); };
    sl.append(h('label', { class: 'small' }, label), r, out);
  };
  slider('ความยาวเงาตามตัว', () => s.cast.len, (v) => { s.cast.len = v; }, 0, 2, 0.01);
  slider('ความเข้มเงาตามตัว', () => s.cast.str, (v) => { s.cast.str = v; }, 0, 1, 0.01);
  slider('ความฟุ้งเงาตามตัว', () => s.cast.blur ?? 0.3, (v) => { s.cast.blur = v; }, 0, 1, 0.01);
  slider('ทิศแดด (ใช้ร่วมทุกตัว)', () => hub.settings.sunAngle ?? SUN_DEFAULT_ANGLE, (v) => { hub.settings.sunAngle = v; }, -180, 180, 0.5, (v) => v.toFixed(0) + '°');
  const pitchSel = h('select', { onchange: (e) => { hub.settings.camPitch = Number(e.target.value); saveSoon(); draw(); } },
    [[14, 'กล้องเกมตอนนี้ (ก้ม 14°)'], [40, 'กล้องเกมรุ่นเก่า (ก้ม 40°)'], [8.5, 'กล้อง r36 (ก้ม 8.5°)']].map(([v, t]) => h('option', { value: v, selected: pitch() === v }, t)));
  const feetOut = h('div', { class: 'small dim' });
  right.append(h('h3', {}, 'ค่าเงาของตัวนี้'), sl,
    h('h3', {}, 'จุดเท้า'), feetOut,
    h('div', { class: 'tools' },
      h('button', { onclick: () => { const f = frames[editK ?? 0]; if (!f) return; s.feet = guessFeet(f); commit(); sync(); draw(); } }, 'ให้ Claude หาจุดเท้าใหม่'),
      h('button', { class: 'ghost', onclick: () => { s.cast.ox = 0; s.cast.oy = 0; s.cast.k = null; commit(); draw(); } }, 'คืนรูปเงาตามตัว'),
      h('button', { class: 'ghost', onclick: () => { if (editK != null) { const k = editK; delete ov[k]; editK = null; s = base; commit(); editFrame(k); return; } s = JSON.parse(JSON.stringify(SHADOW_DEFAULT)); if (frames[0]) s.feet = guessFeet(frames[0]); commit(); sync(); draw(); } }, 'คืนค่าเริ่มต้น')),
    h('h3', {}, 'มุมกล้องที่ใช้ดู'), pitchSel,
    frames.length > 1 || src.slot === 'frames' ? h('div', { class: 'tools' }, h('button', { onclick: () => { playing = !playing; } }, 'เล่น/หยุดท่าหายใจ')) : '', // '' not null: DOM append prints null
    h('p', { class: 'small faint' }, `ตั้งบนภาพ: ${src.file.split('/').pop()} · กด "ส่งค่าเข้า Godot" ด้านบนเมื่อปรับครบ`));
  function sync() { for (const f of Object.values(vals)) f(); feetOut.textContent = `ตำแหน่งในภาพ x ${(feetPic()[0] * 100).toFixed(1)}% · เส้นพื้น y ${(s.feet[1] * 100).toFixed(1)}% · ภาพ ${size[0]}×${size[1]} px`; }
  // geometry (canvas px)
  const geo = () => {
    const W = cv.width, H = cv.height, T = 300, k = Math.sin(pitch() * Math.PI / 180);
    const C = { x: W * 0.5, y: H * 0.74 };
    const f = frames[fi] || frames[0];
    const sh = SPR_H / TILE * T, sw = f ? sh * f.width / f.height : sh;
    return { W, H, T, k, C, sh, sw, f };
  };
  function draw() { // while every frame plays, a frame with its own shadow shows that one
    const keep = s; if (editK == null && ov[fi]) s = ov[fi];
    try { drawNow(); } finally { s = keep; }
  }
  function drawNow() {
    const g = cv.getContext('2d'); const { W, H, T, k, C, sh, sw, f } = geo();
    g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, W, H);
    if (bg) { const r = Math.max(W / bg.width, H / bg.height); g.globalAlpha = 0.85; g.drawImage(bg, (W - bg.width * r) / 2, (H - bg.height * r) * 0.7, bg.width * r, bg.height * r); g.globalAlpha = 1; }
    else { const gr = g.createLinearGradient(0, 0, 0, H); gr.addColorStop(0, '#2f3a33'); gr.addColorStop(1, '#4a5a44'); g.fillStyle = gr; g.fillRect(0, 0, W, H); }
    // slot ring
    const rr = RING_R / TILE * T;
    g.strokeStyle = 'rgba(150,200,255,.55)'; g.lineWidth = 3; g.beginPath(); g.ellipse(C.x, C.y, rr, rr * k, 0, 0, Math.PI * 2); g.stroke();
    if (!f) return;
    const fx = s.feet[0] * sw, fy = s.feet[1] * sh; // feet inside the drawn sprite
    // shadow that follows the body (owner F1): the picture rows above the ground line, darkened, faded to the head,
    // blurred (softness), then warped onto 4 ground corners — start = sun projection, each corner can be dragged
    const cg = castGeo();
    hitG.setTransform(1, 0, 0, 1, 0, 0); hitG.clearRect(0, 0, W, H);
    if (s.cast.len > 0 && cg.silH > 0) {
      const sil = silCanvas(f, cg.silH);
      g.globalAlpha = Math.max(0.05, s.cast.str); warp(g, sil, cg); g.globalAlpha = 1;
      warp(hitG, sil, cg);
    }
    // oval
    const o = s.oval, ox = C.x + o.dx * T, oy = C.y + o.dy * T * k, rw = o.w * T / 2, rh = Math.max(2, o.h * T * k / 2);
    const ovOn = o.on !== false;
    if (ovOn) { g.save(); g.translate(ox, oy); g.scale(1, rh / rw);
    const rg = g.createRadialGradient(0, 0, 0, 0, 0, rw); rg.addColorStop(0, `rgba(0,0,0,${0.55 * o.a})`); rg.addColorStop(0.6, `rgba(0,0,0,${0.35 * o.a})`); rg.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = rg; g.beginPath(); g.arc(0, 0, rw, 0, Math.PI * 2); g.fill(); g.restore(); }
    // sprite
    const x0 = C.x - fx, y0 = C.y - fy;
    g.imageSmoothingEnabled = f.width > 300; g.drawImage(f, x0, y0, sw, sh);
    // ground line + feet cross + oval handles
    g.strokeStyle = 'rgba(255,230,120,.8)'; g.setLineDash([6, 5]); g.lineWidth = 1.5; g.beginPath(); g.moveTo(x0 - 20, C.y); g.lineTo(x0 + sw + 20, C.y); g.stroke(); g.setLineDash([]);
    g.strokeStyle = '#ffe678'; g.lineWidth = 2; g.beginPath(); g.moveTo(C.x - 10, C.y); g.lineTo(C.x + 10, C.y); g.moveTo(C.x, C.y - 10); g.lineTo(C.x, C.y + 10); g.stroke();
    g.fillStyle = '#fff'; g.strokeStyle = '#000';
    if (ovOn) for (const [hx, hy] of [[ox + rw, oy], [ox, oy + rh]]) { g.beginPath(); g.arc(hx, hy, 6, 0, Math.PI * 2); g.fill(); g.stroke(); }
    // cast-shadow tip handle (orange) on a dashed line from where the shadow starts
    g.strokeStyle = 'rgba(255,160,60,.9)'; g.setLineDash([5, 4]); g.lineWidth = 1.5; g.beginPath(); g.moveTo(cg.bx, cg.by); g.lineTo(cg.tip.x, cg.tip.y); g.stroke(); g.setLineDash([]);
    g.fillStyle = '#ff9a3c'; g.strokeStyle = '#000'; g.beginPath(); g.arc(cg.tip.x, cg.tip.y, 9, 0, Math.PI * 2); g.fill(); g.stroke();
    // 4 corner handles (orange squares): base corners meet the front / back feet, top corners stretch or tilt the tip
    g.strokeStyle = 'rgba(255,160,60,.5)'; g.lineWidth = 1; g.beginPath();
    g.moveTo(cg.q.bl.x, cg.q.bl.y); g.lineTo(cg.q.br.x, cg.q.br.y); g.lineTo(cg.q.tr.x, cg.q.tr.y); g.lineTo(cg.q.tl.x, cg.q.tl.y); g.closePath(); g.stroke();
    for (const c of Object.values(cg.q)) { g.fillStyle = '#ffb35c'; g.strokeStyle = '#000'; g.fillRect(c.x - 6, c.y - 6, 12, 12); g.strokeRect(c.x - 6, c.y - 6, 12, 12); }
  }
  // dark, faded, blurred silhouette of the rows above the ground line (padding = room for the blur)
  function silCanvas(f, silH) {
    const bl = Math.round((s.cast.blur ?? 0.3) * 0.12 * f.height), pad = bl * 2 + 1;
    const base = document.createElement('canvas'); base.width = f.width; base.height = silH;
    const bg2 = base.getContext('2d'); bg2.drawImage(f, 0, 0, f.width, silH, 0, 0, f.width, silH);
    bg2.globalCompositeOperation = 'source-in'; bg2.fillStyle = 'rgb(13,18,33)'; bg2.fillRect(0, 0, f.width, silH);
    bg2.globalCompositeOperation = 'destination-in'; const fd = bg2.createLinearGradient(0, silH, 0, 0); fd.addColorStop(0, '#000'); fd.addColorStop(1, 'rgba(0,0,0,.35)'); bg2.fillStyle = fd; bg2.fillRect(0, 0, f.width, silH);
    const c = document.createElement('canvas'); c.width = f.width + pad * 2; c.height = silH + pad * 2;
    const cg2 = c.getContext('2d'); if (bl > 0) cg2.filter = `blur(${bl}px)`; cg2.drawImage(base, pad, pad);
    c.pad = pad; c.fw = f.width; c.fh = silH;
    return c;
  }
  // draw sil onto the quad cg.q in thin horizontal strips (each strip = one affine piece of the bilinear warp)
  function warp(ctx, sil, cg) {
    const { tl, tr, bl, br } = cg.q, pad = sil.pad, fw = sil.fw, fh = sil.fh;
    const L = (u, t) => ({ x: (tl.x + (tr.x - tl.x) * u) * (1 - t) + (bl.x + (br.x - bl.x) * u) * t, y: (tl.y + (tr.y - tl.y) * u) * (1 - t) + (bl.y + (br.y - bl.y) * u) * t });
    const N = Object.values(s.cast.k || {}).some((v) => v[0] || v[1]) ? 40 : 1, u0 = -pad / fw, u1 = (fw + pad) / fw; // set 393: same as drawUnitShadow
    ctx.imageSmoothingEnabled = true;
    for (let i = 0; i < N; i++) {
      const y0 = (sil.height * i) / N, y1 = (sil.height * (i + 1)) / N;
      const t0 = (y0 - pad) / fh, t1 = (y1 - pad) / fh;
      const A = L(u0, t0), B = L(u1, t0), Cc = L(u0, t1);
      const a = (B.x - A.x) / sil.width, b = (B.y - A.y) / sil.width, c = (Cc.x - A.x) / (y1 - y0), d = (Cc.y - A.y) / (y1 - y0);
      ctx.setTransform(a, b, c, d, A.x - c * y0, A.y - d * y0);
      ctx.drawImage(sil, 0, y0, sil.width, Math.min(sil.height - y0, y1 - y0 + 1), 0, y0, sil.width, Math.min(sil.height - y0, y1 - y0 + 1));
    }
    ctx.setTransform(1, 0, 0, 1, 0, 0);
  }
  // cast geometry: image (u, v) -> canvas = (a*u + c*v + e, d*v + f)
  function castGeo() {
    const { T, k, C, sh, sw, f } = geo(), D = sunDir(), m = s.cast.len * SUN_REACH;
    const fw = f ? f.width : 1, fh = f ? f.height : 1;
    const bx = C.x + (s.cast.ox || 0) * T, by = C.y + (s.cast.oy || 0) * T * k;
    const a = sw / fw, c = -(sh / fh) * m * D.x, d = -(sh / fh) * m * D.z * k;
    const hgt = Math.max(1, s.feet[1] * sh);
    const e = bx - a * s.feet[0] * fw - c * s.feet[1] * fh, ff = by - d * s.feet[1] * fh, silH = Math.max(1, Math.round(s.feet[1] * fh));
    const P = (u, v) => ({ x: a * u + c * v + e, y: d * v + ff });
    const K = s.cast.k || {}, off = (pt, kk) => ({ x: pt.x + ((K[kk] || [0, 0])[0]) * T, y: pt.y + ((K[kk] || [0, 0])[1]) * T * k });
    const q = { tl: off(P(0, 0), 'tl'), tr: off(P(fw, 0), 'tr'), bl: off(P(0, silH), 'bl'), br: off(P(fw, silH), 'br') };
    const tip = { x: (q.tl.x + q.tr.x) / 2, y: (q.tl.y + q.tr.y) / 2 };
    const base0 = P(s.feet[0] * fw, silH);
    return { a, c, d, e, f: ff, bx: base0.x, by: base0.y, hgt, silH, q, tip, def: { tl: P(0, 0), tr: P(fw, 0), bl: P(0, silH), br: P(fw, silH) } };
  }
  // dragging
  let drag = null;
  const pos = (e) => { const r = cv.getBoundingClientRect(); return { x: (e.clientX - r.left) * cv.width / r.width, y: (e.clientY - r.top) * cv.height / r.height }; };
  cv.addEventListener('pointerdown', (e) => {
    if (!s) return;
    const p = pos(e), { T, k, C, sh, sw } = geo(), o = s.oval;
    const ox = C.x + o.dx * T, oy = C.y + o.dy * T * k, rw = o.w * T / 2, rh = Math.max(2, o.h * T * k / 2);
    const near = (x, y) => Math.hypot(p.x - x, p.y - y) < 14;
    const x0 = C.x - s.feet[0] * sw, y0 = C.y - s.feet[1] * sh;
    const cg = castGeo();
    const onSil = hitG.getImageData(Math.round(p.x), Math.round(p.y), 1, 1).data[3] > 20;
    const corner = Object.entries(cg.q).find(([, c]) => Math.abs(p.x - c.x) < 10 && Math.abs(p.y - c.y) < 10);
    if (corner) drag = { t: 'corner', kk: corner[0], sx: p.x, sy: p.y, o: [...((s.cast.k || {})[corner[0]] || [0, 0])] };
    else if (Math.hypot(p.x - cg.tip.x, p.y - cg.tip.y) < 16) drag = { t: 'tip' };
    else if (o.on !== false && near(ox + rw, oy)) drag = { t: 'w' };
    else if (o.on !== false && near(ox, oy + rh)) drag = { t: 'h' };
    else if (p.x > x0 && p.x < x0 + sw && p.y > y0 && p.y < C.y - 6) drag = { t: 'feet', sx: p.x, sy: p.y, f: [...s.feet] };
    else if (onSil) drag = { t: 'cast', sx: p.x, sy: p.y, ox: s.cast.ox || 0, oy: s.cast.oy || 0 };
    else if (o.on !== false && ((p.x - ox) / rw) ** 2 + ((p.y - oy) / rh) ** 2 <= 1) drag = { t: 'oval', sx: p.x, sy: p.y, dx: o.dx, dy: o.dy };
    else if (p.x > x0 && p.x < x0 + sw && p.y > y0 && p.y < y0 + sh) drag = { t: 'feet', sx: p.x, sy: p.y, f: [...s.feet] };
    if (drag) { try { cv.setPointerCapture(e.pointerId); } catch { /* synthetic pointer */ } cv.style.cursor = 'grabbing'; }
  });
  cv.addEventListener('pointermove', (e) => {
    if (!drag) return;
    const p = pos(e), { T, k, C, sh, sw } = geo(), o = s.oval;
    if (drag.t === 'tip') {
      const cg = castGeo(), kt = s.cast.k || {}, tdx = (((kt.tl || [0, 0])[0]) + ((kt.tr || [0, 0])[0])) / 2 * T, tdz = (((kt.tl || [0, 0])[1]) + ((kt.tr || [0, 0])[1])) / 2 * T;
      const vx = p.x - tdx - cg.bx, vz = (p.y - tdz * k - cg.by) / k;
      s.cast.len = Math.max(0, Math.min(2, Math.hypot(vx, vz) / cg.hgt / SUN_REACH));
      hub.settings.sunAngle = +(Math.atan2(vz, vx) * 180 / Math.PI).toFixed(1);
    }
    if (drag.t === 'corner') { s.cast.k = { ...(s.cast.k || {}) }; s.cast.k[drag.kk] = [Math.max(-3, Math.min(3, drag.o[0] + (p.x - drag.sx) / T)), Math.max(-3, Math.min(3, drag.o[1] + (p.y - drag.sy) / (T * k)))]; }
    if (drag.t === 'cast') { s.cast.ox = Math.max(-1, Math.min(1, drag.ox + (p.x - drag.sx) / T)); s.cast.oy = Math.max(-1, Math.min(1, drag.oy + (p.y - drag.sy) / (T * k))); }
    if (drag.t === 'w') o.w = Math.max(0.1, Math.min(2, Math.abs(p.x - (C.x + o.dx * T)) * 2 / T));
    if (drag.t === 'h') o.h = Math.max(0.05, Math.min(2, Math.abs(p.y - (C.y + o.dy * T * k)) * 2 / (T * k)));
    if (drag.t === 'oval') { o.dx = Math.max(-1, Math.min(1, drag.dx + (p.x - drag.sx) / T)); o.dy = Math.max(-1, Math.min(1, drag.dy + (p.y - drag.sy) / (T * k))); }
    if (drag.t === 'feet') { s.feet = [Math.max(0, Math.min(1, drag.f[0] - (p.x - drag.sx) / sw)), Math.max(0, Math.min(1, drag.f[1] - (p.y - drag.sy) / sh))]; }
    sync(); draw();
  });
  const end = () => { if (drag) { drag = null; cv.style.cursor = ''; s.feet = s.feet.map((v) => +v.toFixed(4)); for (const kk of ['dx', 'dy', 'w', 'h']) s.oval[kk] = +s.oval[kk].toFixed(3); for (const kk of ['len', 'ox', 'oy']) s.cast[kk] = +(s.cast[kk] || 0).toFixed(3); if (s.cast.k) for (const kk in s.cast.k) s.cast.k[kk] = s.cast.k[kk].map((v) => +v.toFixed(3)); commit(); sync(); } };
  cv.addEventListener('pointerup', end); cv.addEventListener('pointercancel', end);
  // load pictures
  (async () => {
    if (hub.settings.arenaBg) bg = await loadImg(hub.settings.arenaBg).catch(() => null);
    const img = await loadImg(src.file);
    if (src.slot === 'frames' && src.meta) { for (let i = 0; i < (src.meta.n || 1); i++) frames.push(keyed(img, ...sheetFrame(img, src.meta, i))); size = [src.meta.fw, src.meta.fh]; }
    else { frames = [keyed(img)]; size = [img.naturalWidth, img.naturalHeight]; }
    if (mir) frames = frames.map(mirrorCanvas);
    const other = s && it[SK]?.round !== src.id && !(Array.isArray(s.size) && s.size[0] === size[0] && s.size[1] === size[1]);
    if (!s || !Array.isArray(s.feet)) { s = { ...JSON.parse(JSON.stringify(SHADOW_DEFAULT)), ...(s || {}) }; s.feet = guessFeet(frames[0]); } // saved only once the owner changes something
    else if (other) { s.feet = guessFeet(frames[0]); left.append(h('p', { class: 'small warn' }, 'จุดเท้าเดิมตั้งไว้กับภาพอื่น หาจุดเท้าใหม่บนภาพนี้ให้แล้ว (บันทึกเมื่อคุณแก้อะไรสักอย่าง)')); }
    else if (mir) s.feet = [+(1 - s.feet[0]).toFixed(4), s.feet[1]];
    s.oval = { ...SHADOW_DEFAULT.oval, ...s.oval, on: false }; s.cast = { ...SHADOW_DEFAULT.cast, ...s.cast };
    base = s;
    for (const k of Object.keys(ov)) { const v = ov[k]; ov[k] = { ...JSON.parse(JSON.stringify(base)), feet: [mir ? +(1 - v.feet[0]).toFixed(4) : v.feet[0], v.feet[1]], cast: { ...base.cast, ...(v.cast || {}) } }; }
    sync(); draw();
    let last = 0; const ms = src.meta?.ms || 190;
    const seqS = src.slot === 'frames' ? frameSeq({ ...src.meta, n: frames.length }) : [0]; let stS = 0; // owner set 257 D1: ไป-กลับ
    const tick = (t) => { if (!cv.isConnected) return; if (playing && editK == null && frames.length > 1 && t - last >= holdMs(ms, stS)) { last = t; stS = (stS + 1) % seqS.length; fi = seqS[stS] ?? 0; draw(); stripMark(); } requestAnimationFrame(tick); };
    requestAnimationFrame(tick);
    await frameStrip(img);
  })().catch(() => left.append(h('p', { class: 'bad' }, 'เปิดภาพไม่ได้')));
  // owner (set 246): every frame of the idle video as small pictures under the editor; pick one → use it as the still
  let stripBtns = [], stripSel = 0, stripSame = false, allBtn = null, editInfo = null, clearBtn = null;
  function stripMark() { if (stripSame && editK == null) { stripSel = fi; stripBtns.forEach((b, j) => b.classList.toggle('on', j === fi)); } }
  function stripOwn() { // which frames have their own shadow + what the handles edit now
    stripBtns.forEach((b, j) => b.classList.toggle('own', !!ov[j]));
    if (allBtn) { allBtn.classList.toggle('on', editK == null); allBtn.setAttribute('aria-pressed', String(editK == null)); }
    if (editInfo) editInfo.textContent = editK == null ? `กำลังแก้: เงาทุกเฟรม${Object.keys(ov).length ? ` (ยกเว้น ${Object.keys(ov).length} เฟรมที่แก้แยกไว้ จุดสีส้ม)` : ''}` : `กำลังแก้: เงาเฉพาะเฟรม ${editK + 1}${ov[editK] ? ' (แก้แยกแล้ว)' : ' (ยังใช้แบบทุกเฟรม แก้อะไรก็จะแยกเป็นของเฟรมนี้)'}`;
    if (clearBtn) clearBtn.hidden = editK == null || !ov[editK];
  }
  function editFrame(k) { // k = null: every frame (plays); a number: that frame only (paused on it)
    editK = k; s = k == null ? base : ov[k] || JSON.parse(JSON.stringify(base));
    if (k == null) playing = true; else { playing = false; fi = k; stripSel = k; stripBtns.forEach((b, j) => b.classList.toggle('on', j === k)); }
    sync(); draw(); stripOwn();
  }
  async function frameStrip(srcImg) {
    if (!framesOn()) return; // set 355 A1
    const fr = src.slot === 'frames' && src.meta ? src : pick(it, 'frames', F, 'idle') || latest(it, 'frames', F, 'idle');
    if (!fr?.meta) return;
    stripSame = fr === src;
    const img = stripSame ? srcImg : await loadImg(fr.file).catch(() => null);
    if (!img) return;
    const n = fr.meta.n || 1, cells = [];
    for (let i = 0; i < n; i++) cells.push(keyed(img, ...sheetFrame(img, fr.meta, i))); // the file's own pixels (the editor's frames may be mirrored)
    const useBtn = h('button', { class: 'primary', onclick: () => useFrame(fr, cells[stripSel], stripSel) });
    const info = h('span', { class: 'small dim' });
    const mark = () => { useBtn.textContent = `ใช้เฟรม ${stripSel + 1} เป็นภาพนิ่ง`; info.textContent = stripSame ? 'ระบบใส่เงาให้ทุกเฟรมแล้ว คลิกเฟรมเพื่อเช็คและแก้เงาเฉพาะเฟรมนั้น' : 'เฟรมเหล่านี้มาจากวิดีโอท่าหายใจ'; stripBtns.forEach((b, j) => b.classList.toggle('on', j === stripSel)); };
    stripBtns = cells.map((c, i) => {
      const t = flipped(h('canvas', { width: c.width, height: c.height }), fr); t.getContext('2d').drawImage(c, 0, 0);
      return h('button', { class: 'fcell', title: stripSame ? `เฟรม ${i + 1} · คลิกเพื่อแก้เงาเฉพาะเฟรมนี้` : `เฟรม ${i + 1}`, 'aria-label': `เฟรม ${i + 1}`, onclick: () => { stripSel = i; if (stripSame) editFrame(i); mark(); } }, t, h('span', { class: 'n' }, String(i + 1)), h('span', { class: 'dot', 'aria-hidden': 'true' }));
    });
    if (stripSame) {
      allBtn = h('button', { class: 'fcell fall', title: 'แก้เงาทุกเฟรมพร้อมกัน (เล่นท่าหายใจ)', onclick: () => { editFrame(null); mark(); } }, h('b', {}, 'ทุก'), h('span', { class: 'small' }, 'เฟรม'));
      editInfo = h('span', { class: 'small editinfo' });
      clearBtn = h('button', { class: 'ghost', hidden: true, onclick: () => { if (editK == null) return; const k = editK; delete ov[k]; editK = null; s = base; commit(); editFrame(k); toast(`เฟรม ${k + 1} กลับไปใช้เงาแบบทุกเฟรมแล้ว`); } }, 'ล้างเงาเฟรมนี้');
    }
    left.append(h('div', { class: 'fstrip-wrap' }, h('div', { class: 'row' }, h('b', {}, `ทุกเฟรม (${n})`), info, h('span', { class: 'sp' }), useBtn),
      stripSame ? h('div', { class: 'row' }, editInfo, h('span', { class: 'sp' }), clearBtn) : '',
      h('div', { class: 'fstrip' }, allBtn || '', stripBtns)));
    mark(); stripOwn();
  }
  async function useFrame(fr, c, i) {
    if (!c) return;
    const m0 = mirrorOf(fr); // the new still keeps the facing it has on screen now
    try {
      const blob = await new Promise((ok) => c.toBlob(ok, 'image/png'));
      const q = new URLSearchParams({ item: it.id, slot: 'still', name: `${it.id}_frame${i + 1}.png`, form: String(fr.form || 1) });
      hub = await api('/api/upload?' + q, { method: 'POST', body: blob }); // newest upload = ★ used (owner A1)
      const nr = hub.items[it.id].rounds.at(-1);
      if (nr) { nr.note = `เฟรม ${i + 1} จากวิดีโอ ${fmtDate(fr.t)}`; if (m0) nr.flip = true; await save(); }
      toast(`ใช้เฟรม ${i + 1} เป็นภาพนิ่งแล้ว (ภาพนิ่งเดิมยังอยู่ในขั้นภาพนิ่ง)`);
    } catch (e) { toast('ทำไม่ได้: ' + e.message); }
  }
}

// ---------- icon: diamond crop for the shop / bench screens (set 246, owner B1) ----------
// Real pixels, no scaling: an N×N square of the picture the game uses (★ cut, else ★ still), pixels outside the diamond made
// transparent, no border (the game draws its own). Saved as an "icon" round (newest = ★ used); the crop is remembered in it.iconCrop (form 3: it.iconCrop3, set 267 A1).
// Owner set 255 (B1): "แต่งกรอบ" opens parts of the frame edge; whatever lies behind an opening (up to 25 % of the frame size out) shows
// over the frame. With openings the file is (n + 2m)² with the diamond inset by m (round.iconPad = m); "แก้พิกเซล" edits the icon after.
// owner set 255 A1: the gold frame line the game draws over an icon, left open at the round's gaps (iconOpen)
const ICON_GOLD = '#d6b25c';
function iconGeom(r, w) { const m = r.iconPad || 0; return { m, n: r.iconN || (w - 2 * m), open: Array.isArray(r.iconOpen) ? r.iconOpen : [] }; }
function iconEdgeP(n, t) { const C = [[n / 2, 0], [n, n / 2], [n / 2, n], [0, n / 2]], tt = ((t % 1) + 1) % 1, k = Math.floor(tt * 4), u = tt * 4 - k, a = C[k], b = C[(k + 1) % 4]; return [a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u]; }
function iconEdgeT(n, px, py) {
  const C = [[n / 2, 0], [n, n / 2], [n / 2, n], [0, n / 2]]; let best = null;
  for (let k = 0; k < 4; k++) { const [ax, ay] = C[k], [bx, by] = C[(k + 1) % 4], dx = bx - ax, dy = by - ay; const u = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy))); const d = (ax + dx * u - px) ** 2 + (ay + dy * u - py) ** 2; if (!best || d < best[0]) best = [d, (k + u) / 4]; }
  return best[1] % 1;
}
const iconInIv = (t, [a, b]) => (a <= b ? t >= a && t <= b : t >= a || t <= b);
function iconFrameLine(g, k, n, m, open, colour = ICON_GOLD) { // k = screen px per icon px
  g.save(); g.strokeStyle = colour; g.lineWidth = Math.max(1.5, k); const N = 400; let on = false;
  for (let i = 0; i <= N; i++) {
    const t = (i % N) / N, [px, py] = iconEdgeP(n, t), X = (m + px) * k, Y = (m + py) * k;
    if (!open.some((iv) => iconInIv(t, iv))) { if (!on) { g.beginPath(); g.moveTo(X, Y); on = true; } else g.lineTo(X, Y); } else if (on) { g.stroke(); on = false; }
  }
  if (on) g.stroke(); g.restore();
}
// owner set 256 (A1): frame gaps are painted like an eraser / pencil on the gold line instead of one drag = one gap.
// Gaps stay intervals [t0, t1] on the circle (t0 > t1 wraps); the helpers below merge / cut them exactly.
function ivPieces(open) { const p = []; for (const [a, b] of open) { if (a <= b) p.push([a, b]); else { p.push([a, 1]); p.push([0, b]); } } return p.sort((u, v) => u[0] - v[0]); }
function ivJoin(pieces) { // sorted linear pieces -> merged circle intervals
  const mg = []; for (const [a, b] of pieces) { if (b - a <= 1e-6) continue; const l = mg[mg.length - 1]; if (l && a <= l[1] + 1e-6) l[1] = Math.max(l[1], b); else mg.push([a, b]); }
  if (mg.length === 1 && mg[0][0] <= 1e-6 && mg[0][1] >= 1 - 1e-6) return [[0, 0.9999]]; // the whole frame open
  if (mg.length > 1 && mg[0][0] <= 1e-6 && mg[mg.length - 1][1] >= 1 - 1e-6) { const f = mg.shift(); mg[mg.length - 1][1] = f[1]; } // joins across the top corner
  return mg.map(([a, b]) => [a % 1, b >= 1 - 1e-6 ? 0.9999 : b]);
}
function ivAdd(open, iv) { return ivJoin(ivPieces([...open, iv])); }
function ivSub(open, iv) {
  const cut = ivPieces([iv]), out = [];
  for (const [a, b] of ivPieces(open)) { let segs = [[a, b]]; for (const [c, d] of cut) segs = segs.flatMap(([x, y]) => (d <= x || c >= y ? [[x, y]] : [[x, c], [d, y]].filter(([p, q]) => q - p > 1e-6))); out.push(...segs); }
  return ivJoin(out.sort((u, v) => u[0] - v[0]));
}
// Brush on a canvas: o = { tAt(e) -> t, n() -> frame size px, get() / set(open), active() -> bool, changed() }.
// Left button = the chosen tool, right button = the other one; Ctrl+Z / "ย้อน" undoes one stroke, Ctrl+Y / "ทำซ้ำ" redoes (set 256).
// Returns the tool row; row.clear() = "ปิดทุกช่อง" as an undoable step.
function gapBrush(cv, o) {
  let tool = 'erase', stroke = null; const undo = [], redo = [];
  const snap = () => o.get().map((v) => v.slice());
  const record = () => { undo.push(snap()); if (undo.length > 100) undo.shift(); redo.length = 0; };
  const shortIv = (ta, tb) => { const d = ((tb - ta + 1.5) % 1) - 0.5; return d >= 0 ? [ta, ta + d] : [tb, ta]; };
  function paint(ta, tb) { // brush = 1.5 frame px either side of the path, so a single click makes a 3 px gap
    const r = 1.5 / (2 * Math.SQRT2 * Math.max(4, o.n())), [a, b] = shortIv(ta, tb), iv = [((a - r) % 1 + 1) % 1, ((b + r) % 1 + 1) % 1];
    o.set((stroke.mode === 'erase' ? ivAdd : ivSub)(o.get(), b - a + 2 * r >= 1 ? [0, 0.9999] : iv)); o.changed();
  }
  cv.addEventListener('contextmenu', (e) => { if (o.active()) e.preventDefault(); });
  cv.addEventListener('pointerdown', (e) => {
    if (!o.active() || (e.button !== 0 && e.button !== 2)) return;
    e.preventDefault(); e.stopImmediatePropagation(); cv.focus?.();
    record();
    const t = o.tAt(e); stroke = { mode: (e.button === 2) === (tool === 'erase') ? 'draw' : 'erase', t }; cv.setPointerCapture(e.pointerId); paint(t, t); syncUi();
  });
  cv.addEventListener('pointermove', (e) => { if (!stroke) return; const t = o.tAt(e); paint(stroke.t, t); stroke.t = t; });
  const end = () => { stroke = null; }; cv.addEventListener('pointerup', end); cv.addEventListener('pointercancel', end);
  const back = () => { if (!undo.length) return; redo.push(snap()); o.set(undo.pop()); o.changed(); syncUi(); };
  const fwd = () => { if (!redo.length) return; undo.push(snap()); o.set(redo.pop()); o.changed(); syncUi(); };
  const onKey = (e) => { // whole dialog, not only the canvas (owner set 256: undo after clicking a button too)
    if (!cv.isConnected) { document.removeEventListener('keydown', onKey); return; }
    if (!o.active() || !(e.ctrlKey || e.metaKey) || e.target?.tagName === 'INPUT') return;
    const k = e.key.toLowerCase();
    if (k === 'z' && !e.shiftKey) { e.preventDefault(); back(); } else if (k === 'y' || (k === 'z' && e.shiftKey)) { e.preventDefault(); fwd(); }
  };
  document.addEventListener('keydown', onKey);
  const bE = h('button', { onclick: () => { tool = 'erase'; syncUi(); } }, '🧽 ลบเส้น');
  const bD = h('button', { onclick: () => { tool = 'draw'; syncUi(); } }, '✏️ วาดเส้น');
  const bU = h('button', { class: 'ghost', title: 'ย้อน 1 ครั้ง (Ctrl+Z)', onclick: back }, '↶ ย้อน');
  const bR = h('button', { class: 'ghost', title: 'ทำซ้ำ (Ctrl+Y)', onclick: fwd }, '↷ ทำซ้ำ');
  function syncUi() { for (const [b, k] of [[bE, 'erase'], [bD, 'draw']]) { b.classList.toggle('on', tool === k); b.setAttribute('aria-pressed', String(tool === k)); } bU.disabled = !undo.length; bR.disabled = !redo.length; }
  syncUi();
  const row = h('div', { class: 'row gap-tools' }, h('span', { class: 'seg' }, bE, bD), bU, bR);
  row.clear = () => { if (!o.get().length) return; record(); o.set([]); o.changed(); syncUi(); };
  return row;
}
// owner set 256: Ctrl + wheel over ANY part of the open dialog zooms the picture (over the stage: at the pointer), never the browser page.
// The listener lives until the dialog closes.
function dlgCtrlWheel(zoom, stageEl) {
  const dlg = $('dlg');
  const onWheel = (e) => { if (!(e.ctrlKey || e.metaKey)) return; e.preventDefault(); zoom(e, stageEl.contains(e.target)); };
  dlg.addEventListener('wheel', onWheel, { passive: false });
  dlg.addEventListener('close', () => dlg.removeEventListener('wheel', onWheel), { once: true });
}
const GAP_HINT = 'ทาไปตามขอบกรอบ (กดใกล้ขอบตรงไหนก็ได้) · 🧽 = เปิดช่อง ของหลังช่องโผล่ออกนอกกรอบ · ✏️ = ปิดคืนเฉพาะส่วนที่ทา · คลิกขวา = ใช้อีกอัน · Ctrl+Z = ย้อน · Ctrl+Y = ทำซ้ำ';
// owner set 255: open / close frame gaps on an icon that already exists (keeps its pixel edits); only the gaps change, the file stays
async function iconFrameEditor(it, r) {
  let img; try { img = await loadImg(r.file); } catch { toast('เปิดภาพไม่ได้'); return; }
  const w = img.naturalWidth, { m, n } = iconGeom(r, w);
  let open = iconGeom(r, w).open.map((a) => a.slice());
  const fitZ = Math.max(3, Math.min(12, Math.floor(Math.min(window.innerWidth * 0.6, window.innerHeight * 0.7) / w)));
  let z = fitZ; // owner set 256: zoom − / + / พอดีจอ, Ctrl + wheel at the pointer (same as the cropper)
  const cv = h('canvas', { class: 'icon-cv frame-mode', width: w * z, height: w * z, tabindex: 0, 'aria-label': 'ทาไปตามขอบกรอบ ลบเส้นเพื่อเปิดช่อง วาดเส้นเพื่อปิด' });
  if (r.flip) cv.classList.add('flipx');
  const info = h('span', { class: 'small dim' });
  function draw() {
    const g = cv.getContext('2d'); g.imageSmoothingEnabled = false; g.clearRect(0, 0, cv.width, cv.height);
    g.save(); g.fillStyle = 'rgba(64,58,48,0.9)'; g.beginPath(); const C = [0, 1, 2, 3].map((q) => iconEdgeP(n, q / 4)); C.forEach(([x, y], i) => (i ? g.lineTo : g.moveTo).call(g, (m + x) * z, (m + y) * z)); g.closePath(); g.fill(); g.restore();
    g.drawImage(img, 0, 0, w * z, w * z);
    iconFrameLine(g, z, n, m, open);
    const ivs = open;
    g.save(); g.strokeStyle = 'rgba(90,209,255,0.85)'; g.lineWidth = Math.max(2, z * 0.5); g.setLineDash([z, z]);
    for (const [a, b] of ivs) { const len = (b - a + 1) % 1, st = Math.max(2, Math.ceil(len * 160)); g.beginPath(); for (let i = 0; i <= st; i++) { const [x, y] = iconEdgeP(n, a + len * i / st); (i ? g.lineTo : g.moveTo).call(g, (m + x) * z, (m + y) * z); } g.stroke(); }
    g.restore();
    zTxt.textContent = `×${z}`; info.textContent = open.length ? `เปิด ${open.length} ช่อง (เส้นฟ้าประ = ช่องที่เปิด)` : 'ยังไม่มีช่องเปิด';
  }
  const tAt = (e) => { const rc = cv.getBoundingClientRect(); const fx = (r.flip ? rc.right - e.clientX : e.clientX - rc.left) / rc.width * w, fy = (e.clientY - rc.top) / rc.height * w; return iconEdgeT(n, fx - m, fy - m); };
  const tools = gapBrush(cv, { tAt, n: () => n, get: () => open, set: (v) => { open = v; }, active: () => true, changed: draw });
  const stageEl = h('div', { class: 'icon-stage' }, cv), zTxt = h('b', {});
  function zoomTo(nz, e) { // keeps the point under the pointer (or the middle of the view) in place
    nz = Math.max(1, Math.min(32, nz)); if (nz === z) return;
    const st = stageEl, rc = st.getBoundingClientRect();
    const ox = e ? e.clientX - rc.left : st.clientWidth / 2, oy = e ? e.clientY - rc.top : st.clientHeight / 2;
    const fx = (st.scrollLeft + ox) / z, fy = (st.scrollTop + oy) / z;
    z = nz; cv.width = cv.height = w * z; draw();
    st.scrollLeft = fx * z - ox; st.scrollTop = fy * z - oy;
  }
  // Ctrl + wheel anywhere in the dialog zooms the picture, never the browser page (owner set 256: it zoomed the whole page)
  dlgCtrlWheel((e, inStage) => zoomTo(z + (e.deltaY < 0 ? 1 : -1), inStage ? e : undefined), stageEl);
  const zoomRow = h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'ซูม'), h('span', { class: 'sp' }),
    h('button', { 'aria-label': 'ซูมออก', title: 'Ctrl + ล้อเมาส์ลง', onclick: () => zoomTo(z - 1) }, '−'), zTxt,
    h('button', { 'aria-label': 'ซูมเข้า', title: 'Ctrl + ล้อเมาส์ขึ้น', onclick: () => zoomTo(z + 1) }, '+'),
    h('button', { class: 'ghost', onclick: () => zoomTo(fitZ) }, 'พอดีจอ'));
  const dlg = $('dlg'); const close = () => { dlg.classList.remove('icon-dlg'); dlg.close(); };
  const saveB = h('button', { class: 'primary', onclick: async () => {
    const nr = hub.items[it.id].rounds.find((x) => x.id === r.id); if (!nr) { toast('ไม่พบไอคอนนี้แล้ว'); return; }
    nr.iconOpen = open.map((iv) => iv.map((v) => Math.round(v * 10000) / 10000)); nr.iconN = n; if (m) nr.iconPad = m;
    await save(); toast('บันทึกช่องกรอบแล้ว'); close(); render();
  } }, 'บันทึก');
  $('dlgBody').replaceChildren(
    h('div', { class: 'row' }, h('h3', { style: 'margin:0' }, `แต่งกรอบไอคอน · ${it.id}`), h('span', { class: 'small dim' }, 'ทาตามขอบ: 🧽 = เปิดช่อง · ✏️ = ปิด · ไฟล์ภาพไม่เปลี่ยน'), h('span', { class: 'sp' }), saveB, h('button', { onclick: close }, 'ปิด')),
    h('div', { class: 'icon-ed' }, stageEl,
      h('div', { class: 'icon-side' }, h('div', { class: 'row' }, info, h('span', { class: 'sp' }), h('button', { class: 'ghost', onclick: () => tools.clear() }, 'ปิดทุกช่อง')),
        zoomRow, tools, h('p', { class: 'small icon-hint' }, GAP_HINT),
        h('p', { class: 'small faint' }, 'เส้นทอง = ขอบที่เกมจะวาด (ไม่อยู่ในไฟล์) · ช่องใหม่ตรงที่ไฟล์ไม่มีพิกเซลยื่นออกไป จะแค่ไม่มีเส้น ถ้าอยากให้มีของโผล่ ใช้ "แก้พิกเซล" วาดเพิ่ม หรือ "ตัดกรอบใหม่"'),
        m ? null : h('p', { class: 'small faint' }, 'ไอคอนนี้ทำก่อนมีระบบเปิดกรอบ ไม่มีที่ว่างรอบกรอบ ส่วนที่ยื่นจะโผล่ไม่ได้'))));
  dlg.classList.add('icon-dlg'); dlg.addEventListener('close', () => dlg.classList.remove('icon-dlg'), { once: true });
  draw(); dlg.showModal();
}
function iconBox(it) {
  const icons = slotRounds(it, 'icon').filter((r) => !r.archived);
  const cur = icons.filter((r) => r.star).pop() || icons[icons.length - 1];
  const box = h('div', { class: 'iconbox' });
  const head = h('div', { class: 'row' }, h('b', {}, 'ไอคอน (กรอบข้าวหลามตัด)'), h('span', { class: 'small dim' }, 'ใช้ในหน้าร้านค้า / ม้านั่ง'), h('span', { class: 'sp' }),
    cur && isImage(cur.file) ? h('button', { title: 'เปิด/ปิดช่องของขอบกรอบบนไอคอนที่ใช้อยู่ (ภาพไม่เปลี่ยน)', onclick: () => iconFrameEditor(it, cur) }, 'แต่งกรอบ') : null,
    cur && isImage(cur.file) ? h('button', { title: 'แก้เม็ดพิกเซลของไอคอนที่ใช้อยู่ บันทึกเป็นไอคอนใหม่และใช้ทันที', onclick: () => pixelEditor(it, cur) }, 'แก้พิกเซล') : null,
    h('button', { class: cur ? '' : 'primary', onclick: () => iconEditor(it) }, cur ? 'ตัดกรอบใหม่' : 'ตัดกรอบไอคอน'));
  box.append(head);
  if (!icons.length) { box.append(h('p', { class: 'small faint' }, 'ยังไม่มีไอคอน กดปุ่มด้านบนแล้วเลือกส่วนที่จะอยู่ในกรอบ')); return box; }
  const row = h('div', { class: 'iconrow' });
  for (const r of icons.slice().reverse()) {
    const c = h('canvas', { class: 'iconthumb' + (r.star ? ' on' : '') });
    loadImg(r.file).then((img) => { const w = img.naturalWidth, k = 3, gm = iconGeom(r, w); c.width = w * k; c.height = img.naturalHeight * k; const g = c.getContext('2d'); g.imageSmoothingEnabled = false; g.drawImage(img, 0, 0, c.width, c.height); iconFrameLine(g, k, gm.n, gm.m, gm.open); }).catch(() => c.classList.add('broken'));
    const pick = h('button', { class: 'iconpick' + (r.star ? ' on' : ''), title: r.star ? 'ใช้อยู่' : 'คลิกเพื่อใช้ไอคอนนี้', 'aria-pressed': String(!!r.star),
      onclick: async () => { if (r.star) return; try { hub = await api(`/api/star?item=${encodeURIComponent(it.id)}&round=${encodeURIComponent(r.id)}&on=1`, { method: 'POST' }); render(); } catch (e) { toast(e.message); } } },
    flipped(c, r), h('span', { class: 'small' }, r.star ? '★ ใช้อยู่' : fmtDate(r.t)));
    // owner set 255: old icons can be deleted (the one in use cannot; same server delete as other rounds, library copies stay)
    const del = r.star ? null : h('button', { class: 'ghost danger icondel', title: 'ลบไอคอนนี้ถาวร', 'aria-label': `ลบไอคอน ${fmtDate(r.t)}`, onclick: async () => {
      if (!confirm(`ลบไอคอน ${fmtDate(r.t)} ถาวร?
ไฟล์ในคลังงานจะหายและกู้คืนไม่ได้ (สำเนาในคลังถาวร art/library ถ้ามี ยังอยู่)`)) return;
      try { hub = await api(`/api/delete?item=${encodeURIComponent(it.id)}&round=${encodeURIComponent(r.id)}`, { method: 'POST' }); toast('ลบแล้ว'); } catch (e) { toast('ลบไม่ได้: ' + e.message); }
      render();
    } }, 'ลบ');
    row.append(h('div', { class: 'iconcell' }, pick, del));
  }
  box.append(row);
  return box;
}
async function iconEditor(it) {
  const F = ui.form, CK = fk('iconCrop', F); // set 267 A1: each form crops its own picture and remembers its own frame
  const src = usedPic(it, F);
  if (!src || !isImage(src.file)) { toast('ต้องมีภาพนิ่งก่อน'); return; }
  let img; try { img = await loadImg(src.file); } catch { toast('เปิดภาพไม่ได้'); return; }
  const W = img.naturalWidth, H = img.naturalHeight;
  const pic = keyed(img); // green/magenta background removed, same as the game picture
  const prev = it[CK] && it[CK].round === src.id ? it[CK] : null;
  let n = prev ? prev.n : Math.max(8, Math.round(Math.min(W, H) * 0.7 / 2) * 2), x = prev ? prev.x : Math.round((W - n) / 2), y = prev ? prev.y : Math.round((H - n) / 3);
  const pad = 24; // picture px of room around the picture, so the frame can hang over an edge
  const fitZ = Math.max(2, Math.min(10, Math.floor(Math.min((window.innerWidth * 0.96 - 420) / (W + pad * 2), (window.innerHeight * 0.92 - 170) / (H + pad * 2)))));
  let z = fitZ; // owner set 255: zoom − / + / พอดี, Ctrl + wheel zooms at the pointer (plain wheel = frame size)
  const cv = h('canvas', { class: 'icon-cv', width: (W + pad * 2) * z, height: (H + pad * 2) * z, tabindex: 0, 'aria-label': 'ลากกรอบข้าวหลามตัดไปวางบนส่วนที่ต้องการ ล้อเมาส์หรือแถบเลื่อนเพื่อปรับขนาด ปุ่มลูกศรขยับทีละ 1 เม็ด' });
  const out = h('canvas', { class: 'icon-out' }), out1 = h('canvas', { class: 'icon-out1' });
  const sizeIn = h('input', { type: 'range', min: 8, max: Math.max(16, Math.min(256, Math.max(W, H) + 16)), step: 2, value: n, 'aria-label': 'ขนาดกรอบ', oninput: (e) => setN(Number(e.target.value)) });
  const sizeTxt = h('b', {});
  const inside = (i, j, N) => Math.abs(i + 0.5 - N / 2) + Math.abs(j + 0.5 - N / 2) <= N / 2;
  // frame openings (owner set 255): intervals [t0, t1] of the frame edge, t = 0..1 clockwise from the top corner (t0 > t1 = wraps past the top)
  let open = prev && Array.isArray(prev.open) ? prev.open.filter((a) => Array.isArray(a) && a.length === 2 && a.every((v) => Number.isFinite(v) && v >= 0 && v <= 1)).map((a) => a.slice()) : [];
  let frameMode = false;
  const margin = () => (open.length ? Math.max(1, Math.round(n / 4)) : 0); // reach out <= 25 % of the frame size (owner B1)
  const corner = (k) => [[n / 2, 0], [n, n / 2], [n / 2, n], [0, n / 2]][k % 4];
  function edgeT(px, py) { // nearest point of the frame edge (frame-square coords) -> t
    let best = null;
    for (let k = 0; k < 4; k++) {
      const [ax, ay] = corner(k), [bx, by] = corner(k + 1), dx = bx - ax, dy = by - ay;
      const u = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)));
      const d = (ax + dx * u - px) ** 2 + (ay + dy * u - py) ** 2;
      if (!best || d < best[0]) best = [d, (k + u) / 4];
    }
    return best[1] % 1;
  }
  const edgeP = (t) => { const tt = ((t % 1) + 1) % 1, k = Math.floor(tt * 4), u = tt * 4 - k, [ax, ay] = corner(k), [bx, by] = corner(k + 1); return [ax + (bx - ax) * u, ay + (by - ay) * u]; };
  const inIv = (t, [a, b]) => (a <= b ? t >= a && t <= b : t >= a || t <= b);
  const isOpen = (t) => open.some((iv) => inIv(t, iv));
  function result() { // real pixels; outside the diamond transparent unless behind a frame opening
    const m = margin(), S = n + 2 * m;
    const o = document.createElement('canvas'); o.width = S; o.height = S;
    const g = o.getContext('2d'); g.drawImage(pic, -(x - m), -(y - m));
    const d = g.getImageData(0, 0, S, S);
    for (let j = 0; j < S; j++) for (let i = 0; i < S; i++) {
      const li = i - m, lj = j - m;
      if (inside(li, lj, n) || (m && isOpen(edgeT(li + 0.5, lj + 0.5)))) continue;
      d.data[(j * S + i) * 4 + 3] = 0;
    }
    g.putImageData(d, 0, 0); return o;
  }
  function draw() {
    const g = cv.getContext('2d'); g.imageSmoothingEnabled = false;
    g.clearRect(0, 0, cv.width, cv.height);
    g.drawImage(pic, pad * z, pad * z, W * z, H * z);
    // dim everything outside the diamond
    const cx = (pad + x + n / 2) * z, cy = (pad + y + n / 2) * z, r = n / 2 * z;
    g.save(); g.fillStyle = 'rgba(10,12,16,0.62)'; g.beginPath(); g.rect(0, 0, cv.width, cv.height);
    g.moveTo(cx, cy - r); g.lineTo(cx - r, cy); g.lineTo(cx, cy + r); g.lineTo(cx + r, cy); g.closePath(); g.fill('evenodd');
    g.strokeStyle = '#ffd34d'; g.lineWidth = 2; g.beginPath(); g.moveTo(cx, cy - r); g.lineTo(cx + r, cy); g.lineTo(cx, cy + r); g.lineTo(cx - r, cy); g.closePath(); g.stroke();
    g.setLineDash([4, 4]); g.strokeStyle = 'rgba(255,211,77,0.45)'; g.strokeRect((pad + x) * z, (pad + y) * z, n * z, n * z); g.restore();
    const o = result(), m = margin(), S = n + 2 * m;
    if (m) { // what pokes out is shown undimmed, inside the dashed 25 % reach box
      g.drawImage(o, (pad + x - m) * z, (pad + y - m) * z, S * z, S * z);
      g.save(); g.setLineDash([3, 5]); g.strokeStyle = 'rgba(90,209,255,0.5)'; g.lineWidth = 1; g.strokeRect((pad + x - m) * z, (pad + y - m) * z, S * z, S * z); g.restore();
      g.save(); g.strokeStyle = '#ffd34d'; g.lineWidth = 2; g.beginPath(); g.moveTo(cx, cy - r); g.lineTo(cx + r, cy); g.lineTo(cx, cy + r); g.lineTo(cx - r, cy); g.closePath(); g.stroke(); g.restore(); // frame line back on top
    }
    const ivs = open;
    if (ivs.length) { // openings = thick cyan along the frame edge
      g.save(); g.strokeStyle = '#5ad1ff'; g.lineWidth = Math.max(3, z * 0.9); g.lineCap = 'round';
      for (const [a, b] of ivs) {
        const len = (b - a + 1) % 1, steps = Math.max(2, Math.ceil(len * 160));
        g.beginPath();
        for (let s2 = 0; s2 <= steps; s2++) { const [px, py] = edgeP(a + len * s2 / steps); const X = (pad + x + px) * z, Y = (pad + y + py) * z; if (s2) g.lineTo(X, Y); else g.moveTo(X, Y); }
        g.stroke();
      }
      g.restore();
    }
    for (const [c, k] of [[out, Math.max(1, Math.floor(200 / S))], [out1, 1]]) { c.width = S * k; c.height = S * k; const gg = c.getContext('2d'); gg.imageSmoothingEnabled = false; gg.drawImage(o, 0, 0, S * k, S * k); }
    { // owner set 255 A1: preview the frame line the game draws, left open at the gaps
      const k = out.width / S, gg = out.getContext('2d'); gg.save(); gg.strokeStyle = '#d6b25c'; gg.lineWidth = Math.max(2, k); gg.lineCap = 'butt';
      const N = 400; let on = false;
      for (let i = 0; i <= N; i++) {
        const t = (i % N) / N, [px, py] = edgeP(t), X = (m + px) * k, Y = (m + py) * k;
        if (!isOpen(t)) { if (!on) { gg.beginPath(); gg.moveTo(X, Y); on = true; } else gg.lineTo(X, Y); } else if (on) { gg.stroke(); on = false; }
      }
      if (on) gg.stroke(); gg.restore();
    }
    zTxt.textContent = `×${z}`;
    sizeTxt.textContent = m ? `${n}×${n} px · ไฟล์ ${S}×${S}` : `${n}×${n} px`; sizeIn.value = String(n);
    openTxt.textContent = open.length ? `เปิดกรอบ ${open.length} ช่อง · ยื่นได้ไม่เกิน ${m} เม็ด (25%)` : 'ยังไม่มีช่องเปิด';
    clearB.disabled = !open.length; frameSw.setAttribute('aria-checked', String(frameMode)); frameSw.classList.toggle('is-on', frameMode);
    cv.classList.toggle('frame-mode', frameMode); hintEl.hidden = !frameMode;
  }
  function setN(v) { const c = [x + n / 2, y + n / 2]; n = Math.max(8, Math.min(256, Math.round(v / 2) * 2)); x = Math.round(c[0] - n / 2); y = Math.round(c[1] - n / 2); clamp(); draw(); }
  function clamp() { x = Math.max(-n + 4, Math.min(W - 4, x)); y = Math.max(-n + 4, Math.min(H - 4, y)); }
  let drag = null;
  const mirI = mirrorOf(src); if (mirI) cv.classList.add('flipx'); // facing right like the game; crop numbers stay in file pixels
  const at = (e) => { const rc = cv.getBoundingClientRect(); return [(mirI ? rc.right - e.clientX : e.clientX - rc.left) / rc.width * cv.width / z - pad, (e.clientY - rc.top) / rc.height * cv.height / z - pad]; };
  const tAt = (e) => { const p = at(e); return edgeT(p[0] - x, p[1] - y); };
  const gapTools = gapBrush(cv, { tAt, n: () => n, get: () => open, set: (v) => { open = v; }, active: () => frameMode, changed: draw }); // owner set 256 A1
  cv.addEventListener('pointerdown', (e) => { if (frameMode) return; e.preventDefault(); cv.focus({ preventScroll: true }); const p = at(e); drag = { p, x0: x, y0: y }; if (!(p[0] >= x && p[0] <= x + n && p[1] >= y && p[1] <= y + n)) { x = Math.round(p[0] - n / 2); y = Math.round(p[1] - n / 2); clamp(); drag = { p, x0: x, y0: y }; draw(); } cv.setPointerCapture(e.pointerId); });
  cv.addEventListener('pointermove', (e) => { if (!drag || frameMode) return; const p = at(e); x = Math.round(drag.x0 + p[0] - drag.p[0]); y = Math.round(drag.y0 + p[1] - drag.p[1]); clamp(); draw(); });
  const end = () => { drag = null; };
  cv.addEventListener('pointerup', end); cv.addEventListener('pointercancel', end);
  cv.addEventListener('wheel', (e) => { if (e.ctrlKey || e.metaKey) return; e.preventDefault(); setN(n + (e.deltaY < 0 ? 2 : -2)); }, { passive: false }); // Ctrl + wheel = dlgCtrlWheel
  const stageEl = h('div', { class: 'icon-stage' }, cv), zTxt = h('b', {});
  dlgCtrlWheel((e, inStage) => zoomTo(z + (e.deltaY < 0 ? 1 : -1), inStage ? e : undefined), stageEl); // owner set 256: never the page zoom
  function zoomTo(nz, e) { // keeps the point under the pointer (or the middle of the view) in place
    nz = Math.max(1, Math.min(32, nz)); if (nz === z) return;
    const st = stageEl, rc = st.getBoundingClientRect();
    const ox = e ? e.clientX - rc.left : st.clientWidth / 2, oy = e ? e.clientY - rc.top : st.clientHeight / 2;
    const fx = (st.scrollLeft + ox) / z, fy = (st.scrollTop + oy) / z;
    z = nz; cv.width = (W + pad * 2) * z; cv.height = (H + pad * 2) * z; draw();
    st.scrollLeft = fx * z - ox; st.scrollTop = fy * z - oy;
  }
  const zoomRow = h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'ซูม'), h('span', { class: 'sp' }),
    h('button', { 'aria-label': 'ซูมออก', title: 'Ctrl + ล้อเมาส์ลง', onclick: () => zoomTo(z - 1) }, '−'), zTxt,
    h('button', { 'aria-label': 'ซูมเข้า', title: 'Ctrl + ล้อเมาส์ขึ้น', onclick: () => zoomTo(z + 1) }, '+'),
    h('button', { class: 'ghost', onclick: () => zoomTo(fitZ) }, 'พอดีจอ'));
  cv.addEventListener('keydown', (e) => {
    const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[e.key];
    if (d) { e.preventDefault(); const k = e.shiftKey ? 10 : 1; x += d[0] * k * (mirI ? -1 : 1); y += d[1] * k; clamp(); draw(); }
    else if (e.key === '+' || e.key === '=') { e.preventDefault(); setN(n + 2); } else if (e.key === '-') { e.preventDefault(); setN(n - 2); }
  });
  const dlg = $('dlg');
  const close = () => { dlg.classList.remove('icon-dlg'); dlg.close(); };
  async function saveIcon(thenEdit) {
    saveB.disabled = true; saveEdB.disabled = true;
    try {
      const m = margin(), S = n + 2 * m;
      const blob = await new Promise((ok) => result().toBlob(ok, 'image/png'));
      const q = new URLSearchParams({ item: it.id, slot: 'icon', name: `${it.id}_icon_${S}.png`, form: String(F) });
      hub = await api('/api/upload?' + q, { method: 'POST', body: blob }); // newest = ★ used
      const nit = hub.items[it.id], nr = nit.rounds.at(-1);
      nit[CK] = { round: src.id, x, y, n };
      if (open.length) { nit[CK].open = open.map((iv) => iv.map((v) => Math.round(v * 10000) / 10000)); nit[CK].m = m; }
      if (nr) {
        nr.note = `ไอคอน ${n}×${n} จาก${src.slot === 'cut' ? 'ภาพตัดพื้น' : 'ภาพนิ่ง'} ${fmtDate(src.t)}` + (m ? ` · เปิดกรอบ ${open.length} ช่อง ยื่นได้ ${m} เม็ด (ไฟล์ ${S}×${S})` : '');
        if (src.flip) nr.flip = true;
        if (m) { nr.iconPad = m; nr.iconOpen = nit[CK].open; nr.iconN = n; } // each icon keeps its own gaps, so the game knows where the frame line opens
      }
      await save(); toast('บันทึกไอคอนแล้ว ใช้อันนี้แล้ว'); close(); render();
      if (thenEdit && nr) pixelEditor(hub.items[it.id], nr);
    } catch (e) { toast('บันทึกไม่ได้: ' + e.message); saveB.disabled = false; saveEdB.disabled = false; }
  }
  const saveB = h('button', { class: 'primary', onclick: () => saveIcon(false) }, 'บันทึกและใช้เลย');
  const saveEdB = h('button', { title: 'บันทึกไอคอนนี้ แล้วเปิดตัวแก้พิกเซลเพื่อเก็บงานส่วนที่ยื่นออก', onclick: () => saveIcon(true) }, 'บันทึกแล้วแก้พิกเซลต่อ');
  const frameSw = h('button', { class: 'switch', role: 'switch', 'aria-checked': 'false', onclick: () => { frameMode = !frameMode; draw(); } }, h('span', { class: 'knob' }), 'แต่งกรอบ (เปิดช่องให้ยื่นออก)');
  const clearB = h('button', { class: 'ghost', onclick: () => gapTools.clear() }, 'ปิดทุกช่อง');
  const openTxt = h('span', { class: 'small dim' });
  const hintEl = h('div', {}, gapTools, h('p', { class: 'small icon-hint' }, GAP_HINT + ' · ปิดสวิตช์เพื่อกลับไปลากย้ายกรอบ'));
  $('dlgBody').replaceChildren(
    h('div', { class: 'row' }, h('h3', { style: 'margin:0' }, `ตัดกรอบไอคอน · ${it.id}`), h('span', { class: 'small dim' }, 'ลากกรอบไปวางบนส่วนที่อยากให้อยู่ในไอคอน · ล้อเมาส์ = ขนาด · Ctrl + ล้อเมาส์ = ซูม · ลูกศร = ขยับทีละ 1 เม็ด'), h('span', { class: 'sp' }), saveEdB, saveB, h('button', { onclick: close }, 'ปิด')),
    h('div', { class: 'icon-ed' },
      stageEl,
      h('div', { class: 'icon-side' },
        zoomRow,
        h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'ขนาดกรอบ'), h('span', { class: 'sp' }), sizeTxt), sizeIn,
        h('div', { class: 'icon-frame' }, frameSw, h('div', { class: 'row' }, openTxt, h('span', { class: 'sp' }), clearB), hintEl),
        h('div', { class: 'lbl' }, 'ผลลัพธ์ (ขยายให้ดู · เส้นทอง = ขอบที่เกมจะวาด ไม่อยู่ในไฟล์)'), h('div', { class: 'icon-prev' }, flipped(out, src)),
        h('div', { class: 'lbl' }, 'ขนาดจริง'), h('div', { class: 'icon-prev small' }, flipped(out1, src)),
        h('p', { class: 'small faint' }, 'พิกเซลจริงไม่ย่อไม่ขยาย · นอกกรอบโปร่งใส (ยกเว้นหลังช่องที่เปิด) · ไม่มีขอบ (ให้เกมวาดเอง) · หันข้างตามสวิตช์กลับข้างของภาพ'))));
  dlg.classList.add('icon-dlg'); dlg.addEventListener('close', () => dlg.classList.remove('icon-dlg'), { once: true });
  draw(); dlg.showModal(); cv.focus({ preventScroll: true });
}

// ---------- pixel editor (set 246, owner spec) ----------
// Small pictures only (≤ 256 px). Left click = paint, right click = erase (owner swapped it), hold + drag = keep painting/erasing along the path.
// Hold Space = colour picker: the colour under the pointer is picked as you point (no click); let go of Space = back to normal. Saved as a NEW round
// (the original stays) and starred = used right away (owner); the old round can be starred back from the list.
const PXED_MAX = 256;
// copied pixels (owner set 248): kept between editors, so a piece of one picture can be pasted into another
let pxClip = null;
async function pixelEditor(it, r, opt = {}) {
  let img;
  try { img = await loadImg(r.file); } catch { toast('เปิดภาพไม่ได้'); return; }
  // owner set 257 C1: a frames sheet is edited one frame at a time (opt.frame); saving writes that frame back into a copy of the whole sheet
  let fr = r.slot === 'frames' && r.meta && Number.isInteger(opt.frame) ? sheetFrame(img, r.meta, opt.frame) : null;
  // owner set 262 (A1 B1 C1): switch frames inside the editor - every frame keeps its own edits, layers and undo (fdocs[i] = that frame's
  // main doc), one save writes every changed frame into one new frames round; a small player loops all frames with the edits; onion skin
  const nFr = fr ? (r.meta.n || r.meta.cols * r.meta.rows) : 0, fdocs = fr ? new Array(nFr).fill(null) : null, origF = [];
  let fi = fr ? opt.frame % nFr : 0, onion = false, playOn = true, playT = 0, playStep = 0, bigK = -1, bigT = 0, bigStep = 0; // bigK >= 0 = playing on the big canvas (owner set 262)
  let W = fr ? fr[2] : img.naturalWidth, H = fr ? fr[3] : img.naturalHeight; // let: the copied-piece tab swaps in its own size (owner set 248 round 5)
  if (W > PXED_MAX || H > PXED_MAX) { toast(`ภาพนี้ ${W}×${H} ใหญ่เกินไปสำหรับตัวแก้บนเว็บ (สูงสุด ${PXED_MAX} px) ใช้ Pixelorama แทน`); return; }
  const src = document.createElement('canvas'); src.width = W; src.height = H;
  const sg = src.getContext('2d', { willReadFrequently: true }); if (fr) sg.drawImage(img, fr[0], fr[1], W, H, 0, 0, W, H); else sg.drawImage(img, 0, 0);
  let data = sg.getImageData(0, 0, W, H);
  let undoS = [], redoS = [];
  let colour = [0, 0, 0, 255], tool = 'pen', grid = true, picking = false, dirty = false, stroke = null, hover = null, lastDown = 0;
  // selection (owner set 248 A1: rectangle + freehand lasso, Shift adds) and a floating piece (paste / dragged-out copy) that is placed with Enter
  let sel = null, selEdges = null, rectD = null, lassoD = null, float = null, fdrag = null, dotD = null; // set 360 B1 G1: + เลือกตามสี (wand) / เลือกทีละเม็ด (dot)
  // set 312 ทำตามขั้น: open program proposal (blinking on the stage)
  let prop = null, propOn = true, propT = 0;
  // set 357 (owner A1 B1 C1 D1 + 357 B1 C1 D1 E1): spotlight = the clicked colour of สีในภาพ; replace bar swaps it. 357b A1: the picture keeps its real colours, every pixel of that colour gets a square frame blinking yellow / black · 357c: plain black frame, no blink (owner)
  let spot = null, spotT = 0;
  // owner set 248 round 5 (A1 + B1): every copy opens a 2nd tab with just the copied piece; edit it there, then it floats onto the real picture
  const docs = { main: {}, piece: null }; let cur = 'main';
  // set 374 (owner B1 G1): ตัดชิ้น uses these paint tools too — homeK = the picture doc (main, or cf = เฉพาะเฟรมนี้), snapN = main-picture undo steps,
  // cutPen = the last step was a pencil stroke, cutPlace = pixels a placed piece put down [colour, part or -1 = chosen part]
  let homeK = 'main', snapN = 0, cutPen = false; const cutPlace = new Map();
  // owner set 253 (B: keep layers until saved · C1): every placed piece becomes its own layer on the real picture; tools edit the chosen layer;
  // saving merges the visible layers into one picture. `data` is always the chosen layer's pixels (main tab) or the piece (piece tab).
  let layers = [{ name: 'ภาพหลัก', data, vis: true }], act = 0, lyrN = 0;
  const cloneI = (d) => new ImageData(new Uint8ClampedArray(d.data), d.width, d.height);
  function composeL(Ls, vis = true) { // a pixel of a higher layer replaces what is under it (same rule as placing a piece)
    const o = new ImageData(Ls[0].data.width, Ls[0].data.height), d = o.data;
    for (const l of Ls) { if (vis && !l.vis) continue; const s0 = l.data.data; for (let i = 0; i < s0.length; i += 4) if (s0[i + 3]) { d[i] = s0[i]; d[i + 1] = s0[i + 1]; d[i + 2] = s0[i + 2]; d[i + 3] = s0[i + 3]; } }
    return o;
  }
  const compose = () => (layers ? composeL(layers) : data);
  let swapBtn = false; try { swapBtn = localStorage.getItem('pxedSwap2') === '1'; } catch { /* storage off */ }
  const skW0 = () => { try { return it.kind === 'character' && window.innerWidth > 900 && localStorage.getItem('pxedSketch') !== '0' ? 240 : 0; } catch { return 0; } }; // set 313 H1: room for the sketch box
  const fitZ = (mx = 16) => Math.max(2, Math.min(mx, Math.floor(Math.min((window.innerWidth * 0.96 - (window.innerWidth >= 1500 ? 720 : window.innerWidth > 1100 ? 690 : 360) - skW0()) / W, (window.innerHeight * 0.92 - 150) / H)))); // minus the side menu (one column since set 315) + ทำตามขั้น columns
  let z = fitZ();
  const cv = h('canvas', { class: 'pxed-cv', tabindex: 0, 'aria-label': 'ตัวแก้พิกเซล คลิกซ้ายใส่สี คลิกขวาลบ กด Space ค้างแล้วคลิกเพื่อดูดสี' });
  const hex = (c) => '#' + c.slice(0, 3).map((v) => v.toString(16).padStart(2, '0')).join('');
  const curSw = h('span', { class: 'pxed-cur' }), curTxt = h('span', { class: 'small dim' });
  const colIn = h('input', { type: 'color', 'aria-label': 'เลือกสีเอง', oninput: (e) => { const v = e.target.value; setColour([parseInt(v.slice(1, 3), 16), parseInt(v.slice(3, 5), 16), parseInt(v.slice(5, 7), 16), 255]); } });
  const pal = h('div', { class: 'pxed-pal', role: 'group', 'aria-label': 'สีในภาพ' });
  // owner set 262 (A1 B1 C1): own colours per creature (items[ID].palette = ['#rrggbb', …], saved in hub.json right away);
  // "+ เพิ่มสี" = colour picker or typed code, click = use, right click = remove
  const myPal = h('div', { class: 'pxed-pal pxed-mypal', role: 'group', 'aria-label': 'สีที่เพิ่มเอง' });
  const HEX_RE = /^#?([0-9a-f]{6}|[0-9a-f]{3})$/i;
  const normHex = (v) => { const m = HEX_RE.exec(String(v).trim()); if (!m) return null; const x = m[1].length === 3 ? [...m[1]].map((ch) => ch + ch).join('') : m[1]; return '#' + x.toLowerCase(); };
  const hexRGBA = (v) => [parseInt(v.slice(1, 3), 16), parseInt(v.slice(3, 5), 16), parseInt(v.slice(5, 7), 16), 255];
  function myPalette() {
    const list = Array.isArray(it.palette) ? it.palette : [];
    myPal.replaceChildren(...list.map((v) => h('button', { class: 'pxed-sw', title: v + ' · คลิกขวา = ลบออกจากแถว', 'aria-label': 'สีที่เพิ่ม ' + v, style: `--sw:${v}`,
      onclick: () => setColour(hexRGBA(v)), oncontextmenu: (e) => { e.preventDefault(); if (spot) { setColour(hexRGBA(v)); return; } it.palette = list.filter((x) => x !== v); if (!it.palette.length) delete it.palette; saveSoon(); myPalette(); } })));
    if (!list.length) myPal.append(h('span', { class: 'small faint pxed-mypal-empty' }, 'ยังไม่มี · กด + เพิ่มสี'));
  }
  const addCol = h('input', { type: 'color', 'aria-label': 'สีที่จะเพิ่ม', oninput: (e) => { addTxt.value = e.target.value; } });
  const addTxt = h('input', { type: 'text', class: 'pxed-hex', maxlength: 7, placeholder: '#ff8800', 'aria-label': 'รหัสสี', spellcheck: 'false',
    oninput: (e) => { const v = normHex(e.target.value); e.target.classList.toggle('bad', !!e.target.value && !v); if (v) addCol.value = v; },
    onkeydown: (e) => { if (e.key === 'Enter') { e.preventDefault(); addMine(); } } });
  function addMine() {
    const v = normHex(addTxt.value || addCol.value); if (!v) { addTxt.classList.add('bad'); addTxt.focus(); return; }
    const list = Array.isArray(it.palette) ? it.palette : [];
    if (!list.includes(v)) { if (list.length >= 64) { toast('เพิ่มได้สูงสุด 64 สี'); return; } it.palette = [...list, v]; saveSoon(); }
    setColour(hexRGBA(v)); myPalette(); addBox.hidden = true;
  }
  const addBox = h('div', { class: 'row nowrap pxed-addbox', hidden: true }, addCol, addTxt, h('button', { class: 'primary', onclick: () => addMine() }, 'เพิ่ม'));
  const addBtn = h('button', { class: 'pxed-addbtn', title: 'เพิ่มสีของคุณเข้าแถว (เก็บไว้กับตัวนี้ ใช้ได้ทุกภาพของตัวนี้)', onclick: () => {
    addBox.hidden = !addBox.hidden; if (!addBox.hidden) { addCol.value = hex(colour); addTxt.value = hex(colour); addTxt.classList.remove('bad'); addTxt.select(); addTxt.focus(); } } }, '+ เพิ่มสี');
  const modeEl = h('div', { class: 'pxed-mode' }), posEl = h('span', { class: 'small dim pxed-pos' }); // set 376: pxed-pos = fixed width (the switch after it stays put)
  let brushN = 1; // set 374 D1: หัวแปรง 1–3 for ดินสอ / ยางลบ on both pages (+ ระบายใส่ชิ้น in ตัดชิ้น)
  const brushRow = h('div', { class: 'row nowrap pxed-brushrow', title: 'ขนาดหัวแปรง ใช้กับดินสอ ยางลบ (และระบายใส่ชิ้นในหน้าตัดชิ้น)' }, h('span', { class: 'lbl' }, 'หัวแปรง'), h('span', { class: 'seg' }, [1, 2, 3].map((n) => h('button', { 'data-n': n, onclick: () => { brushN = n; syncUi(); } }, String(n)))));
  const zEl = h('b', { class: 'pxed-zlbl' }); // set 376: fixed width (×9 → ×12 never moves the buttons after it)
  const undoB = h('button', { title: 'Ctrl+Z', onclick: () => undo() }, 'ย้อน'), redoB = h('button', { title: 'Ctrl+Y', onclick: () => redo() }, 'ทำซ้ำ');
  // plain backdrops that stand out against the sprite (owner: black, white, bright green, bright pink)
  const PXBG = [['checker', 'ตาราง', ''], ['black', 'ดำ', '#000000'], ['white', 'ขาว', '#ffffff'], ['green', 'เขียว', '#00ff00'], ['pink', 'ชมพู', '#ff00ff']];
  let bgK = 'checker'; try { bgK = localStorage.getItem('pxedBg') || 'checker'; } catch { /* storage off */ }
  const ov = h('canvas', { class: 'pxed-ov', 'aria-hidden': 'true' }); // set 348 C1 (F11): proposal marks live here, outside the ขาวดำ filter
  const stageEl = h('div', { class: 'pxed-stage' }, h('div', { class: 'pxed-cvwrap' }, cv, ov));
  const bgSeg = h('span', { class: 'seg' }, PXBG.map(([k, l, c]) => h('button', { 'data-k': k, onclick: () => { bgK = k; try { localStorage.setItem('pxedBg', k); } catch { /* storage off */ } syncUi(); paint(); } }, c ? [h('i', { class: 'pxed-dot', style: `--sw:${c}` }), l] : l)));
  const swapSw = h('button', { class: 'switch', role: 'switch', title: 'สำหรับเมาส์/ทัชแพดที่คลิกขวาไม่สะดวก', onclick: () => { swapBtn = !swapBtn; try { localStorage.setItem('pxedSwap2', swapBtn ? '1' : '0'); } catch { /* storage off */ } syncUi(); } }, h('span', { class: 'knob' }), 'สลับปุ่ม: คลิกขวา = ใส่สี');
  const toolSeg = h('span', { class: 'seg' }, [['pen', 'ดินสอ'], ['erase', 'ยางลบ'], ['fill', 'ถังเท'], ['rect', 'เลือก ▭'], ['lasso', 'เลือกวาดเอง'], ['wand', 'เลือกตามสี'], ['dot', 'เลือกทีละเม็ด'], ['move', 'ย้ายส่วน']].map(([k, l]) => h('button', { 'data-k': k, onclick: () => (cutOn ? CUT.rail(k) : setTool(k)) }, l)));
  // set 364 cut-out mode (ตัดชิ้น · ขยับ) = same dialog, own canvas + panels; engine = CUT below
  let cutOn = false;
  // set 380 (owner A1 B1 C2 D1): on a frames sheet ตัดชิ้น takes the WHOLE sheet (each frame = its own picture, always 8 frames: more = the
  // first 8, fewer = the last one repeated) — switch "ทั้งแผ่น" off = the old way (the frame on screen only); remembered in this browser
  let cutSheet = true; try { cutSheet = localStorage.getItem('pxedCutSheet') !== '0'; } catch { /* storage off */ }
  const CUT_SHEET_N = 8;
  const cutSheetSw = h('button', { class: 'switch pxed-cutsheet', role: 'switch', hidden: !fr, title: 'เปิด = ตัดชิ้นทั้งแผ่น (ทุกเฟรมเป็นภาพของตัวเอง ได้ 8 เฟรม) · ปิด = ตัดจากเฟรมที่เปิดอยู่เฟรมเดียว', onclick: () => { if (cutOn) return; cutSheet = !cutSheet; try { localStorage.setItem('pxedCutSheet', cutSheet ? '1' : '0'); } catch { /* storage off */ } cutSheetShow(); } }, h('span', { class: 'knob' }), 'ทั้งแผ่น');
  function cutSheetShow() { cutSheetSw.classList.toggle('is-on', cutSheet); cutSheetSw.setAttribute('aria-checked', String(cutSheet)); cutSheetSw.disabled = cutOn; }
  cutSheetShow();
  function cutOpen() {
    if (!(fr && cutSheet)) { CUT.open(compose(), { key: 'pxedCut:' + it.id + ':' + r.id + ':' + (fr ? fi : 's'), name: it.id + '-f' + (r.form || 1) + (fr ? '-fr' + (fi + 1) : ''), file: r.file, frame: fr ? fi : null, mx: mirX, side: mirX ? 1 : 0 }); return; }
    goFrame(0); stash(); fdocs[0] = docs.main; // frame 1 of the sheet = the picture the paint tools work on (as before)
    const fk = (k) => (k === 0 ? compose() : fdocs[k] ? (fdocs[k].layers ? composeL(fdocs[k].layers) : fdocs[k].data) : origFrame(k)); // frames as on screen (unsaved edits too)
    const sheet = Array.from({ length: CUT_SHEET_N }, (_, k) => fk(Math.min(k, nFr - 1)));
    CUT.open(sheet[0], { key: 'pxedCut:' + it.id + ':' + r.id + ':sheet', name: it.id + '-f' + (r.form || 1) + '-sheet', file: r.file, frame: 0, mx: mirX, side: mirX ? 1 : 0, sheet, sheetN: nFr, ms: r.meta.ms, pp: !!r.meta.pingpong });
  }
  // set 399 (owner A1): cut work of this picture that is not in a frames round yet → where it was cut ('s' = still · 'sheet' · frame number), null = none.
  // Saving makes a new round and the cut work stays with the old one, so it looked lost (HL-2, 16 Dec).
  function cutPending() {
    const ks = fr ? [...new Set([cutSheet ? 'sheet' : fi, 'sheet', fi, ...fdocs.keys()])] : ['s'];
    return ks.find((k) => { try { return CUT.unbaked(JSON.parse(localStorage.getItem('pxedCut:' + it.id + ':' + r.id + ':' + k) || 'null')); } catch { return false; } }) ?? null;
  }
  async function saveAsk() {
    if (cutOn) CUT.flush();
    const k = cutPending();
    if (k === null) return saveEdit();
    const a = await askDlg('งานตัดชิ้นยังไม่ได้บันทึกเป็นเฟรม', ['"บันทึกเฉพาะภาพ" จะบันทึกแค่ภาพที่วาด', 'งานตัดชิ้นจะค้างอยู่กับภาพเดิม ต้องเปิดภาพเดิมในรายการเพื่อทำต่อ'],
      [['both', 'บันทึกทั้งภาพและเฟรม', 'primary'], ['pic', 'บันทึกเฉพาะภาพ', ''], ['', 'ยกเลิก', 'ghost']]);
    if (a) return saveEdit(a === 'both' ? k : null);
  }
  const cutModeB = h('button', { class: 'pxed-cutb', 'aria-pressed': 'false', title: 'แยกภาพเป็นชิ้น (หัว ตัว ขา หาง) แล้วขยับทีละเฟรม', onclick: () => { if (!cutOn) { if (cur === 'piece') switchTo('main'); commitFloat(); setSel(null); cutOpen(); } else CUT.leave(); cutOn = !cutOn; cutModeB.setAttribute('aria-pressed', String(cutOn)); pxRoot.classList.toggle('cut', cutOn); cutModeB.textContent = cutOn ? '← กลับไปวาด' : 'ตัดชิ้น · ขยับ'; if (!cutOn) CUT.stop(); cutSheetShow(); palette(); syncUi(); requestAnimationFrame(fitNow); } }, 'ตัดชิ้น · ขยับ');
  const gridSw = h('button', { class: 'switch', role: 'switch', onclick: () => { grid = !grid; syncUi(); paint(); } }, h('span', { class: 'knob' }), 'เส้นตาราง');
  const greySw = h('button', { class: 'switch grey-sw' + (greyOn ? ' is-on' : ''), role: 'switch', 'aria-checked': String(greyOn), title: 'ดูภาพและช่องสีเป็นขาวดำ (ระบายยังใช้สีจริง)', onclick: toggleGrey }, h('span', { class: 'knob' }), 'ขาวดำ');
  const saveB = h('button', { class: 'primary', onclick: () => saveAsk() }, 'บันทึกและใช้เลย');
  const copyB = h('button', { title: 'Ctrl+C', onclick: () => copySel() }, 'คัดลอก'), cutB = h('button', { title: 'Ctrl+X', onclick: () => cutSel() }, 'ตัด');
  const pasteB = h('button', { title: 'Ctrl+V', onclick: () => paste() }, 'วาง'), delB = h('button', { title: 'Delete', onclick: () => delSel() }, 'ลบที่เลือก');
  const noneB = h('button', { class: 'ghost', title: 'Esc', onclick: () => { setSel(null); paint(); } }, 'ยกเลิกเลือก');
  const placeB = h('button', { class: 'primary', title: 'Enter', onclick: () => commitFloat() }, 'วางลง'), dropB = h('button', { class: 'ghost', title: 'Esc', onclick: () => cancelFloat() }, 'ยกเลิก');
  const flipHB = h('button', { onclick: () => flipFloat(true) }, 'กลับซ้าย-ขวา'), flipVB = h('button', { onclick: () => flipFloat(false) }, 'กลับบน-ล่าง');
  const floatRow = h('div', { class: 'row pxed-float' }, placeB, dropB, flipHB, flipVB);
  // set 364 (owner A1 B1 C1 D1): tool ย้ายส่วน — the selected part leaves its layer and becomes its own layer above / below it; the hole it
  // leaves is filled with the piece's edge colours stretched along the move (switch, on by default; off = clear hole to paint by hand)
  let mvBelow = false, mvTrail = true;
  try { mvBelow = localStorage.getItem('pxedMvZ') === 'below'; mvTrail = localStorage.getItem('pxedMvTrail') !== '0'; } catch { /* storage off */ }
  const mvZSeg = h('span', { class: 'seg' }, [['above', 'บนภาพหลัก'], ['below', 'ใต้ภาพหลัก']].map(([k, l]) => h('button', { 'data-k': k, title: 'ภาพหลัก = เลเยอร์ที่ยกชิ้นนี้ออกมา', onclick: () => { mvBelow = k === 'below'; try { localStorage.setItem('pxedMvZ', k); } catch { /* storage off */ } syncUi(); paint(); } }, l)));
  const mvTrailSw = h('button', { class: 'switch', role: 'switch', title: 'ช่องที่ว่างลงเพราะย้าย เติมด้วยสีขอบของชิ้นยืดตามทางที่ขยับ · ปิด = ปล่อยช่องใสไว้ระบายเอง', onclick: () => { mvTrail = !mvTrail; try { localStorage.setItem('pxedMvTrail', mvTrail ? '1' : '0'); } catch { /* storage off */ } syncUi(); paint(); } }, h('span', { class: 'knob' }), 'ทิ้งสีตามทางที่ย้าย');
  const moveRow = h('div', { class: 'row pxed-moverow' }, h('span', { class: 'small dim' }, 'ชิ้นที่ย้ายอยู่'), mvZSeg, mvTrailSw);
  const closeB = h('button', { onclick: () => close() }, 'ปิด');
  const mainTab = h('button', { 'data-k': 'main', onclick: () => switchTo(homeK) }, 'ภาพจริง'), pieceTab = h('button', { 'data-k': 'piece', onclick: () => switchTo('piece') }, 'ชิ้นที่ก๊อป');
  const tabSeg = h('span', { class: 'seg pxed-tabs', role: 'tablist' }, mainTab, pieceTab);
  const sendB = h('button', { class: 'primary', title: 'Enter', onclick: () => sendPiece() }, 'เอาไปวางบนภาพจริง');
  // owner set 248 round 5: turn the piece. Every angle is drawn from the piece as it was when turning started (no blur build-up); 90° steps are exact
  let rot = null; // { base: ImageData, deg } while turning; any other edit ends it
  const rotIn = h('input', { type: 'range', min: -180, max: 180, step: 1, value: 0, 'aria-label': 'หมุนองศา', oninput: (e) => rotateTo(+e.target.value) });
  const rotNum = h('input', { type: 'number', min: -180, max: 180, step: 1, value: 0, class: 'pxed-rotnum', 'aria-label': 'องศา', onchange: (e) => rotateTo(Math.max(-180, Math.min(180, Math.round(+e.target.value || 0)))) });
  const rotL = h('button', { title: 'หมุนทวนเข็ม 90°', onclick: () => rotateTo((rot ? rot.deg : 0) - 90) }, '⟲ 90°'), rotR = h('button', { title: 'หมุนตามเข็ม 90°', onclick: () => rotateTo((rot ? rot.deg : 0) + 90) }, '⟳ 90°');
  const rotRow = h('div', { class: 'row pxed-rot' }, h('span', { class: 'lbl' }, 'หมุน'), rotL, rotR, rotIn, rotNum, h('span', { class: 'small dim' }, '°'));
  const pieceBar = h('div', { class: 'pxed-piecebar' }, h('strong', {}, 'หน้าชิ้นที่ก๊อป'), h('span', { class: 'small dim' }, 'แก้ชิ้นนี้ก่อนได้ทุกเครื่องมือ หมุนได้ ภาพจริงยังไม่เปลี่ยน · Enter = เอาไปลอยบนภาพจริงที่จุดเดิม แล้วลาก/ขยับก่อนวาง · Esc = กลับภาพจริง (ไม่วาง)'), rotRow, sendB);
  // layers panel + edit menu (owner set 253)
  const lyrList = h('div', { class: 'pxed-lyrs', role: 'group', 'aria-label': 'เลเยอร์' });
  const lyrUp = h('button', { title: 'เลื่อนเลเยอร์ขึ้น', onclick: () => layerOp('up') }, 'ขึ้น'), lyrDown = h('button', { title: 'เลื่อนเลเยอร์ลง', onclick: () => layerOp('down') }, 'ลง');
  const lyrMerge = h('button', { title: 'รวมเลเยอร์นี้ลงกับชั้นล่าง', onclick: () => layerOp('merge') }, 'รวมลงล่าง'), lyrDel = h('button', { title: 'ลบเลเยอร์นี้', onclick: () => layerOp('del') }, 'ลบ');
  const lyrBox = h('div', { class: 'pxed-lyrbox' }, h('div', { class: 'lbl' }, 'เลเยอร์'), lyrList, h('div', { class: 'row pxed-lyrrow' }, lyrUp, lyrDown, lyrMerge, lyrDel),
    h('span', { class: 'small dim' }, 'เครื่องมือแก้เฉพาะเลเยอร์ที่เลือก · ตอนบันทึก เลเยอร์ที่ซ่อนจะไม่ติดไปด้วย'));
  let editOn = false; try { editOn = localStorage.getItem('pxedEdit') === '1'; } catch { /* storage off */ }
  const editSw = h('button', { class: 'switch', role: 'switch', onclick: () => { editOn = !editOn; try { localStorage.setItem('pxedEdit', editOn ? '1' : '0'); } catch { /* storage off */ } syncUi(); } }, h('span', { class: 'knob' }), 'เมนูแก้ไข (ย้าย หมุน กลับด้าน)');
  const mRotIn = h('input', { type: 'range', min: -180, max: 180, step: 1, value: 0, 'aria-label': 'หมุนองศา', oninput: (e) => rotF(+e.target.value) });
  const mRotNum = h('input', { type: 'number', min: -180, max: 180, step: 1, value: 0, class: 'pxed-rotnum', 'aria-label': 'องศา', onchange: (e) => rotF(Math.max(-180, Math.min(180, Math.round(+e.target.value || 0)))) });
  const mDeg = () => (float && float.deg) || 0;
  const editBox = h('div', { class: 'pxed-editbox' },
    h('span', { class: 'small dim' }, 'ใช้กับส่วนที่เลือก ถ้าไม่ได้เลือกใช้กับทั้งเลเยอร์'),
    h('div', { class: 'row pxed-editrow' }, h('button', { title: 'ยกขึ้นมาลากย้าย (ลูกศร = ทีละเม็ด)', onclick: () => lift() }, 'ย้าย'), h('button', { onclick: () => flipM(true) }, 'กลับซ้าย-ขวา'), h('button', { onclick: () => flipM(false) }, 'กลับบน-ล่าง')),
    h('div', { class: 'row pxed-mrot' }, h('span', { class: 'lbl' }, 'หมุน'), h('button', { title: 'หมุนทวนเข็ม 90°', onclick: () => rotF(mDeg() - 90) }, '⟲ 90°'), h('button', { title: 'หมุนตามเข็ม 90°', onclick: () => rotF(mDeg() + 90) }, '⟳ 90°'), mRotNum, h('span', { class: 'small dim' }, '°')), mRotIn);
  // RotSprite (owner set 253 A1): for angles that are not a 90° step, the piece is first blown up 8× with Scale2x three times (keeps edges
  // smooth, adds no new colours), turned there, then read back one sample per pixel → far fewer broken / doubled pixels. 90° steps stay exact.
  const up8Cache = new WeakMap();
  function scale2x(u, w, hh) { // EPX on packed RGBA; neighbours at the border repeat the edge pixel
    const o = new Uint32Array(w * hh * 4), w2 = w * 2;
    for (let y = 0; y < hh; y++) for (let x = 0; x < w; x++) {
      const P = u[y * w + x], A = u[(y > 0 ? y - 1 : y) * w + x], D = u[(y < hh - 1 ? y + 1 : y) * w + x], C = u[y * w + (x > 0 ? x - 1 : x)], B = u[y * w + (x < w - 1 ? x + 1 : x)];
      const i = (y * 2) * w2 + x * 2;
      o[i] = C === A && C !== D && A !== B ? A : P; o[i + 1] = A === B && A !== C && B !== D ? B : P;
      o[i + w2] = D === C && D !== B && C !== A ? C : P; o[i + w2 + 1] = B === D && B !== A && D !== C ? D : P;
    }
    return o;
  }
  function up8(img) {
    let c = up8Cache.get(img); if (c) return c;
    let u = new Uint32Array(img.data.buffer.slice(img.data.byteOffset, img.data.byteOffset + img.data.byteLength)), w = img.width, hh = img.height;
    for (let k = 0; k < 3; k++) { u = scale2x(u, w, hh); w *= 2; hh *= 2; }
    c = { u, w, h: hh }; up8Cache.set(img, c); return c;
  }
  function rotImg(img, deg) { // the box grows to fit; deg = clockwise in file pixels
    const a = deg * Math.PI / 180; let c = Math.cos(a), sn = Math.sin(a);
    if (Math.abs(c) < 1e-9) c = 0; if (Math.abs(sn) < 1e-9) sn = 0;
    const w = img.width, hh = img.height, nw = Math.max(1, Math.round(Math.abs(w * c) + Math.abs(hh * sn))), nh = Math.max(1, Math.round(Math.abs(w * sn) + Math.abs(hh * c)));
    const out = new ImageData(nw, nh), s0 = img.data, d = out.data, ou = new Uint32Array(d.buffer);
    const exact = !c || !sn, U = exact ? null : up8(img);
    for (let y = 0; y < nh; y++) for (let x = 0; x < nw; x++) {
      const dx = x + 0.5 - nw / 2, dy = y + 0.5 - nh / 2, fx = dx * c + dy * sn + w / 2, fy = -dx * sn + dy * c + hh / 2;
      if (exact) {
        const sx = Math.floor(fx + 1e-6), sy = Math.floor(fy + 1e-6);
        if (sx < 0 || sy < 0 || sx >= w || sy >= hh) continue;
        const i = (sy * w + sx) * 4, o = (y * nw + x) * 4; d[o] = s0[i]; d[o + 1] = s0[i + 1]; d[o + 2] = s0[i + 2]; d[o + 3] = s0[i + 3];
      } else {
        const ux = Math.floor(fx * 8), uy = Math.floor(fy * 8);
        if (ux < 0 || uy < 0 || ux >= U.w || uy >= U.h) continue;
        ou[y * nw + x] = U.u[uy * U.w + ux];
      }
    }
    return out;
  }
  function setData(d) { data = d; if (d.width !== W || d.height !== H) { W = d.width; H = d.height; src.width = W; src.height = H; sel = null; selEdges = null; } }
  function rotateTo(deg) {
    if (cur !== 'piece') return;
    commitFloat(); setSel(null);
    deg = ((Math.round(deg) + 540) % 360) - 180; if (deg === -180) deg = 180;
    if (!rot) { snapshot(); rot = { base: data, deg: 0 }; }
    rot.deg = deg; setData(deg ? rotImg(rot.base, mirX ? -deg : deg) : rot.base); // the piece is shown mirrored when the picture is: turn the way it looks
    rotIn.value = String(deg); rotNum.value = String(deg); syncUi(); paint();
  }
  function rotReset() { rot = null; rotIn.value = '0'; rotNum.value = '0'; }
  const mainDirty = () => (cur === 'main' ? dirty : !!docs.main.dirty) || !!(fdocs && fdocs.some((d) => d && d !== docs.main && d.dirty));
  function origFrame(k) { // the frame as it is in the file (cached)
    if (!origF[k]) { const [x, y, w, hh] = sheetFrame(img, r.meta, k), c = document.createElement('canvas'); c.width = w; c.height = hh; const g = c.getContext('2d', { willReadFrequently: true }); g.drawImage(img, x, y, w, hh, 0, 0, w, hh); origF[k] = g.getImageData(0, 0, w, hh); }
    return origF[k];
  }
  function frameImg(k) { // what frame k looks like now, edits included
    if (k === fi) return cur === 'main' ? compose() : composeL(docs.main.layers);
    return fdocs[k] ? composeL(fdocs[k].layers) : origFrame(k);
  }
  function bigTick() { // owner set 262: play every frame (edits included) on the big canvas; drawing is off while it plays
    if (bigK < 0) return;
    const seq = frameSeq(r.meta); bigK = seq[bigStep % seq.length]; bigStep++;
    paint(); syncUi(); bigT = setTimeout(bigTick, holdMs(Math.max(30, r.meta.ms || 150), (bigStep - 1) % seq.length));
  }
  function bigPlay() {
    if (!fr) return;
    if (bigK >= 0) { bigStop(); return; }
    if (cur !== 'main') switchTo('main');
    commitFloat(); setSel(null); const seq = frameSeq(r.meta); bigStep = Math.max(0, seq.indexOf(fi)); bigK = fi; bigTick();
  }
  function bigStop() { // stop on the frame that is showing, ready to edit it
    if (bigK < 0) return; const k = bigK; clearTimeout(bigT); bigK = -1;
    if (k !== fi) goFrame(k); else { syncUi(); paint(); }
  }
  function goFrame(k) {
    if (!fr) return; if (bigK >= 0) { clearTimeout(bigT); bigK = -1; } k = ((k % nFr) + nFr) % nFr; if (k === fi) return;
    if (cur !== 'main') switchTo('main');
    commitFloat(); stash(); fdocs[fi] = docs.main;
    if (!fdocs[k]) { const d0 = cloneI(origFrame(k)); fdocs[k] = { W, H, data: d0, layers: [{ name: 'ภาพหลัก', data: d0, vis: true }], act: 0, undoS: [], redoS: [], dirty: false, z }; }
    else fdocs[k].z = z;
    docs.main = fdocs[k]; fi = k; fr = sheetFrame(img, r.meta, k); load('main'); rotReset(); syncUi(); paint(); cv.focus({ preventScroll: true });
  }
  function stash() { Object.assign(docs[cur], { W, H, data, undoS, redoS, dirty, z, layers, act }); }
  function load(k) {
    const d = docs[k]; W = d.W; H = d.H; layers = d.layers || null; act = d.act || 0; data = layers ? layers[act].data : d.data; undoS = d.undoS; redoS = d.redoS; dirty = d.dirty; z = d.z; cur = k;
    sel = null; selEdges = null; float = null; fdrag = null; rectD = null; lassoD = null; dotD = null; stroke = null; hover = null;
    src.width = W; src.height = H;
  }
  function pieceClip() { const P = docs.piece; pxClip = { x: P.ox + Math.round((P.ow - W) / 2), y: P.oy + Math.round((P.oh - H) / 2), w: W, h: H, d: new Uint8ClampedArray(data.data) }; } // only while the piece tab is loaded; a turned piece stays centred on the copy spot
  function switchTo(k) {
    if (k === cur || (k === 'piece' && !docs.piece)) return;
    commitFloat();
    if (cur === 'piece') pieceClip(); // the edited piece is what Ctrl+V gives from now on
    stash(); load(k); rotReset(); palette(); syncUi(); paint(); stageEl.scrollTo(0, 0); cv.focus({ preventScroll: true });
  }
  function openPiece(g) {
    stash();
    docs.piece = { W: g.w, H: g.h, data: new ImageData(new Uint8ClampedArray(g.d), g.w, g.h), undoS: [], redoS: [], dirty: false, z: 1, ox: g.x, oy: g.y, ow: g.w, oh: g.h }; rotReset();
    load('piece'); z = docs.piece.z = fitZ(32); tool = 'pen';
    palette(); syncUi(); paint(); stageEl.scrollTo(0, 0); cv.focus({ preventScroll: true });
  }
  function sendPiece() { if (cur !== 'piece') return; commitFloat(); switchTo(homeK); paste(); } // set 374: back to the picture it came from (ตัดชิ้น เฉพาะเฟรมนี้ = that frame)
  function setColour(c) { colour = c; syncUi(); spotBar(); }
  function setTool(k) { // owner set 248: changing tool places a floating piece and drops the selection (no marks left behind)
    if (k === tool) return;
    const keep = k === 'move' && cur !== 'piece' ? sel : null; // set 364: a selection made with any select tool carries into ย้ายส่วน
    commitFloat(); rectD = null; lassoD = null; tool = k; setSel(keep); paint();
  }
  // 357b B1 C1 D1: the 40 most used colours, grouped by hue (one row each, grey last), dark → light inside a group
  const PAL_GRP = [['แดง', 345, 15], ['ส้ม-น้ำตาล', 15, 45], ['เหลือง', 45, 70], ['เขียว', 70, 170], ['ฟ้า-น้ำเงิน', 170, 260], ['ม่วง-ชมพู', 260, 345]];
  function palGroup(c) { // index into PAL_GRP, or PAL_GRP.length = เทา-ขาว-ดำ (little colour in it)
    const r = c[0] / 255, g = c[1] / 255, b = c[2] / 255, mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn;
    if (d < 0.08 || (mx > 0 && d / mx < 0.12)) return PAL_GRP.length;
    let hu = mx === r ? ((g - b) / d) % 6 : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; hu = (hu * 60 + 360) % 360;
    return PAL_GRP.findIndex(([, a, z]) => (a > z ? hu >= a || hu < z : hu >= a && hu < z));
  }
  const palLum = (c) => 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2];
  let palTop = null; // the most used colour (first draw colour when the editor opens)
  function palette() { // the picture's own colours
    const n = new Map();
    const pd = (cur !== 'piece' ? composeL(layers, false) : composeL(docs.main.layers, false)).data; // the real picture's colours, also on the piece tab
    for (let i = 0; i < pd.length; i += 4) { if (pd[i + 3] < 128) continue; const k = (pd[i] << 16) | (pd[i + 1] << 8) | pd[i + 2]; n.set(k, (n.get(k) || 0) + 1); }
    const top = [...n.entries()].sort((a, b) => b[1] - a[1]).slice(0, 40).map(([k]) => [(k >> 16) & 255, (k >> 8) & 255, k & 255, 255]);
    palTop = top[0] || null;
    const sw = (c) => { const on = !!spot && sameRGB(spot, c);
      return h('button', { class: 'pxed-sw' + (on ? ' spot' : ''), title: hex(c) + (on ? ' · กำลังไฮไลต์ · คลิกอีกครั้งหรือ Esc = ปิด' : ' · คลิก = ไฮไลต์สีนี้ในภาพ'), 'aria-label': 'สี ' + hex(c), 'aria-pressed': String(on), style: `--sw:${hex(c)}`,
        onclick: () => spotClick(c), oncontextmenu: (e) => { if (!spot) return; e.preventDefault(); setColour(c); } }); };
    const grps = [...PAL_GRP.map(() => []), []]; for (const c of top) grps[palGroup(c)].push(c);
    pal.replaceChildren(...grps.flatMap((cs, k) => (cs.length ? [h('div', { class: 'pxed-grp' }, h('div', { class: 'pxed-grpl small faint' }, k < PAL_GRP.length ? PAL_GRP[k][0] : 'เทา-ขาว-ดำ'),
      h('div', { class: 'pxed-grpsw' }, ...cs.sort((a, b) => palLum(a) - palLum(b)).map(sw)))] : [])));
    if (!pd.some((v, i) => i % 4 === 3 && v > 0)) pal.append(h('span', { class: 'small faint' }, 'ภาพว่าง'));
    spotBar();
  }
  // ---- set 357: colour spotlight + replace colour (exact RGB match on every pixel that is not fully clear, every layer - owner C1) ----
  const sameRGB = (a, b) => a[0] === b[0] && a[1] === b[1] && a[2] === b[2];
  function spotClick(c) { setColour(c); if (spot && sameRGB(spot, c)) spotOff(); else { spot = c.slice(0, 3); palette(); paint(); } }
  function spotOff() { if (!spot) return; spot = null; clearTimeout(spotT); palette(); paint(); }
  function spotCount(d) { let n = 0; const v = d.data; for (let i = 0; i < v.length; i += 4) if (v[i + 3] && v[i] === spot[0] && v[i + 1] === spot[1] && v[i + 2] === spot[2]) n++; return n; }
  function recolour(Ls, a, b) { let n = 0; for (const l of Ls) { const v = l.data.data; for (let i = 0; i < v.length; i += 4) if (v[i + 3] && v[i] === a[0] && v[i + 1] === a[1] && v[i + 2] === a[2]) { v[i] = b[0]; v[i + 1] = b[1]; v[i + 2] = b[2]; n++; } } return n; }
  function replaceSpot(all) { // all = every frame (owner C1 2 buttons); one undo step for every frame (357 D1: undo/redo entries share .grp)
    if (!spot || sameRGB(spot, colour)) return;
    if (cur === 'piece') switchTo(homeK); if (cur === 'cf') all = false; // set 374: in ตัดชิ้น เฉพาะเฟรมนี้ = this frame only
    commitFloat(); const a = spot, b = colour.slice(0, 3), grp = {}; let n = 0, nf = 0;
    const now = cap(); now.grp = grp; const m0 = recolour(layers || [{ data }], a, b); if (m0) { dirty = true; n += m0; nf++; }
    if (all && fr) for (let k = 0; k < nFr; k++) {
      if (k === fi) continue;
      if (!fdocs[k]) { const d0 = cloneI(origFrame(k)); fdocs[k] = { W, H, data: d0, layers: [{ name: 'ภาพหลัก', data: d0, vis: true }], act: 0, undoS: [], redoS: [], dirty: false, z }; }
      const d = fdocs[k], st = { L: d.layers.map((l) => ({ ...l, data: cloneI(l.data) })), act: d.act, grp };
      const m = recolour(d.layers, a, b); if (!m) continue;
      d.undoS.push(st); if (d.undoS.length > 100) d.undoS.shift(); d.redoS.length = 0; d.data = d.layers[d.act].data; d.dirty = true; n += m; nf++;
    }
    if (n) { rot = null; undoS.push(now); if (undoS.length > 100) undoS.shift(); redoS.length = 0; if (cur === 'main') snapN++; } // the frame you are on always holds the step, so one undo here brings every frame back
    if (!n) { toast(`ไม่มีสี ${hex(a)} ใน${all && fr ? 'ทุกเฟรม' : fr ? 'เฟรมนี้' : 'ภาพ'}แล้ว`); return; }
    toast(`แทนที่ ${hex(a)} → ${hex(b)} แล้ว ${n} เม็ด${fr ? ` ใน ${nf} เฟรม` : ''} · กดย้อนได้`);
    if (all || !fr) spot = null; // only-this-frame keeps the spotlight so the next frame can be done too
    palette(); syncUi(); paint();
  }
  function grpStep(st, from, to) { // the other frames of a replace-all step follow the frame where undo / redo was pressed (357 D1)
    if (!st || !st.grp || !fdocs) return;
    fdocs.forEach((d) => { if (!d || d === docs.main || d.undoS === undoS) return; const s = d[from], top = s[s.length - 1]; if (!top || top.grp !== st.grp) return;
      s.pop(); d[to].push({ L: d.layers.map((l) => ({ ...l, data: cloneI(l.data) })), act: d.act, grp: st.grp }); d.layers = top.L; d.act = top.act; d.data = d.layers[d.act].data; d.dirty = true; });
  }
  const spotFrom = h('span', { class: 'pxed-sw pxed-repsw', 'aria-hidden': 'true' }), spotTo = h('span', { class: 'pxed-sw pxed-repsw', 'aria-hidden': 'true' });
  const spotIn = h('input', { type: 'color', 'aria-label': 'สีใหม่ที่จะใส่แทน', oninput: (e) => { const v = e.target.value; setColour([parseInt(v.slice(1, 3), 16), parseInt(v.slice(3, 5), 16), parseInt(v.slice(5, 7), 16), 255]); } });
  const spotInfo = h('div', { class: 'small dim pxed-repinfo' });
  const repOne = h('button', { class: 'primary', onclick: () => replaceSpot(false) }, 'แทนที่'), repAll = h('button', { onclick: () => replaceSpot(true) }, 'แทนที่ทุกเฟรม');
  const spotBox = h('div', { class: 'pxed-rep', hidden: true, role: 'group', 'aria-label': 'แทนที่สี' },
    h('div', { class: 'row nowrap' }, h('span', { class: 'lbl' }, 'แทนที่สี'), spotFrom, h('span', { 'aria-hidden': 'true' }, '→'), spotTo, spotIn, h('span', { class: 'sp' }), h('button', { class: 'ghost', title: 'ปิดไฮไลต์ (Esc)', onclick: () => spotOff() }, 'ปิด')),
    spotInfo, h('div', { class: 'row' }, repOne, repAll));
  function spotBar() {
    spotBox.hidden = !spot; if (!spot) return;
    const same = sameRGB(spot, colour), n = spotCount(cur !== 'piece' ? compose() : composeL(docs.main.layers));
    spotFrom.style.setProperty('--sw', hex(spot)); spotTo.style.setProperty('--sw', hex(colour)); spotIn.value = hex(colour);
    spotFrom.title = hex(spot); spotTo.title = hex(colour);
    spotInfo.textContent = (same ? 'เลือกสีใหม่: คลิกขวาที่สีในแถวไหนก็ได้ หรือช่องเลือกสีข้างบน · ' : `${hex(spot)} → ${hex(colour)} · `) + `${n} เม็ด${fr ? 'ในเฟรมนี้' : ''}`;
    repOne.textContent = fr ? 'แทนที่เฉพาะเฟรมนี้' : 'แทนที่'; repAll.hidden = !fr;
    repOne.disabled = repAll.disabled = same;
  }
  // ---- set 360 (owner A1 B1 C1 D1 G1): ดึงสี = the selected spots take their colours from a source (★ still or a frame of this sheet).
  // A1: per colour inside the selection, the most common colour at the same spots in the source wins; only selected pixels change, alpha kept, every layer.
  const rForm = r.form || 1, pullStarOk = !!(fr && r.meta.pad && usedPic(it, rForm)?.star);
  let pullStar = null; // ImageData W×H of the ★ still at the sheet's pad (loaded on first use)
  async function pullSrc(v) {
    if (v !== 'star') return frameImg(Number(v));
    if (!pullStar) {
      const { k } = await starStill(it, rForm, !!r.flip), [l, t] = r.meta.pad;
      if (l + k.width > W || t + k.height > H) throw new Error(`ภาพนิ่ง ★ (${k.width}×${k.height}) ใหญ่กว่าเฟรมชุดนี้`);
      const c = document.createElement('canvas'); c.width = W; c.height = H; const g = c.getContext('2d', { willReadFrequently: true }); g.drawImage(k, l, t); pullStar = g.getImageData(0, 0, W, H);
    }
    return pullStar;
  }
  function pullMap(T, S, m) { // target colour → winning source colour (A1 vote at the same spots); same colour = no entry
    const v = new Map(), t = T.data, s = S.data;
    for (let i = 0; i < m.length; i++) {
      const j = i * 4; if (!m[i] || !t[j + 3] || !s[j + 3]) continue;
      const a = (t[j] << 16) | (t[j + 1] << 8) | t[j + 2], b = (s[j] << 16) | (s[j + 1] << 8) | s[j + 2];
      let n = v.get(a); if (!n) v.set(a, (n = new Map())); n.set(b, (n.get(b) || 0) + 1);
    }
    const out = new Map();
    for (const [a, n] of v) { let best = null, bn = 0; for (const [b, c] of n) if (c > bn) { best = b; bn = c; } if (best !== a) out.set(a, best); }
    return out;
  }
  function pullApply(Ls, mp, m) { let n = 0; if (!mp.size) return 0;
    for (const l of Ls) { const d = l.data.data; for (let i = 0; i < m.length; i++) { const j = i * 4; if (!m[i] || !d[j + 3]) continue; const b = mp.get((d[j] << 16) | (d[j + 1] << 8) | d[j + 2]); if (b === undefined) continue; d[j] = b >> 16; d[j + 1] = (b >> 8) & 255; d[j + 2] = b & 255; n++; } }
    return n;
  }
  async function pullColour(all) { // C1: this frame / every frame (same spots); one undo on any frame brings every frame back (like แทนที่ทุกเฟรม)
    if (!sel || !fr) return;
    if (cur !== 'main') switchTo('main');
    commitFloat(); if (!sel) return;
    const v = pullSel.value, from = v === 'star' ? 'star' : Number(v), m = sel;
    let S; try { S = await pullSrc(v); } catch (e) { toast('ดึงสีไม่ได้: ' + e.message); return; }
    const grp = {}; let n = 0, nf = 0;
    const now = cap(); now.grp = grp;
    if (from !== fi) { const m0 = pullApply(layers || [{ data }], pullMap(compose(), S, m), m); if (m0) { dirty = true; n += m0; nf++; } }
    if (all) for (let k = 0; k < nFr; k++) {
      if (k === fi || k === from) continue;
      if (!fdocs[k]) { const d0 = cloneI(origFrame(k)); fdocs[k] = { W, H, data: d0, layers: [{ name: 'ภาพหลัก', data: d0, vis: true }], act: 0, undoS: [], redoS: [], dirty: false, z }; }
      const d = fdocs[k], st = { L: d.layers.map((l) => ({ ...l, data: cloneI(l.data) })), act: d.act, grp };
      const mk = pullApply(d.layers, pullMap(composeL(d.layers), S, m), m); if (!mk) continue;
      d.undoS.push(st); if (d.undoS.length > 100) d.undoS.shift(); d.redoS.length = 0; d.data = d.layers[d.act].data; d.dirty = true; n += mk; nf++;
    }
    if (n) { rot = null; undoS.push(now); if (undoS.length > 100) undoS.shift(); redoS.length = 0; if (cur === 'main') snapN++; } // the frame you are on always holds the step (also when only other frames changed)
    const srcT = from === 'star' ? 'ภาพ ★' : `เฟรม ${from + 1}`;
    if (!n) { toast(`สีของเม็ดที่เลือกตรงกับ${srcT}อยู่แล้ว (หรือที่ตำแหน่งนั้น${srcT}ว่าง)`); return; }
    toast(`ดึงสีจาก${srcT} แล้ว ${n} เม็ด ใน ${nf} เฟรม · กดย้อนได้`);
    palette(); syncUi(); paint();
  }
  const pullSel = h('select', { class: 'pxed-pullsrc', 'aria-label': 'ดึงสีจาก', onchange: () => pullBar() },
    h('option', { value: 'star', disabled: !pullStarOk }, pullStarOk ? 'ภาพ ★' : r.meta?.pad ? 'ภาพ ★ (ยังไม่มี)' : 'ภาพ ★ (ชุดนี้ไม่มีค่าเผื่อขอบ)'),
    ...[...Array(nFr).keys()].map((j) => h('option', { value: String(j) }, `เฟรม ${j + 1}`)));
  if (fr) pullSel.value = pullStarOk ? 'star' : '0';
  const pullInfo = h('div', { class: 'small dim pxed-pullinfo' });
  const pullOne = h('button', { class: 'primary', onclick: () => pullColour(false) }, 'ดึงสีเฉพาะเฟรมนี้'), pullAll = h('button', { onclick: () => pullColour(true) }, 'ดึงสีทุกเฟรม');
  const pullBox = h('div', { class: 'pxed-pull', hidden: true, role: 'group', 'aria-label': 'ดึงสี' },
    h('div', { class: 'row nowrap' }, h('span', { class: 'lbl' }, 'ดึงสีจาก'), pullSel), pullInfo, h('div', { class: 'row' }, pullOne, pullAll));
  function pullBar() {
    pullBox.hidden = !(fr && sel && cur === 'main'); if (pullBox.hidden) return;
    let n = 0; for (const v of sel) n += v;
    const v = pullSel.value, same = v !== 'star' && Number(v) === fi;
    pullInfo.textContent = `${n} เม็ดที่เลือก · ` + (same ? 'ต้นทางเป็นเฟรมนี้เอง เลือกเฟรมอื่นหรือภาพ ★' : 'สีแต่ละสีในส่วนที่เลือก → สีส่วนใหญ่ที่ตำแหน่งเดียวกันใน' + (v === 'star' ? 'ภาพ ★' : `เฟรม ${Number(v) + 1}`));
    pullOne.disabled = same;
  }
  function syncUi() {
    curSw.style.setProperty('--sw', hex(colour)); curTxt.textContent = hex(colour); colIn.value = hex(colour);
    toolSeg.querySelectorAll('button').forEach((b) => { const on = b.dataset.k === tool && (!cutOn || cur === 'piece' || CUT.isRail()); b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); });
    gridSw.classList.toggle('is-on', grid); gridSw.setAttribute('aria-checked', String(grid));
    zEl.textContent = `×${z}`; const cutH = cutOn && cur !== 'piece'; undoB.disabled = cutH ? !CUT.canU() : !undoS.length; redoB.disabled = cutH ? !CUT.canR() : !redoS.length; saveB.disabled = !mainDirty();
    const [pb, eb] = swapBtn ? ['คลิกขวา', 'คลิกซ้าย'] : ['คลิกซ้าย', 'คลิกขวา'];
    modeEl.textContent = picking ? 'โหมดดูดสี · ชี้เม็ดไหนก็ได้สีนั้นทันที · ปล่อย Space เพื่อกลับ'
      : cutOn && cur !== 'piece' && !CUT.isRail() ? CUT.hint() // set 374: the cut tools' hint lives here too (one hint row for both pages)
      : picking ? 'โหมดดูดสี · ชี้เม็ดไหนก็ได้สีนั้นทันที · ปล่อย Space เพื่อกลับ'
      : float && !float.mv ? 'ลากชิ้นที่วางไปตำแหน่งที่ต้องการ · ลูกศรขยับทีละ 1 เม็ด · Enter หรือคลิกข้างนอก = วางลง · Esc = ยกเลิก'
      : tool === 'wand' ? 'คลิกเม็ดไหน = เลือกทุกเม็ดสีเดียวกันในเฟรมนี้ · Shift = เลือกเพิ่ม · คลิกที่ว่าง / Esc = ยกเลิก · แล้วกด "ดึงสี" ใต้ส่วนที่เลือก'
      : float && float.mv ? 'ลากชิ้นไปตำแหน่งที่ต้องการ · ลูกศรขยับทีละ 1 เม็ด · เลือกบน/ใต้ภาพหลัก + ทิ้งสีตามทาง ใต้แถบเครื่องมือ · Enter หรือคลิกข้างนอก = วางลง (เป็นเลเยอร์ใหม่) · Esc = ยกเลิก'
      : tool === 'move' ? 'ลากเป็นกรอบเพื่อเลือก (หรือเลือกด้วยเครื่องมือเลือกอื่นก่อน แล้วกดปุ่มนี้) · Shift = เลือกเพิ่ม · ลากในส่วนที่เลือก = ย้ายทั้งชิ้น (ที่เดิมไม่เหลือ) · Esc = ยกเลิกเลือก'
      : tool === 'dot' ? 'คลิกเม็ด = เลือก/เอาออกทีละเม็ด · ลากค้าง = ทำต่อเนื่อง · Esc = ยกเลิก · แล้วกด "ดึงสี" ใต้ส่วนที่เลือก'
      : isSel() ? `${tool === 'rect' ? 'ลากเป็นกรอบ' : 'ลากวาดเส้นรอบส่วนที่ต้องการ'}เพื่อเลือก · Shift = เลือกเพิ่ม · ลากในส่วนที่เลือก = ลากสำเนาออกมา (ภาพเดิมอยู่ที่เดิม) · Ctrl+C คัดลอก · Ctrl+X ตัด · Ctrl+V วาง · Delete ลบ · Esc ยกเลิกเลือก`
      : tool === 'erase' ? 'คลิกหรือลาก = ลบเม็ด (ปุ่มไหนก็ได้) · หัวแปรง 1–3 · Space ค้าง = ชี้ดูดสี' : tool === 'fill' ? `${pb} = เทสีพื้นที่ติดกัน · ${eb} = ลบ · Space ค้าง = ชี้ดูดสี` : `${pb} = ใส่สี · ${eb} = ลบ · ลากค้างได้ · Space ค้าง = ชี้ดูดสี`;
    const bc = (PXBG.find((x) => x[0] === bgK) || PXBG[0])[2];
    stageEl.style.background = bc || ''; stageEl.classList.toggle('plain', !!bc);
    bgSeg.querySelectorAll('button').forEach((b) => { const on = b.dataset.k === bgK; b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); });
    swapSw.classList.toggle('is-on', swapBtn); swapSw.setAttribute('aria-checked', String(swapBtn));
    modeEl.title = modeEl.textContent; modeEl.classList.toggle('picking', picking); cv.classList.toggle('picking', picking); cv.classList.toggle('selecting', isSel() || !!float);
    for (const b of [copyB, cutB, delB, noneB]) b.disabled = !sel;
    pullBar();
    pasteB.disabled = !pxClip; floatRow.hidden = !float;
    moveRow.hidden = !(float ? float.mv : tool === 'move' && cur !== 'piece');
    const cutT = cutOn && cur !== 'piece' && !CUT.isRail(); // set 374: a cut tool (ดู / ระบายใส่ชิ้น / เทสีชิ้น / ตั้งจุดหมุน) is on
    brushRow.classList.toggle('dim', cutT ? CUT.tool() !== 'paint' : !(tool === 'pen' || tool === 'erase')); // dimmed, not hidden: nothing moves
    brushRow.querySelectorAll('button').forEach((b) => { const on = +b.dataset.n === brushN; b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); });
    brushRow.closest('.pxed')?.classList.toggle('cutpaint', cutOn && (!cutT || !!prop)); // the paint canvas shows for the left-rail tools, the copied piece and a ทำตามขั้น proposal
    mvZSeg.querySelectorAll('button').forEach((b) => { const on = (b.dataset.k === 'below') === mvBelow; b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); });
    mvTrailSw.classList.toggle('is-on', mvTrail); mvTrailSw.setAttribute('aria-checked', String(mvTrail));
    pieceTab.hidden = !docs.piece; tabSeg.hidden = !docs.piece; if (docs.piece) pieceTab.textContent = cur === 'piece' ? `ชิ้นที่ก๊อป ${W}×${H}` : `ชิ้นที่ก๊อป ${docs.piece.W}×${docs.piece.H}`; // set 364: one tab = no tab row
    for (const b of [mainTab, pieceTab]) { const on = b.dataset.k === cur; b.classList.toggle('on', on); b.setAttribute('aria-selected', String(on)); }
    pieceBar.hidden = cur !== 'piece'; sendB.disabled = !!float;
    if (!rot && rotIn.value !== '0') { rotIn.value = '0'; rotNum.value = '0'; } // another edit ended the turning
    lyrBox.hidden = !layers; editSw.hidden = !layers; editBox.hidden = !layers || !editOn;
    editSw.classList.toggle('is-on', editOn); editSw.setAttribute('aria-checked', String(editOn));
    mRotIn.value = String(mDeg()); mRotNum.value = String(mDeg());
    if (layers) renderLayers();
    if (fr) {
      titleEl.textContent = `แก้พิกเซล · ${it.id} · เฟรม ${fi + 1}/${nFr} · ${W}×${H}`;
      bigB.textContent = bigK >= 0 ? '⏸ หยุด' : '▶ เล่น'; bigB.classList.toggle('on', bigK >= 0); cv.classList.toggle('playing', bigK >= 0);
      if (bigK >= 0) titleEl.textContent = `แก้พิกเซล · ${it.id} · กำลังเล่น เฟรม ${bigK + 1}/${nFr} · คลิกภาพหรือกดหยุดเพื่อแก้เฟรมนี้`;
      frBtns.forEach((b, k) => { const on = bigK >= 0 ? k === bigK : k === fi, d = on ? (cur === 'main' ? dirty : !!docs.main.dirty) : !!fdocs[k]?.dirty; b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); b.classList.toggle('edited', d); });
      onionSw.classList.toggle('is-on', onion); onionSw.setAttribute('aria-checked', String(onion)); playB.textContent = playOn ? '⏸ หยุด' : '▶ เล่น';
    }
  }
  function paint() {
    if (cutOn) { CUT.settle(); CUT.draw(); } // set 374: a finished paint step is taken over by the cut page first // set 364: 
    cv.width = ov.width = W * z; cv.height = ov.height = H * z; // a size change also clears both
    const g = cv.getContext('2d'), og = ov.getContext('2d'); g.imageSmoothingEnabled = false;
    g.clearRect(0, 0, cv.width, cv.height);
    if (bigK >= 0) { sg.putImageData(frameImg(bigK), 0, 0); g.drawImage(src, 0, 0, W * z, H * z); return; }
    if (fr && onion && cur === 'main') { sg.putImageData(frameImg((fi - 1 + nFr) % nFr), 0, 0); g.globalAlpha = 0.3; g.drawImage(src, 0, 0, W * z, H * z); g.globalAlpha = 1; } // previous frame, faint
    const base = float && float.mv ? composeL(mvLayers(float)) : compose(); // set 364: a moving part is shown above / below its layer, trail included
    if (ghost && starCv && cur === 'main' && W === starCv.width && H === starCv.height) { g.globalAlpha = 0.3; g.drawImage(starCv, 0, 0, W * z, H * z); g.globalAlpha = 1; } // set 312: the ★ still, faint, behind the picture (never saved)
    sg.putImageData(base, 0, 0);
    g.drawImage(src, 0, 0, W * z, H * z);
    if (grid && z >= 4) {
      g.strokeStyle = bgK === 'white' || bgK === 'green' ? 'rgba(0,0,0,0.18)' : 'rgba(255,255,255,0.14)'; g.lineWidth = 1; g.beginPath();
      for (let x = 1; x < W; x++) { g.moveTo(x * z + 0.5, 0); g.lineTo(x * z + 0.5, H * z); }
      for (let y = 1; y < H; y++) { g.moveTo(0, y * z + 0.5); g.lineTo(W * z, y * z + 0.5); }
      g.stroke();
    }
    if (cutOn && cur === 'cf') CUT.edge(g, z); // set 378 G1: the old picture edge on a frame open for the left-rail tools too
    if (spot && cur !== 'piece') { // 357b A1: real colours stay; a square frame inside every pixel of the spotlight colour (marks canvas) · 357c: black, steady
      const v = base.data, lw = Math.max(1, Math.min(3, Math.round(z / 6))), o = lw / 2;
      og.lineWidth = lw; og.strokeStyle = '#000'; og.beginPath();
      for (let i = 0; i < v.length; i += 4) if (v[i + 3] && v[i] === spot[0] && v[i + 1] === spot[1] && v[i + 2] === spot[2]) { const x = (i >> 2) % W, y = ((i >> 2) / W) | 0; og.rect(x * z + o, y * z + o, z - lw, z - lw); }
      og.stroke();
    }
    if (prop && cur !== 'piece' && sumOf(base.data) !== prop.base) { prop = null; clearTimeout(propT); dsDraw(); } // the picture changed under the proposal → it is out of date
    if (prop && cur !== 'piece') { // set 312: proposed pixels blink between the proposal and the picture; cyan box = other points · yellow ring = the point in focus · orange = no automatic fix
      prop.pts.forEach((p, k) => {
        if (prop.skip.has(k)) return;
        if (propOn) for (const m of p.set) { if (m.to[3]) { g.fillStyle = `rgb(${m.to[0]},${m.to[1]},${m.to[2]})`; g.fillRect(m.x * z, m.y * z, z, z); } else g.clearRect(m.x * z, m.y * z, z, z); }
        if (prop.per && k !== prop.i) { og.strokeStyle = p.set.length ? '#4de1ff' : '#ff9a3c'; og.lineWidth = 1.5; og.strokeRect(p.x * z + 1, p.y * z + 1, z - 2, z - 2); }
      });
      const f = prop.per && prop.pts[prop.i];
      if (f) { const o = Math.max(3, z * 0.4); og.lineWidth = 3; og.strokeStyle = '#000'; og.strokeRect(f.x * z - o, f.y * z - o, z + o * 2, z + o * 2); og.lineWidth = 2; og.strokeStyle = '#ffd34d'; og.strokeRect(f.x * z - o, f.y * z - o, z + o * 2, z + o * 2); }
    }
    if (float && float.mv) ants(g, () => g.rect(float.x * z + 0.5, float.y * z + 0.5, float.w * z - 1, float.h * z - 1), '#8cc8ff');
    else if (float) { // the floating piece over the picture
      const t = document.createElement('canvas'); t.width = float.w; t.height = float.h; t.getContext('2d').putImageData(new ImageData(new Uint8ClampedArray(float.d), float.w, float.h), 0, 0);
      g.drawImage(t, float.x * z, float.y * z, float.w * z, float.h * z);
      ants(g, () => g.rect(float.x * z + 0.5, float.y * z + 0.5, float.w * z - 1, float.h * z - 1), '#8cc8ff');
    }
    const ed = edges();
    if (ed) ants(g, () => { for (const [a, b, c, d] of ed) { g.moveTo(a * z, b * z); g.lineTo(c * z, d * z); } });
    if (rectD) { const x0 = Math.min(rectD.a[0], rectD.b[0]), y0 = Math.min(rectD.a[1], rectD.b[1]), x1 = Math.max(rectD.a[0], rectD.b[0]) + 1, y1 = Math.max(rectD.a[1], rectD.b[1]) + 1; ants(g, () => g.rect(x0 * z, y0 * z, (x1 - x0) * z, (y1 - y0) * z)); }
    if (lassoD) ants(g, () => { lassoD.pts.forEach(([x, y], i) => (i ? g.lineTo : g.moveTo).call(g, (x + 0.5) * z, (y + 0.5) * z)); });
    if (hover) {
      const bw = !picking && !isSel() && !float && (tool === 'pen' || tool === 'erase') ? brushN : 1, hx = (hover[0] - ((bw - 1) >> 1)) * z, hy = (hover[1] - ((bw - 1) >> 1)) * z, bz = bw * z; // set 374 D1: the box = the brush
      if (!picking && !stroke && !isSel() && !float && tool !== 'erase') { g.fillStyle = hex(colour); g.fillRect(hx, hy, bz, bz); } // preview of the paint colour under the pointer
      g.strokeStyle = picking ? '#ff5ad1' : '#fff'; g.lineWidth = 2; g.strokeRect(hx + 1, hy + 1, bz - 2, bz - 2);
      g.strokeStyle = '#000'; g.lineWidth = 1; g.strokeRect(hx - 0.5, hy - 0.5, bz + 1, bz + 1);
    }
  }
  const mirX = mirrorOf(r); if (mirX) { cv.classList.add('flipx'); ov.classList.add('flipx'); } // shown facing right like everywhere else; the file itself is not mirrored
  const isMir = () => mirX;
  const at = (e) => { const rc = cv.getBoundingClientRect(); const x = Math.floor((isMir() ? rc.right - e.clientX : e.clientX - rc.left) / rc.width * W), y = Math.floor((e.clientY - rc.top) / rc.height * H); return x >= 0 && y >= 0 && x < W && y < H ? [x, y] : null; };
  const px = (x, y) => (y * W + x) * 4;
  function setPx(x, y, c) { const i = px(x, y); data.data[i] = c[0]; data.data[i + 1] = c[1]; data.data[i + 2] = c[2]; data.data[i + 3] = c[3]; }
  function stamp(x, y, c) { const o = (brushN - 1) >> 1; for (let yy = y - o; yy < y - o + brushN; yy++) for (let xx = x - o; xx < x - o + brushN; xx++) if (xx >= 0 && yy >= 0 && xx < W && yy < H) setPx(xx, yy, c); } // set 374 D1: หัวแปรง
  function walk(a, b, fn) { // every pixel between two points (Bresenham)
    let [x0, y0] = a; const [x1, y1] = b, dx = Math.abs(x1 - x0), dy = -Math.abs(y1 - y0), sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
    let err = dx + dy;
    for (;;) { fn(x0, y0); if (x0 === x1 && y0 === y1) break; const e2 = 2 * err; if (e2 >= dy) { err += dy; x0 += sx; } if (e2 <= dx) { err += dx; y0 += sy; } }
  }
  function line(a, b, c) { walk(a, b, (x, y) => setPx(x, y, c)); } // a fast drag leaves no gaps
  function fill(x, y, c) { // flood fill of the touching area with the same colour
    const i0 = px(x, y), t = [data.data[i0], data.data[i0 + 1], data.data[i0 + 2], data.data[i0 + 3]];
    if (t.every((v, j) => v === c[j])) return;
    const same = (i) => (t[3] === 0 ? data.data[i + 3] === 0 : data.data[i] === t[0] && data.data[i + 1] === t[1] && data.data[i + 2] === t[2] && data.data[i + 3] === t[3]);
    const st = [[x, y]], seen = new Uint8Array(W * H);
    while (st.length) { const [a, b] = st.pop(); if (a < 0 || b < 0 || a >= W || b >= H || seen[b * W + a] || !same(px(a, b))) continue; seen[b * W + a] = 1; setPx(a, b, c); st.push([a + 1, b], [a - 1, b], [a, b + 1], [a, b - 1]); }
  }
  function ants(g, path, col = '#fff') { g.save(); g.beginPath(); path(); g.lineWidth = 3; g.strokeStyle = '#000'; g.stroke(); g.lineWidth = 1.5; g.setLineDash([4, 4]); g.strokeStyle = col; g.stroke(); g.restore(); }
  // ---- selection / copy / paste ----
  function isSel() { return tool === 'rect' || tool === 'lasso' || tool === 'wand' || tool === 'dot' || tool === 'move'; }
  const atC = (e) => { const rc = cv.getBoundingClientRect(); const x = Math.floor((isMir() ? rc.right - e.clientX : e.clientX - rc.left) / rc.width * W), y = Math.floor((e.clientY - rc.top) / rc.height * H); return [Math.max(0, Math.min(W - 1, x)), Math.max(0, Math.min(H - 1, y))]; };
  function setSel(m) { sel = m && m.some((v) => v) ? m : null; selEdges = null; syncUi(); }
  function edges() { // outline of the selection in pixel units, rebuilt only when it changes
    if (!sel) return null; if (selEdges) return selEdges;
    const e = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (!sel[y * W + x]) continue;
      if (y === 0 || !sel[(y - 1) * W + x]) e.push([x, y, x + 1, y]);
      if (y === H - 1 || !sel[(y + 1) * W + x]) e.push([x, y + 1, x + 1, y + 1]);
      if (x === 0 || !sel[y * W + x - 1]) e.push([x, y, x, y + 1]);
      if (x === W - 1 || !sel[y * W + x + 1]) e.push([x + 1, y, x + 1, y + 1]);
    }
    return (selEdges = e);
  }
  function rectMask(a, b, add) {
    const m = add && sel ? sel.slice() : new Uint8Array(W * H);
    for (let y = Math.min(a[1], b[1]); y <= Math.max(a[1], b[1]); y++) for (let x = Math.min(a[0], b[0]); x <= Math.max(a[0], b[0]); x++) m[y * W + x] = 1;
    return m;
  }
  function lassoMask(pts, add) { // pixels whose centre is inside the drawn loop, plus the line itself
    const m = add && sel ? sel.slice() : new Uint8Array(W * H);
    let x0 = W, x1 = 0, y0 = H, y1 = 0; for (const [x, y] of pts) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); }
    for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
      let inside = false;
      for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) { const [xi, yi] = pts[i], [xj, yj] = pts[j]; if ((yi > y) !== (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inside = !inside; }
      if (inside) m[y * W + x] = 1;
    }
    for (let i = 0; i < pts.length; i++) walk(pts[i], pts[(i + 1) % pts.length], (x, y) => { m[y * W + x] = 1; });
    return m;
  }
  function grab(m) { // the selected pixels as a tight box; outside the selection = transparent
    let x0 = W, y0 = H, x1 = -1, y1 = -1;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (m[y * W + x]) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); }
    const w = x1 - x0 + 1, hh = y1 - y0 + 1, d = new Uint8ClampedArray(w * hh * 4);
    for (let y = 0; y < hh; y++) for (let x = 0; x < w; x++) if (m[(y0 + y) * W + x0 + x]) { const i = px(x0 + x, y0 + y); d.set(data.data.subarray(i, i + 4), (y * w + x) * 4); }
    return { x: x0, y: y0, w, h: hh, d };
  }
  function clearSel() { for (let i = 0; i < W * H; i++) if (sel[i]) data.data.fill(0, i * 4, i * 4 + 4); }
  function copySel() {
    if (!sel) { toast('เลือกส่วนที่จะคัดลอกก่อน'); return false; }
    const g = grab(sel);
    if (cur === 'piece') { pxClip = { ...g, x: g.x + docs.piece.ox, y: g.y + docs.piece.oy }; toast(`คัดลอกแล้ว ${g.w}×${g.h} เม็ด กด Ctrl+V เพื่อวาง`); syncUi(); return true; }
    pxClip = g; openPiece(g); return true; // owner A1: every copy opens the piece tab
  }
  function cutSel() {
    if (!sel) { toast('เลือกส่วนที่จะตัดก่อน'); return; }
    const g = grab(sel); snapshot(); clearSel(); dirty = true;
    if (cur === 'piece') { pxClip = { ...g, x: g.x + docs.piece.ox, y: g.y + docs.piece.oy }; setSel(null); palette(); syncUi(); paint(); return; }
    pxClip = g; openPiece(g);
  }
  function delSel() { if (!sel) return; snapshot(); clearSel(); dirty = true; palette(); syncUi(); paint(); }
  function paste() {
    if (!pxClip) { toast('ยังไม่ได้คัดลอกอะไร'); return; }
    commitFloat();
    const c = pxClip, bx = cur === 'piece' ? 0 : c.x, by = cur === 'piece' ? 0 : c.y; // same spot it was copied from (piece tab: top left), kept inside the picture
    const keep = (v, n, size) => (v + n <= 0 || v >= size ? Math.max(0, Math.min(v, size - n)) : v); // same spot even when a turned piece sticks out past the edge; pulled in only if it would be fully outside
    float = { x: keep(bx, c.w, W), y: keep(by, c.h, H), w: c.w, h: c.h, d: new Uint8ClampedArray(c.d) };
    setSel(null); if (!isSel()) tool = 'rect'; syncUi(); paint(); cv.focus({ preventScroll: true });
  }
  function dupe() { float = grab(sel); setSel(null); } // owner set 248: selecting is for copying — dragging pulls out a copy, the original stays
  function commitFloat() { // place the floating piece; its transparent pixels keep what is underneath (owner B1)
    if (!float) return;
    const f = float; float = null; fdrag = null;
    if (f.mv) { // set 364: trail into the source layer, the piece = a new layer right above / below it (moveLift saved the undo step)
      const s = f.mv.src; if (mvTrail) trailInto(layers[s].data.data, f);
      const at = mvBelow ? s : s + 1; layers.splice(at, 0, { name: `ย้าย ${++lyrN}`, data: new ImageData(W, H), vis: true }); act = at; data = layers[at].data;
    } else if (layers && f.into != null) { act = f.into; data = layers[act].data; } // a lifted layer/selection goes back into its own layer (lift already saved the undo step)
    else {
      snapshot();
      if (layers) { layers.splice(act + 1, 0, { name: `ชิ้น ${++lyrN}`, data: new ImageData(W, H), vis: true }); act++; data = layers[act].data; } // owner set 253: a placed piece = a new layer above the chosen one
    }
    for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
      const o = (y * f.w + x) * 4, tx = f.x + x, ty = f.y + y;
      if (f.d[o + 3] === 0 || tx < 0 || ty < 0 || tx >= W || ty >= H) continue;
      setPx(tx, ty, [f.d[o], f.d[o + 1], f.d[o + 2], f.d[o + 3]]);
      if (cutOn && (cur === 'main' || cur === 'cf')) cutPlace.set(ty * W + tx, [((f.d[o] << 24) | (f.d[o + 1] << 16) | (f.d[o + 2] << 8) | f.d[o + 3]) >>> 0, f.lab ? (f.lab[y * f.w + x] || f.labM) : -1]); // set 374 G1
    }
    dirty = true; palette(); syncUi(); paint();
  }
  function cancelFloat() { if (!float) return; const f = float; float = null; fdrag = null; if (f.mv) { act = f.mv.src; data = layers[act].data; } if (f.restore) { data.data.set(f.restore); undoS.pop(); if (cur === 'main' && snapN) snapN--; } syncUi(); paint(); } // a pasted piece never touched the picture; a lifted one is put back
  function flipFloat(hz) {
    if (!float) return; const f = float, d = new Uint8ClampedArray(f.d.length);
    for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) { const sx = hz ? f.w - 1 - x : x, sy = hz ? y : f.h - 1 - y; d.set(f.d.subarray((sy * f.w + sx) * 4, (sy * f.w + sx) * 4 + 4), (y * f.w + x) * 4); }
    if (f.lab) { const L = new Int16Array(f.lab.length); for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) L[y * f.w + x] = f.lab[(hz ? y : f.h - 1 - y) * f.w + (hz ? f.w - 1 - x : x)]; f.lab = L; f.labB = null; } // set 374 G1: parts flip along
    f.d = d; f.base = null; f.deg = 0; syncUi(); paint(); // a flip starts a fresh turn from this look
  }
  // ---- layers + edit menu on the real picture (owner set 253) ----
  function lift() { // the selection (or the whole chosen layer) floats so it can be moved / turned / flipped; Enter puts it back into the same layer
    if (!layers || float) return !!float;
    let m = sel;
    if (!m) { m = new Uint8Array(W * H); for (let i = 0; i < W * H; i++) if (data.data[i * 4 + 3]) m[i] = 1; }
    if (!m.some((v) => v)) { toast('เลเยอร์นี้ว่าง ไม่มีอะไรให้ย้าย/หมุน'); return false; }
    snapshot(); const restoreD = new Uint8ClampedArray(data.data), g = grab(m);
    for (let i = 0; i < W * H; i++) if (m[i]) data.data.fill(0, i * 4, i * 4 + 4);
    float = { ...g, into: act, restore: restoreD }; if (cutOn && (cur === 'main' || cur === 'cf')) CUT.labFloat(float); dirty = true; setSel(null); if (!isSel()) tool = 'rect';
    syncUi(); paint(); cv.focus({ preventScroll: true }); return true;
  }
  // ---- set 364: ย้ายส่วน ----
  function moveLift() { // the selected part of the chosen layer leaves a hole and floats; placed as its own layer (commitFloat)
    if (float) return true;
    if (!layers || cur === 'piece') { toast('ย้ายส่วนใช้ได้บนแท็บภาพจริง'); return false; }
    const hole = new Uint8Array(W * H); let n = 0;
    for (let i = 0; i < W * H; i++) if (sel[i] && data.data[i * 4 + 3]) { hole[i] = 1; n++; }
    if (!n) { toast('ส่วนที่เลือกในเลเยอร์นี้ว่าง ไม่มีอะไรให้ย้าย'); return false; }
    snapshot(); const restoreD = new Uint8ClampedArray(data.data), g = grab(sel);
    for (let i = 0; i < W * H; i++) if (sel[i]) data.data.fill(0, i * 4, i * 4 + 4);
    float = { ...g, restore: restoreD, mv: { src: act, ox: g.x, oy: g.y, hole } }; if (cutOn && (cur === 'main' || cur === 'cf')) CUT.labFloat(float); dirty = true; setSel(null);
    return true;
  }
  function trailInto(d, f) { // B1: every step between the old and the new spot stamps the piece; only the hole (old coloured spots) takes it, later steps win
    const dx = f.x - f.mv.ox, dy = f.y - f.mv.oy, steps = [];
    walk([0, 0], [dx, dy], (x, y) => steps.push([x, y])); steps.pop(); // the last step is the piece itself
    for (const [sx, sy] of steps) for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
      const o = (y * f.w + x) * 4, tx = f.mv.ox + sx + x, ty = f.mv.oy + sy + y;
      if (!f.d[o + 3] || tx < 0 || ty < 0 || tx >= W || ty >= H || !f.mv.hole[ty * W + tx]) continue;
      d.set(f.d.subarray(o, o + 4), (ty * W + tx) * 4);
    }
  }
  function mvLayers(f) { // what the picture would look like if the moving part were placed now
    const s = f.mv.src, L = layers.slice(), pd = new ImageData(W, H);
    if (mvTrail) { const sd = cloneI(layers[s].data); trailInto(sd.data, f); L[s] = { ...layers[s], data: sd }; }
    for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) { const o = (y * f.w + x) * 4, tx = f.x + x, ty = f.y + y; if (f.d[o + 3] && tx >= 0 && ty >= 0 && tx < W && ty < H) pd.data.set(f.d.subarray(o, o + 4), (ty * W + tx) * 4); }
    L.splice(mvBelow ? s : s + 1, 0, { name: '', data: pd, vis: true });
    return L;
  }
  function rotLab(b, deg, w, hh) { // set 374 G1: the parts of a turning piece, turned the same way (label id in R+G of a helper picture)
    const im = new ImageData(b.w, b.h); for (let i = 0; i < b.L.length; i++) { const v = b.L[i]; if (v) { im.data[i * 4] = v & 255; im.data[i * 4 + 1] = v >> 8; im.data[i * 4 + 3] = 255; } }
    const r2 = rotImg(im, deg); if (r2.width !== w || r2.height !== hh) return null;
    const L = new Int16Array(w * hh); for (let i = 0; i < w * hh; i++) if (r2.data[i * 4 + 3]) L[i] = r2.data[i * 4] | (r2.data[i * 4 + 1] << 8); return L;
  }
  function rotF(deg) { // turn the floating piece around its middle; every angle is drawn from the look when turning started
    if (!float && !lift()) return;
    const f = float;
    deg = ((Math.round(deg) + 540) % 360) - 180; if (deg === -180) deg = 180;
    if (!f.base) { f.base = new ImageData(new Uint8ClampedArray(f.d), f.w, f.h); f.deg = 0; f.cx = f.x + f.w / 2; f.cy = f.y + f.h / 2; f.labB = f.lab ? { w: f.w, h: f.h, L: f.lab } : null; } // turning centre fixed when turning starts (recomputing it from the rounded box made the piece creep)
    const cx = f.cx, cy = f.cy, b = f.base;
    const r2 = deg ? rotImg(b, mirX ? -deg : deg) : b;
    f.d = new Uint8ClampedArray(r2.data); f.w = r2.width; f.h = r2.height; if (f.labB) f.lab = deg ? rotLab(f.labB, mirX ? -deg : deg, f.w, f.h) : f.labB.L; f.x = Math.round(cx - f.w / 2); f.y = Math.round(cy - f.h / 2); f.deg = deg;
    syncUi(); paint();
  }
  function moveF(nx, ny) { const f = float; if (f.cx != null) { f.cx += nx - f.x; f.cy += ny - f.y; } f.x = nx; f.y = ny; } // the turning centre moves with the piece
  function flipM(hz) { if (!float && !lift()) return; flipFloat(hz); }
  function chooseLayer(i) { if (!layers || i === act) return; commitFloat(); setSel(null); act = i; data = layers[i].data; syncUi(); paint(); cv.focus({ preventScroll: true }); }
  function layerOp(k, i = act) {
    if (!layers) return; commitFloat(); setSel(null);
    if (k === 'del' && layers.length < 2) { toast('ต้องเหลืออย่างน้อย 1 เลเยอร์'); return; }
    if (k === 'merge' && i === 0) { toast('เลเยอร์ล่างสุด รวมลงไม่ได้'); return; }
    if ((k === 'up' && i === layers.length - 1) || (k === 'down' && i === 0)) return;
    snapshot();
    if (k === 'vis') layers[i].vis = !layers[i].vis;
    else if (k === 'up' || k === 'down') { const j = k === 'up' ? i + 1 : i - 1; [layers[i], layers[j]] = [layers[j], layers[i]]; act = j; }
    else if (k === 'merge') { layers[i - 1].data = composeL([layers[i - 1], { ...layers[i], vis: true }], false); layers.splice(i, 1); act = i - 1; }
    else if (k === 'del') { layers.splice(i, 1); if (i < act) act--; act = Math.max(0, Math.min(act, layers.length - 1)); }
    data = layers[act].data; dirty = true; palette(); syncUi(); paint();
  }
  function thumb(d) { // small look of one layer so pieces can be told apart (owner set 253 design pass)
    const t = h('canvas', { class: 'pxed-thumb' }), k = Math.min(40 / d.width, 28 / d.height);
    t.width = Math.max(1, Math.round(d.width * k)); t.height = Math.max(1, Math.round(d.height * k));
    const tc = document.createElement('canvas'); tc.width = d.width; tc.height = d.height; tc.getContext('2d').putImageData(d, 0, 0);
    const g = t.getContext('2d'); g.imageSmoothingEnabled = false; g.drawImage(tc, 0, 0, t.width, t.height);
    if (mirX) t.classList.add('flipx'); return t;
  }
  function renderLayers() {
    lyrList.replaceChildren(...layers.map((l, i) => [l, i]).reverse().map(([l, i]) => h('div', { class: 'pxed-lyr' + (i === act ? ' on' : '') + (l.vis ? '' : ' off') },
      h('button', { class: 'ghost pxed-eye', title: l.vis ? 'ซ่อนเลเยอร์นี้' : 'แสดงเลเยอร์นี้', 'aria-pressed': String(l.vis), 'aria-label': (l.vis ? 'ซ่อน ' : 'แสดง ') + l.name, onclick: () => layerOp('vis', i) }, h('i', { class: 'pxed-eyemark' })),
      h('button', { class: 'pxed-lname', 'aria-pressed': String(i === act), onclick: () => chooseLayer(i) }, thumb(l.data), h('span', {}, l.name + (l.vis ? '' : ' (ซ่อน)'))))));
    lyrUp.disabled = act === layers.length - 1; lyrDown.disabled = act === 0; lyrMerge.disabled = act === 0; lyrDel.disabled = layers.length < 2;
  }
  function cap() { return layers ? { L: layers.map((l) => ({ ...l, data: cloneI(l.data) })), act } : cloneI(data); }
  function restore(st) { if (st.L) { layers = st.L; act = st.act; data = layers[act].data; } else setData(st); }
  function snapshot() { rot = null; undoS.push(cap()); if (undoS.length > 100) undoS.shift(); redoS.length = 0; if (cur === 'main') snapN++; }
  function undo() { if (cutOn && cur !== 'piece') { CUT.undo(); return; } undoRaw(); } // set 374: the copied-piece tab keeps its own undo
  function undoRaw() { if (float) { cancelFloat(); return; } if (!undoS.length) return; const st = undoS.pop(), c = cap(); if (st.grp) c.grp = st.grp; redoS.push(c); restore(st); grpStep(st, 'undoS', 'redoS'); if (cur === 'piece') rotReset(); dirty = true; palette(); syncUi(); paint(); }
  function redo() { if (cutOn && cur !== 'piece') { CUT.redo(); return; } redoRaw(); }
  function redoRaw() { if (float) commitFloat(); if (!redoS.length) return; const st = redoS.pop(), c = cap(); if (st.grp) c.grp = st.grp; undoS.push(c); restore(st); grpStep(st, 'redoS', 'undoS'); if (cur === 'piece') rotReset(); dirty = true; palette(); syncUi(); paint(); }
  function pick(p, quiet) { const v = compose().data, i = px(...p); if (v[i + 3] === 0) { if (!quiet) toast('เม็ดนี้โปร่งใส ไม่มีสีให้ดูด'); return; } setColour([v[i], v[i + 1], v[i + 2], 255]); } // what you see (all visible layers)
  cv.addEventListener('contextmenu', (e) => {
    e.preventDefault();
    if (Date.now() - lastDown < 400) return; // a real right press was already handled
    const p = at(e); if (!p) return;
    if (isSel() || float) return; // right button deselects in the select tools (pointerdown)
    if (picking) { pick(p); return; }
    const c = swapBtn && tool !== 'erase' ? colour : [0, 0, 0, 0]; // a lone context menu = right button = erase (paint when swapped)
    snapshot(); if (swapBtn && tool === 'fill') fill(p[0], p[1], c); else { if (cutOn) cutPen = true; stamp(p[0], p[1], c); }
    dirty = true; palette(); syncUi(); paint();
  });
  cv.addEventListener('pointerdown', (e) => {
    if (bigK >= 0) { e.preventDefault(); bigStop(); return; } // owner set 262: click the playing picture = stop on this frame
    const p = at(e); if (!p) return;
    e.preventDefault(); cv.focus({ preventScroll: true }); lastDown = Date.now();
    if (picking) { pick(p); return; }
    if (float) {
      const inF = p[0] >= float.x && p[0] < float.x + float.w && p[1] >= float.y && p[1] < float.y + float.h;
      if (inF && e.button === 0) { fdrag = { p, x0: float.x, y0: float.y }; cv.setPointerCapture(e.pointerId); return; }
      commitFloat(); return; // a click outside places it
    }
    if (isSel()) {
      if (e.button === 2) { setSel(null); paint(); return; }
      if (e.button !== 0) return;
      if (tool === 'wand') { // set 360 G1: every pixel of the clicked colour in this frame (a selection of spots, Shift adds)
        const cd = compose().data, i0 = (p[1] * W + p[0]) * 4;
        if (!cd[i0 + 3]) { if (!e.shiftKey) setSel(null); paint(); return; }
        const m = e.shiftKey && sel ? sel.slice() : new Uint8Array(W * H);
        for (let i = 0; i < W * H; i++) if (cd[i * 4 + 3] && cd[i * 4] === cd[i0] && cd[i * 4 + 1] === cd[i0 + 1] && cd[i * 4 + 2] === cd[i0 + 2]) m[i] = 1;
        setSel(m); paint(); return;
      }
      if (tool === 'dot') { // set 360 G1: click = this pixel in / out; drag keeps doing the same
        const m = sel ? sel.slice() : new Uint8Array(W * H), v = m[p[1] * W + p[0]] ? 0 : 1; m[p[1] * W + p[0]] = v;
        dotD = { v }; setSel(m); cv.setPointerCapture(e.pointerId); paint(); return;
      }
      if (tool === 'move' && sel && sel[p[1] * W + p[0]] && !e.shiftKey) { if (moveLift()) { fdrag = { p, x0: float.x, y0: float.y }; cv.setPointerCapture(e.pointerId); } syncUi(); paint(); return; } // set 364: drag inside = move the whole part
      if (sel && sel[p[1] * W + p[0]] && !e.shiftKey) { dupe(); fdrag = { p, x0: float.x, y0: float.y }; cv.setPointerCapture(e.pointerId); syncUi(); paint(); return; } // drag inside the selection = drag out a copy
      if (tool === 'rect' || tool === 'move') rectD = { a: p, b: p, add: e.shiftKey }; else lassoD = { pts: [p], add: e.shiftKey };
      cv.setPointerCapture(e.pointerId); paint(); return;
    }
    if (e.button !== 0 && e.button !== 2) return;
    const erase = tool === 'erase' || (e.button === 2) !== swapBtn, c = erase ? [0, 0, 0, 0] : colour; // set 374 D1: ยางลบ = both buttons erase
    snapshot();
    if (!erase && tool === 'fill') { fill(p[0], p[1], c); dirty = true; palette(); syncUi(); paint(); return; }
    if (cutOn) cutPen = true; // set 374 G1: a pencil stroke = the chosen part
    stroke = { c, last: p }; stamp(p[0], p[1], c); dirty = true;
    cv.setPointerCapture(e.pointerId); syncUi(); paint();
  });
  cv.addEventListener('pointermove', (e) => {
    const p = at(e); hover = p; posEl.textContent = p ? `x ${p[0]}, y ${p[1]}` : '';
    if (picking && p) pick(p, true); // Space held: the colour under the pointer is taken right away (owner: no click needed)
    if (stroke && p) { walk(stroke.last, p, (x, y) => stamp(x, y, stroke.c)); stroke.last = p; }
    if (fdrag && float) { const q = atC(e); moveF(fdrag.x0 + q[0] - fdrag.p[0], fdrag.y0 + q[1] - fdrag.p[1]); }
    if (rectD) rectD.b = atC(e);
    if (dotD && p && sel?.[p[1] * W + p[0]] !== dotD.v) { const m = sel ? sel.slice() : new Uint8Array(W * H); m[p[1] * W + p[0]] = dotD.v; setSel(m); }
    if (lassoD) { const q = atC(e), l = lassoD.pts[lassoD.pts.length - 1]; if (q[0] !== l[0] || q[1] !== l[1]) lassoD.pts.push(q); }
    paint();
  });
  const endStroke = () => {
    if (stroke) { stroke = null; palette(); syncUi(); if (cutOn) { CUT.settle(); syncUi(); } }
    fdrag = null; dotD = null;
    if (rectD) { const d = rectD; rectD = null; setSel(d.a[0] === d.b[0] && d.a[1] === d.b[1] && !d.add ? null : rectMask(d.a, d.b, d.add)); paint(); } // a click = deselect
    if (lassoD) { const d = lassoD; lassoD = null; setSel(d.pts.length > 2 ? lassoMask(d.pts, d.add) : d.add ? sel : null); paint(); }
  };
  cv.addEventListener('pointerup', endStroke); cv.addEventListener('pointercancel', endStroke);
  cv.addEventListener('pointerleave', () => { hover = null; posEl.textContent = ''; paint(); });
  function onKey(e) {
    // Esc handled here: Chrome lets a dialog's cancel event block Esc only once per click, so a 2nd Esc would close the editor (and skip the unsaved-work question)
    if (e.type === 'keydown' && e.code === 'Escape') { onCancel(e); return; }
    if (e.target.closest?.('input, select, textarea')) return;
    if (e.code === 'Space') { e.preventDefault(); if (e.type === 'keydown' && !picking) { picking = true; if (hover) pick(hover, true); syncUi(); paint(); } if (e.type === 'keyup') { picking = false; syncUi(); paint(); } return; }
    if (e.type !== 'keydown') return;
    const k = e.code; // physical key: a Thai keyboard layout types ผ / ั on Z / Y
    const mod = e.ctrlKey || e.metaKey;
    if (mod && k === 'KeyZ' && !e.shiftKey) { e.preventDefault(); undo(); }
    else if (mod && (k === 'KeyY' || (k === 'KeyZ' && e.shiftKey))) { e.preventDefault(); redo(); }
    else if (cutOn && cur !== 'piece' && !CUT.isRail() && (k === 'Delete' || k === 'Backspace' || (mod && ['KeyC', 'KeyX', 'KeyA'].includes(k)))) { /* set 374: a cut tool is on — nothing is selected there */ }
    else if (mod && k === 'KeyC') { e.preventDefault(); copySel(); }
    else if (mod && k === 'KeyX') { e.preventDefault(); cutSel(); }
    else if (mod && k === 'KeyV') { e.preventDefault(); if (cutOn && cur !== 'piece' && !CUT.isRail()) CUT.rail('rect'); paste(); }
    else if (mod && k === 'KeyA') { e.preventDefault(); commitFloat(); if (!isSel()) tool = 'rect'; setSel(new Uint8Array(W * H).fill(1)); paint(); }
    else if ((k === 'Delete' || k === 'Backspace') && !float && sel) { e.preventDefault(); delSel(); }
    else if ((k === 'Enter' || k === 'NumpadEnter') && float) { e.preventDefault(); commitFloat(); }
    else if ((k === 'Enter' || k === 'NumpadEnter') && cur === 'piece') { e.preventDefault(); sendPiece(); }
    else if (cutOn && !mod && !float && cur !== 'piece' && ['Comma', 'Period', 'ArrowLeft', 'ArrowRight'].includes(k)) { e.preventDefault(); CUT.step(k === 'Comma' || k === 'ArrowLeft' ? -1 : 1); } // set 372c: in ตัดชิ้น ← → (and , .) = the cut panel's ◀ ▶, not the hidden editor's frame
    else if (fr && !mod && !float && ['Comma', 'Period', 'ArrowLeft', 'ArrowRight'].includes(k)) { e.preventDefault(); goFrame((bigK >= 0 ? bigK : fi) + (k === 'Comma' || k === 'ArrowLeft' ? -1 : 1)); } // owner set 262: ← → work like ◀ ▶
    else if (float && k.startsWith('Arrow')) { e.preventDefault(); const n = e.shiftKey ? 10 : 1, d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[k]; moveF(float.x + d[0] * n * (mirX ? -1 : 1), float.y + d[1] * n); paint(); }
  }
  const offPick = () => { if (picking) { picking = false; syncUi(); paint(); } };
  document.addEventListener('keydown', onKey); document.addEventListener('keyup', onKey); window.addEventListener('blur', offPick);
  const dlg = $('dlg');
  function cleanup() { if (skErrT) skRuns.ack.add(skErrT); if (isChar) skRuns.editor = false; clearTimeout(propT); prop = null; clearTimeout(spotT); spot = null; clearTimeout(skT); clearTimeout(playT); playT = -1; clearTimeout(bigT); bigK = -1; document.removeEventListener('keydown', onKey); document.removeEventListener('keyup', onKey); window.removeEventListener('blur', offPick); dlg.classList.remove('pxed-dlg'); dlg.removeEventListener('cancel', onCancel); }
  function close(force) { if (!force && mainDirty() && !confirm('ยังไม่ได้บันทึก ปิดแล้วงานที่แก้จะหาย ปิดเลยไหม')) return; cleanup(); dlg.close(); }
  function onCancel(e) { e.preventDefault(); if (!skBig.hidden) { skBig.hidden = true; return; } if (prop) { propCancel(); return; } if (spot) { spotOff(); return; } if (bigK >= 0) { bigStop(); return; } if (float) { cancelFloat(); return; } if (sel) { setSel(null); paint(); return; } if (cur === 'piece') { switchTo(homeK); return; } close(); } // Esc: drop the floating piece, then the selection, then leave the piece tab, then close (asks when there are changes)
  async function saveEdit(cutK = null) { // cutK (set 399 A1) = bake this cut work too: the picture first, then the frames, so the frames are the newer round
    saveB.disabled = true;
    if (cutOn) CUT.flush(); // set 374: a floating piece / last step of the cut page first
    let bake = null, picSaved = false;
    if (cutK !== null) {
      try {
        if (!cutOn) { if (cur === 'piece') switchTo('main'); commitFloat(); setSel(null); if (fr) { cutSheet = cutK === 'sheet'; cutSheetShow(); if (!cutSheet && fi !== cutK) goFrame(cutK); } cutOpen(); }
        bake = CUT.bake();
      } catch (e) { toast('บันทึกเป็นเฟรมไม่ได้: ' + e.message); syncUi(); return; }
    }
    switchTo('main'); // the piece tab is never saved by itself
    commitFloat();
    try {
      sg.putImageData(compose(), 0, 0); // visible layers merged into one picture (hidden layers are left out)
      let out = src;
      const doneFr = [];
      if (fr) {
        stash(); fdocs[fi] = docs.main;
        out = document.createElement('canvas'); out.width = img.naturalWidth; out.height = img.naturalHeight; const og = out.getContext('2d'); og.drawImage(img, 0, 0);
        fdocs.forEach((d, k) => { if (!d || !d.dirty) return; const [x, y] = sheetFrame(img, r.meta, k); sg.putImageData(composeL(d.layers), 0, 0); og.clearRect(x, y, W, H); og.drawImage(src, x, y); doneFr.push(k + 1); });
      }
      const blob = await new Promise((ok) => out.toBlob(ok, 'image/png'));
      const q = new URLSearchParams({ item: it.id, slot: r.slot, name: (r.orig || r.slot).replace(/\.\w+$/, '') + '_edit.png' }); // newest upload = ★ used (owner: use the edit right away)
      if (it.kind === 'character') q.set('form', String(r.form || ui.form));
      if (r.slot === 'cut' && r.from) q.set('from', r.from);
      if (r.move) q.set('move', r.move);
      // owner A2 (set 351): a ทำตามขั้น save is starred too, like every other save (set 312 had saved it unstarred → owner saw 'saved but no ★')
      hub = await api('/api/upload?' + q, { method: 'POST', body: blob });
      const nr = hub.items[it.id].rounds.at(-1);
      if (nr && fr) nr.meta = { ...r.meta }; // same frames layout, ms and ไป-กลับ
      if (nr) { if (dsTouched) nr.dstep = dsStep; nr.note = (fr ? `แก้พิกเซลเฟรม ${doneFr.join(', ')} บนเว็บ จาก ` : dsTouched ? `ทำตามขั้น ถึงขั้น ${dsStep} จาก ` : 'แก้พิกเซลบนเว็บ จาก ') + fmtDate(r.t); if (r.flip) nr.flip = true; if (r.iconPad) { nr.iconPad = r.iconPad; if (r.iconOpen) nr.iconOpen = r.iconOpen; if (r.iconN) nr.iconN = r.iconN; } await save(); ui.sel = r.slot === 'cut' || r.slot === 'icon' ? ui.sel : nr.id; }
      picSaved = true;
      if (bake) { const cr = await bake.save(); dirty = false; toast('บันทึกภาพและเฟรมแล้ว ใช้ภาพนี้แทนแล้ว ส่วนเฟรมยังไม่ติดดาว'); close(true); ui.step = 'frames'; ui.form = r.form || 1; ui.sel = cr.id; render(); return; }
      dirty = false; toast(dsTouched ? `บันทึกเป็นรอบใหม่แล้ว (ขั้น ${dsStep}/6) ใช้ภาพนี้แทนแล้ว เปิดรอบนี้เพื่อทำขั้นต่อ` : 'บันทึกแล้ว ใช้ภาพนี้แทนแล้ว (ภาพเดิมยังอยู่ในรายการ กด "ใช้รอบนี้" เพื่อกลับไปใช้)'); close(true); render();
    } catch (e) { toast((picSaved ? 'บันทึกภาพแล้ว แต่บันทึกเฟรมไม่ได้ กด "บันทึกเป็นเฟรม" ในหน้าตัดชิ้นอีกครั้ง: ' : 'บันทึกไม่ได้: ') + e.message); saveB.disabled = false; }
  }
  function zoomTo(nz) { // keep the middle of what you were looking at in the middle
    const st = stageEl, cx = (st.scrollLeft + st.clientWidth / 2) / (st.scrollWidth || 1), cy = (st.scrollTop + st.clientHeight / 2) / (st.scrollHeight || 1);
    z = Math.max(1, Math.min(24, nz)); syncUi(); paint();
    st.scrollLeft = cx * st.scrollWidth - st.clientWidth / 2; st.scrollTop = cy * st.scrollHeight - st.clientHeight / 2;
  }
  // frame bar + player (only when editing a frames sheet)
  const titleEl = h('h3', { style: 'margin:0' }, `แก้พิกเซล · ${it.id} · ${W}×${H}`);
  const frBtns = fr ? Array.from({ length: nFr }, (_, k) => h('button', { 'data-k': String(k), title: `เฟรม ${k + 1}`, onclick: () => goFrame(k) }, String(k + 1))) : [];
  const onionSw = h('button', { class: 'switch', role: 'switch', title: 'เห็นเฟรมก่อนหน้าจางๆ ใต้ภาพที่กำลังแก้', onclick: () => { onion = !onion; syncUi(); paint(); } }, h('span', { class: 'knob' }), 'เงาเฟรมก่อนหน้า');
  const bigB = h('button', { class: 'primary pxed-bigplay', title: 'เล่นทุกเฟรมบนภาพนี้ · คลิกภาพ / หยุด / Esc = หยุดที่เฟรมนั้นแล้วแก้ต่อ', onclick: () => bigPlay() }, '▶ เล่น');
  const step = (dk) => goFrame((bigK >= 0 ? bigK : fi) + dk);
  const frBar = fr ? h('div', { class: 'row pxed-frbar' },
    h('span', { class: 'seg' }, h('button', { title: 'เฟรมก่อน (← หรือ ,)', 'aria-label': 'เฟรมก่อน', onclick: () => step(-1) }, '◀'), h('button', { title: 'เฟรมถัดไป (→ หรือ .)', 'aria-label': 'เฟรมถัดไป', onclick: () => step(1) }, '▶')),
    bigB, h('span', { class: 'seg pxed-frs' }, frBtns), onionSw,
    h('span', { class: 'small dim' }, 'จุดส้ม = เฟรมที่แก้แล้ว · บันทึกครั้งเดียวได้ทุกเฟรม')) : null;
  const playCv = h('canvas', { class: 'pxed-play' + (mirrorOf(r) ? ' flipx' : ''), 'aria-label': 'เล่นทุกเฟรม' });
  const playB = h('button', { onclick: () => { playOn = !playOn; syncUi(); if (playOn) tick(); } }, '⏸ หยุด');
  const playBox = fr ? h('div', { class: 'pxed-playbox' }, h('div', { class: 'lbl' }, `เล่นทุกเฟรม (${r.meta.ms || 150} ms)`), playCv, h('div', { class: 'row' }, playB)) : null;
  function tick() {
    if (!fr || playT < 0) return; clearTimeout(playT);
    const seq = frameSeq(r.meta), k = seq[playStep % seq.length], im = frameImg(k), pz = Math.max(1, Math.floor(Math.min(180 / W, 180 / H)));
    playCv.width = W * pz; playCv.height = H * pz;
    const t = document.createElement('canvas'); t.width = W; t.height = H; t.getContext('2d').putImageData(im, 0, 0);
    const g = playCv.getContext('2d'); g.imageSmoothingEnabled = false; g.clearRect(0, 0, playCv.width, playCv.height); g.drawImage(t, 0, 0, W * pz, H * pz);
    if (playOn) { playStep++; playT = setTimeout(tick, holdMs(Math.max(30, r.meta.ms || 150), (playStep - 1) % seq.length)); }
  }
  const zoomBtns = h('span', { class: 'seg' }, h('button', { 'aria-label': 'ซูมออก', onclick: () => zoomTo(z - 1) }, '−'), h('button', { 'aria-label': 'ซูมเข้า', onclick: () => zoomTo(z + 1) }, '+'));
  // ---- set 312 "ทำตามขั้น" (claude/archive/plan-hub-derek-steps.md · Derek Yu basics order; replaces the set 310 step check): third column of the editor.
  // Every step works on the picture being edited; the ★ still of this form is only the reference (line art · colour ramps · light and dark).
  // Program actions propose → blink on the stage → accept (one undo step); only ★ colours + one extra selout shade. Save as usual = new round + `dstep`.
  const DSX = PXC.ds, LX = mirX ? -0.55 : 0.55; // light from top-front in what the screen shows (a mirrored file gets it from the other side)
  const DS = [
    { n: 1, short: 'เส้น', name: 'แปลงเป็นเส้น', hint: 'โปรแกรมวาดเส้นดำจากภาพ ★ (ขอบนอก + เส้นด้านใน + ขอบระหว่างสีที่ต่างกันชัด หนา 1 เม็ด) แทนภาพที่แก้อยู่ เลื่อนปุ่มน้อย ↔ มาก ดูเส้นกะพริบบนภาพ กดรับ แล้วแก้หรือเติมเส้นเองด้วยดินสอ' },
    { n: 2, short: 'เก็บเส้น', name: 'เก็บเส้น', hint: 'กดครั้งเดียว: ลบเม็ดลอยและเม็ดมุมซ้อน (เส้นหนาเป็นมุม L) ทันที แล้วชี้จุดที่เส้นหยักทีละจุด รับหรือข้ามเอง บางจุดตั้งใจให้หยัก เช่น คิ้ว เขา' },
    { n: 3, short: 'สีพื้น', name: 'ลงสีพื้น', hint: 'เทสีเรียบทีละส่วนด้วยถังเท ใช้สีกลาง (ช่องมีกรอบ) ของแต่ละกลุ่มสี ยังไม่ต้องลงเงา' },
    { n: 4, short: 'เงา', name: 'ลงเงา', hint: 'แสงมาจากด้านบน-หน้า ดูลูกบอลเป็นแบบ: เข้ม กลาง สว่าง จุดสว่าง และเงาตกพื้น กด "ลอกเงาจากภาพเดิม" เพื่อได้ร่างเงาจากภาพ ★ แล้วแก้ต่อเอง' },
    { n: 5, short: 'AA', name: 'AA ในตัว', hint: 'มุมด้านในที่เส้นหักเป็นมุม: ใส่สีเข้มขึ้น 1 ขั้นตรงมุมให้เส้นดูนุ่ม ไม่ทำที่ขอบนอก เพราะไม่รู้ว่าพื้นหลังสีอะไร' },
    { n: 6, short: 'selout', name: 'Selout', hint: 'เส้นด้านในเป็นสีเข้มของส่วนนั้น ขอบนอกฝั่งที่โดนแสงเป็นสีเข้มสุดของส่วนนั้น ด้านหลังและด้านล่างคงดำ แล้วใส่จุดสว่างจากภาพเดิม (ตา จมูก ประกาย)' },
  ];
  const okStep = (v) => Number.isInteger(v) && v >= 1 && v <= DS.length;
  let dsStep = okStep(r.dstep) ? r.dstep : 1, dsTouched = okStep(r.dstep), // touched = a ทำตามขั้น round (opened from one, or a program action / the bucket button used) → saved with dstep + step note (starred like any save, set 351)
    ghost = okStep(r.dstep), starPx = null, starCv = null, R = null, starMsg = 'กำลังเปิดภาพ ★…';
  const W0 = W, H0 = H; // the real picture's size (the piece tab swaps W/H)
  const dsTabs = h('div', { class: 'ds-steps', role: 'tablist', 'aria-label': 'ขั้น' });
  const dsTitle = h('h5', {}), dsCount = h('span', { class: 'small dim' }), dsHint = h('p', { class: 'small ds-hint' }), dsAct = h('div', { class: 'ds-act' }), dsExtra = h('div', { class: 'ds-extra' });
  const dsMsg = h('p', { class: 'small ds-msg', hidden: true }), dsProp = h('div', { class: 'ds-prop', hidden: true, role: 'group', 'aria-label': 'ข้อเสนอ' }), dsNav = h('div', { class: 'row nowrap ds-nav' });
  const ghostSw = h('button', { class: 'switch', role: 'switch', title: 'ภาพนิ่ง ★ จางๆ ข้างหลังภาพที่แก้ ใช้ดูเป็นแบบ (ไม่ถูกบันทึก)', onclick: () => { ghost = !ghost; dsDraw(); paint(); } }, h('span', { class: 'knob' }), 'ภาพ ★ จางๆ ข้างหลัง');
  // ---- set 313 H1 + D2: line sketch box beside the picture in every step (full-size picture, never pixel-scaled) + "ร่างด้วย GPT"
  // sketch = newest `sketch` round of this form (by gpt or the owner's upload); shown facing like the ★ layer (hub flip); click = big view
  const isChar = it.kind === 'character', skForm = r.form || 1;
  let skOn = true; try { skOn = localStorage.getItem('pxedSketch') !== '0'; } catch { /* storage off */ }
  let sk = { can: false, why: 'กำลังเช็กว่าเครื่องนี้มี Codex ไหม…', job: {} }, skT = 0, skErrT = null; // skErrT = the failed run shown in this editor (D1: not again after close)
  const skOf = () => it.rounds.filter((x) => x.slot === 'sketch' && !x.archived && (x.form || 1) === skForm && isImage(x.file)).sort((a, b) => String(a.t || '').localeCompare(String(b.t || ''))).pop() || null;
  const skImg = h('img', { class: 'pxed-skimg' + (mirX ? ' flipx' : ''), alt: 'ภาพร่างเส้น' }), skBigImg = h('img', { class: 'pxed-skbigimg' + (mirX ? ' flipx' : ''), alt: 'ภาพร่างเส้น ขยาย' });
  const skBig = h('div', { class: 'pxed-skbig', hidden: true, role: 'dialog', 'aria-label': 'ภาพร่างเส้น ขยาย · คลิกหรือ Esc = ปิด', onclick: () => { skBig.hidden = true; } }, skBigImg);
  const skEmpty = h('p', { class: 'small pxed-skempty' }, 'ยังไม่มีภาพร่างของร่างนี้ · กด "ร่างด้วย GPT" หรืออัปโหลดภาพร่างเอง');
  const skPaper = h('button', { class: 'pxed-skpaper', title: 'คลิก = ดูภาพใหญ่', onclick: () => { if (!skOf()) return; skBigImg.src = skImg.src; skBig.hidden = false; } }, skImg, skEmpty);
  const skInfo = h('p', { class: 'small dim pxed-skinfo' }), skState = h('p', { class: 'small pxed-skstate', role: 'status' });
  const skFile = h('input', { type: 'file', accept: 'image/png,image/jpeg,image/webp', hidden: true, onchange: (e) => { const f = e.target.files[0]; e.target.value = ''; if (f) skUpload(f); } });
  const skStyleFile = h('input', { type: 'file', accept: 'image/png', hidden: true, onchange: (e) => { const f = e.target.files[0]; e.target.value = ''; if (f) skStyle(f); } });
  const skGptB = h('button', { class: 'primary', onclick: () => skGpt() }, 'ร่างด้วย GPT');
  const skBox = h('aside', { class: 'pxed-sk', 'aria-label': 'ภาพร่างเส้น', hidden: !isChar || !skOn },
    h('div', { class: 'row nowrap pxed-skhead' }, h('h4', {}, 'ภาพร่างเส้น'), h('span', { class: 'sp' }), h('button', { class: 'ghost', title: 'ซ่อนกล่องนี้ (เปิดอีกครั้งที่สวิตช์ในแผงทำตามขั้น)', 'aria-label': 'ซ่อนภาพร่าง', onclick: () => skSet(false) }, '✕')),
    skPaper, skInfo, skState,
    h('div', { class: 'row pxed-skacts' }, skGptB, h('button', { onclick: () => skFile.click() }, 'อัปโหลดภาพร่าง'), skFile),
    h('button', { class: 'ghost small pxed-skstyle', title: 'ภาพเส้นของคุณที่ส่งไปพร้อมภาพ ★ ให้ GPT เลียนแบบลายเส้น (PNG)', onclick: () => skStyleFile.click() }, 'เปลี่ยนภาพแบบลายเส้น'), skStyleFile);
  const skSw = h('button', { class: 'switch', role: 'switch', hidden: !isChar, title: 'กล่องภาพร่างเส้นข้างภาพที่แก้ (จำไว้ทุกครั้งที่เปิด)', onclick: () => skSet(!skOn) }, h('span', { class: 'knob' }), 'ภาพร่างเส้นข้างภาพ');
  function skSet(on) { skOn = on; try { localStorage.setItem('pxedSketch', on ? '1' : '0'); } catch { /* storage off */ } skDraw(); layoutPanels(); }
  function skDraw() {
    skBox.hidden = !isChar || !skOn;
    skSw.classList.toggle('is-on', skOn); skSw.setAttribute('aria-checked', String(skOn));
    const s = skOf(), run = sk.job.state === 'run', mine = sk.job.item === it.id && sk.job.form === skForm;
    if (s) { const u = fileUrl(s.file); if (skImg.getAttribute('src') !== u) skImg.src = u; }
    skImg.hidden = !s; skEmpty.hidden = !!s;
    skInfo.textContent = s ? `${s.by === 'gpt' ? 'GPT' : 'อัปโหลดเอง'} · ${fmtDate(s.t)} · ร่าง ${skForm}` : '';
    const err = !run && sk.job.state === 'error' && mine && skRuns.mine.has(sk.job.t) && !skRuns.ack.has(sk.job.t); // set 348 D1: only the run this page started, until the editor closes
    if (err) skErrT = sk.job.t;
    skState.textContent = run ? (mine ? `GPT กำลังทำ: ${sk.job.step || ''}` : `GPT กำลังร่างให้ ${sk.job.item} อยู่ รอให้เสร็จก่อน`) : err ? 'ร่างไม่สำเร็จ: ' + sk.job.msg : !sk.can ? sk.why : '';
    skState.classList.toggle('bad', err);
    skGptB.disabled = !sk.can || run;
    skGptB.title = sk.can ? `ส่งภาพ ★ ร่าง ${skForm} + ภาพแบบลายเส้นไป OpenAI (Codex ${sk.ver}) · ใช้โควตา ChatGPT` : sk.why;
  }
  async function skPoll() {
    clearTimeout(skT);
    if (!dlg.open || !skBox.isConnected) return;
    const was = sk.job.state;
    try { sk = await api('/api/sketch'); } catch { sk = { can: false, why: 'เช็ก Codex ไม่ได้ (เซิร์ฟเวอร์คลังงานรุ่นเก่า? ปิดแล้วเปิด npm run assets ใหม่)', job: {} }; }
    await skSeen(was);
    if (sk.job.state === 'run') skT = setTimeout(skPoll, 2000);
  }
  async function skSeen(was) { // a finished run of this page: the round lands in place (F1, keeps `it` and unsaved pixel edits), the result shows once
    const j = sk.job, fresh = skRuns.mine.has(j.t) && !skRuns.seen.has(j.t);
    if (j.state !== 'run' && fresh) skRuns.seen.add(j.t);
    if ((was === 'run' || fresh) && j.state === 'done' && (await skLand(j))) toast(j.item === it.id ? 'GPT ร่างเส้นเสร็จแล้ว' : `GPT ร่างเส้นให้ ${j.item} เสร็จแล้ว`);
    skDraw();
  }
  async function skGpt() {
    if (!confirm(`ส่งภาพไป OpenAI · ใช้โควตา ChatGPT\n\nภาพที่ส่ง: ภาพนิ่ง ★ ร่าง ${skForm} ของ ${it.id} (ขยาย ×16 บนพื้นขาว) + ภาพแบบลายเส้นของคุณ\nใช้เวลาราว 2–4 นาที ระหว่างนั้นแก้ภาพต่อได้\n\nส่งเลยไหม?`)) return;
    try { sk.job = await api(`/api/sketch?item=${encodeURIComponent(it.id)}&form=${skForm}`, { method: 'POST' }); } catch (e) { toast(e.message); return; }
    skRuns.mine.add(sk.job.t); skWatchT = setTimeout(skWatch, 3000); // F2: the page watches on after the editor closes
    skDraw(); skT = setTimeout(skPoll, 2000);
  }
  async function skUpload(f) {
    const q = new URLSearchParams({ item: it.id, slot: 'sketch', name: f.name, form: String(skForm) });
    try { await flushSave(); adoptHub(await api('/api/upload?' + q, { method: 'POST', body: f })); } // F1: the whole server copy, in place
    catch (e) { toast('อัปโหลดไม่ได้: ' + e.message); return; }
    toast('เก็บภาพร่างแล้ว'); skDraw();
  }
  async function skStyle(f) {
    try { await flushSave(); adoptHub(await api('/api/sketchstyle', { method: 'POST', body: f })); }
    catch (e) { toast('เปลี่ยนภาพแบบไม่ได้: ' + e.message); return; }
    toast('เปลี่ยนภาพแบบลายเส้นแล้ว · ใช้กับการร่างด้วย GPT ครั้งถัดไป');
  }
  const dsBox = h('aside', { class: 'pxed-ds', 'aria-label': 'ทำตามขั้น' },
    h('div', { class: 'row nowrap ds-top' }, h('h4', {}, 'ทำตามขั้น'), h('span', { class: 'sp' }), dsCount),
    dsTabs, h('div', { class: 'ds-body' }, dsTitle, dsHint, dsMsg, dsAct, dsProp, dsExtra), ghostSw, dsNav);
  function sumOf(dd) { let s = (fi + 1) * 7919; for (let i = 0; i < dd.length; i++) s = (s * 31 + dd[i]) | 0; return s + ':' + W + 'x' + H; }
  async function dsStar() { // the ★ still of this form (art-style V2.7: its colours are the only ones the helpers use)
    try {
      const sp = it.kind === 'character' ? usedPic(it, r.form || 1) : null;
      if (!sp || !isImage(sp.file)) starMsg = 'ร่างนี้ยังไม่มีภาพนิ่ง ★ ขั้นที่ใช้ภาพ ★ จึงยังกดไม่ได้';
      else {
        const si = await loadImg(sp.file), sw = si.naturalWidth, sh = si.naturalHeight;
        if (sw * sh > 256 * 256) starMsg = `ภาพ ★ ${sw}×${sh} ไม่ใช่ภาพพิกเซล ใช้เป็นแบบไม่ได้`;
        else {
          const px = pxPixels(si, 0, 0, sw, sh, false); R = DSX.ramps(px, sw, sh);
          if (sw === W0 && sh === H0) { starPx = px; starCv = document.createElement('canvas'); starCv.width = sw; starCv.height = sh; starCv.getContext('2d').putImageData(new ImageData(new Uint8ClampedArray(px), sw, sh), 0, 0); starMsg = ''; }
          else starMsg = `ภาพ ★ ${sw}×${sh} ไม่เท่าภาพนี้ ${W0}×${H0} ใช้ได้แค่กลุ่มสี (ขั้น 3–6 ส่วนที่ไม่ลอกจากภาพเดิม)`;
        }
      }
    } catch { starMsg = 'เปิดภาพ ★ ไม่ได้'; }
    dsDraw(); paint();
  }
  function dsReady(need) { // 'star' = same-size ★ pixels · 'ramps' = ★ colour groups
    if (cur === 'piece') { toast('กลับไปแท็บภาพจริงก่อน'); return null; }
    if (bigK >= 0) bigStop();
    commitFloat(); setSel(null); propCancel(true);
    if (need === 'star' && !starPx) { toast(starMsg || 'ยังไม่มีภาพ ★'); return null; }
    if (need === 'ramps' && !R) { toast(starMsg || 'ยังไม่มีกลุ่มสีจากภาพ ★'); return null; }
    return compose();
  }
  function dsGo(n) { dsStep = n; propCancel(true); dsDraw(); paint(); }
  // proposals: pts = [{x, y, set: moves}] · per = point by point (yellow ring = point in focus) · all = "รับทั้งหมด" allowed · redo = list again after a point is taken
  function propOpen(text, pts, o = {}) {
    if (!pts.length || !pts.some((p) => p.set.length || o.per)) { toast(o.none || 'ไม่มีจุดให้แก้'); dsDraw(); return; }
    prop = { text, pts, per: !!o.per, all: o.all !== false, redo: o.redo || null, after: o.after || null, i: 0, skip: new Set(), base: sumOf(compose().data) };
    propOn = true; dsDraw(); propBlink(); if (prop.per) propGo(0);
  }
  function propBlink() { clearTimeout(propT); if (!prop) return; propOn = !propOn; paint(); propT = setTimeout(propBlink, 450); }
  function propCancel(quiet) { if (!prop) return; prop = null; clearTimeout(propT); if (!quiet) { dsDraw(); paint(); } }
  function applyMoves(ms) { // into the picture being edited, one undo step; layers: the visible pixel on top changes, a removal clears every visible layer
    if (!ms.length) return true;
    // set 348 F6: never into a hidden layer (hidden layers are left out on save) → the chosen layer if visible, else the top visible one
    const vis = layers ? (layers[act].vis ? layers[act] : [...layers].reverse().find((l) => l.vis)) : null;
    if (layers && !vis) { toast('ทุกเลเยอร์ถูกซ่อนอยู่ เปิดตาเลเยอร์ก่อนรับ'); return false; }
    snapshot();
    for (const m of ms) {
      const i = px(m.x, m.y);
      if (!layers) { setPx(m.x, m.y, m.to); continue; }
      if (!m.to[3]) { for (const l of layers) if (l.vis) l.data.data.fill(0, i, i + 4); continue; }
      let L = vis; for (let k = layers.length - 1; k >= 0; k--) if (layers[k].vis && layers[k].data.data[i + 3]) { L = layers[k]; break; }
      L.data.data.set(m.to, i);
    }
    dirty = true; dsTouched = true; palette(); syncUi();
    return true;
  }
  const openPts = () => prop.pts.map((p, k) => k).filter((k) => !prop.skip.has(k));
  function propNext(from, dir) { // the next point that is not skipped (dir 0 = this one if it is free)
    const n = prop.pts.length;
    for (let s = 0; s < n; s++) { const k = (((from + (dir ? dir * (s + 1) : s)) % n) + n) % n; if (!prop.skip.has(k)) return k; }
    return from;
  }
  function propAccept(which) { // 'all' = every open point that has a fix · 'one' = the point in focus
    if (!prop) return;
    if (cur === 'piece') { toast('กลับไปแท็บภาพจริงก่อน'); return; } // set 348 F4: the proposal belongs to the picture, never to the piece
    const take = (which === 'one' ? [prop.i] : openPts()).filter((k) => !prop.skip.has(k) && prop.pts[k].set.length);
    if (!take.length) return;
    if (!applyMoves(take.flatMap((k) => prop.pts[k].set))) return;
    const after = prop.after;
    if (which === 'one' && prop.per) {
      const gone = take[0], skipXY = new Set([...prop.skip].map((k) => prop.pts[k].x + ',' + prop.pts[k].y));
      if (prop.redo) { prop.pts = prop.redo(compose()); prop.skip = new Set(prop.pts.map((p, k) => (skipXY.has(p.x + ',' + p.y) ? k : -1)).filter((k) => k >= 0)); }
      else { prop.pts.splice(gone, 1); prop.skip = new Set([...prop.skip].map((k) => (k > gone ? k - 1 : k))); }
      if (!openPts().length) prop = null;
      else { prop.i = propNext(Math.min(gone, prop.pts.length - 1), 0); prop.base = sumOf(compose().data); }
    } else prop = null;
    if (after) after();
    toast(which === 'one' ? 'รับจุดนี้แล้ว (ย้อนได้ด้วย Ctrl+Z)' : `รับแล้ว · ยังไม่บันทึก กด "บันทึกและใช้เลย" เมื่อพอใจ`);
    if (!prop) clearTimeout(propT);
    paint(); dsDraw();
  }
  function propSkip() { if (!prop) return; prop.skip.add(prop.i); if (!openPts().length) { propCancel(); return; } prop.i = propNext(prop.i, 1); dsDraw(); paint(); }
  function propGo(dir) {
    if (!prop) return; prop.i = propNext(prop.i, dir); dsDraw(); paint();
    const m = prop.pts[prop.i], st = stageEl; if (!m) return;
    const sx = (isMir() ? W - 1 - m.x : m.x) * z, sy = m.y * z;
    if (sx < st.scrollLeft || sx > st.scrollLeft + st.clientWidth - z || sy < st.scrollTop || sy > st.scrollTop + st.clientHeight - z) st.scrollTo(sx - st.clientWidth / 2, sy - st.clientHeight / 2);
  }
  const whole = (ms) => (ms.length ? [{ x: ms[0].x, y: ms[0].y, set: ms }] : []);
  const jagText = (p) => (p.kind === 'nub' ? 'เม็ดนูนบนเส้นตรง → ย้ายกลับเข้าแนวเส้น' : `ช่วงเส้น ${p.runs} ไม่สม่ำเสมอ` + (p.set.length ? ' → เสนอจัดช่วงใหม่' : ' · แก้อัตโนมัติไม่ได้ แก้เองด้วยดินสอหรือกดข้าม'));
  const ACT = {
    1: [['แปลงเป็นเส้น', () => lnPropose()]],
    2: [['เก็บเส้น', () => {
      const im = dsReady(); if (!im) return;
      const c = DSX.clean(im.data, W, H); if (c.moves.length) applyMoves(c.moves);
      const J = DSX.jaggies(compose().data, W, H);
      toast(`ลบเม็ดลอย ${c.speck} · เม็ดมุมซ้อน ${c.corner} (ย้อนได้ Ctrl+Z) · เส้นหยัก ${J.length} จุด`);
      if (J.length) propOpen(`เส้นหยัก ${J.length} จุด`, J, { per: true, all: false, redo: (img) => DSX.jaggies(img.data, W, H) }); else { paint(); dsDraw(); }
    }]],
    3: [['ใช้ถังเท', () => { if (cur === 'piece') { toast('กลับไปแท็บภาพจริงก่อน'); return; } setTool('fill'); syncUi(); dsTouched = true; toast('ถังเท: คลิกในช่องที่ล้อมด้วยเส้น'); }]],
    4: [['ลอกเงาจากภาพเดิม', () => { const im = dsReady('star'); if (!im || !R) return; propOpen('ร่างเงาจากภาพ ★ (แต่ละเม็ดใช้เฉดของกลุ่มสีตัวเอง)', whole(DSX.copyShade(im.data, starPx, W, H, R)), { none: 'ยังไม่มีสีพื้นให้ลงเงา (ทำขั้น 3 ก่อน) หรือเงาตรงกับภาพเดิมแล้ว' }); }]],
    5: [['หามุมให้ AA', () => { const im = dsReady('ramps'); if (!im) return; propOpen('มุมด้านใน: สีเข้มขึ้น 1 ขั้น', DSX.aa(im.data, W, H, R), { per: true, none: 'ไม่พบมุมด้านในที่ใส่ AA ได้' }); }]],
    6: [['ร่าง selout', () => { const im = dsReady('ramps'); if (!im) return; propOpen('เส้นด้านในเป็นสีเข้มของส่วนนั้น · ขอบฝั่งโดนแสงเป็นสีเข้มสุด', whole(DSX.selout(im.data, W, H, R, LX)), { none: 'ไม่มีเส้นดำติดกับสีของภาพ ★ (ทำขั้น 3–4 ก่อน)' }); }],
      ['ใส่จุดสว่างจากภาพเดิม', () => { const im = dsReady('star'); if (!im || !R) return; propOpen('จุดสว่างที่สุดของภาพ ★ (ตา จมูก ประกาย)', whole(DSX.highlights(im.data, starPx, W, H, R)), { none: 'จุดสว่างตรงกับภาพ ★ แล้ว' }); }]],
  };
  const swatch = (c, mid) => h('button', { class: 'pxed-sw' + (mid ? ' ds-mid' : ''), title: hex(c) + (mid ? ' · สีกลาง (สีพื้นที่แนะนำ)' : ''), 'aria-label': 'สี ' + hex(c) + (mid ? ' สีกลาง' : ''), style: `--sw:${hex(c)}`, onclick: () => setColour([c[0], c[1], c[2], 255]) });
  // set 313 G1: step 1 line slider น้อย → มาก (stops = PXC.ds.lineStops, default น้อย); moving it re-proposes at once (blinks), รับ = one undo step
  let lnStops = null, lnLv = 0;
  const lnTxt = h('span', { class: 'small dim ds-lnval' });
  const lnIn = h('input', { type: 'range', min: '0', max: '0', step: '1', value: '0', class: 'ds-lnrange', 'aria-label': 'จำนวนเส้น น้อย ถึง มาก',
    oninput: (e) => { lnLv = Number(e.target.value) || 0; lnShow(); lnPropose(true); } });
  function lnShow() {
    const n = lnStops ? lnStops.length : 0; lnIn.max = String(Math.max(0, n - 1)); lnIn.value = String(lnLv); lnIn.disabled = !n || cur === 'piece';
    lnTxt.textContent = n ? `ระดับ ${lnLv + 1}/${n} · เส้น ${lnStops[lnLv].n} เม็ด` : 'ต้องมีภาพ ★ ขนาดเท่าภาพนี้';
  }
  function lnPropose(quiet) {
    const im = dsReady('star'); if (!im) return;
    if (!lnStops) { lnStops = DSX.lineStops(starPx, W, H); lnLv = Math.min(lnLv, lnStops.length - 1); lnShow(); }
    const s = lnStops[lnLv];
    propOpen(`เส้นจากภาพ ★ ระดับ ${lnLv + 1}/${lnStops.length} แทนภาพที่แก้อยู่`, whole(DSX.diffMoves(im.data, s.d, W, H)), { none: quiet ? 'ระดับนี้ตรงกับภาพที่แก้อยู่แล้ว' : 'ภาพนี้เป็นเส้นระดับนี้อยู่แล้ว', after: () => { ghost = true; } });
  }
  function dsExtraFor(n) {
    if (n === 1) {
      if (starPx && !lnStops) { lnStops = DSX.lineStops(starPx, W0, H0); lnLv = 0; }
      lnShow();
      return [h('div', { class: 'lbl' }, 'จำนวนเส้น'), h('div', { class: 'ds-ln' }, h('span', { class: 'small' }, 'น้อย'), lnIn, h('span', { class: 'small' }, 'มาก')), lnTxt];
    }
    if (!R) return [];
    if (n === 3) return [h('div', { class: 'lbl' }, 'กลุ่มสีจากภาพ ★ (มืด → สว่าง)'), ...R.map((rp) => h('div', { class: 'ds-ramp' }, ...rp.tones.map((c, j) => swatch(c, j === rp.mid))))];
    if (n === 4) {
      return [h('div', { class: 'lbl' }, 'ลูกบอลแบบ (ลูกละกลุ่มสี)'), h('div', { class: 'ds-balls' }, ...R.map((rp) => {
        const b = DSX.ball(rp, 7, 0.55), c = h('canvas', { width: b.W, height: b.H, class: 'ds-ball', 'aria-label': 'ลูกบอลลงเงา' });
        c.getContext('2d').putImageData(new ImageData(b.d, b.W, b.H), 0, 0); return c;
      })), h('div', { class: 'lbl' }, 'เฉดของแต่ละกลุ่ม + เฉดเข้มพิเศษสำหรับ selout (ขีดซ้าย)'),
      ...R.map((rp) => h('div', { class: 'ds-ramp' }, h('span', { class: 'ds-extra-sw' }, swatch(rp.extra, false)), ...rp.tones.map((c) => swatch(c, false))))];
    }
    if (n === 6) return [h('div', { class: 'lbl' }, 'เฉดเข้มพิเศษ (เส้นด้านใน)'), h('div', { class: 'ds-ramp' }, ...R.map((rp) => swatch(rp.extra, false)))];
    return [];
  }
  let dsExtraN = 0;
  function dsDraw() {
    const st = DS[dsStep - 1];
    dsTabs.replaceChildren(...DS.map((s) => { const on = s.n === dsStep; return h('button', { class: 'ds-step' + (on ? ' on' : ''), role: 'tab', 'aria-selected': String(on), title: `ขั้น ${s.n} ${s.name}`, onclick: () => dsGo(s.n) }, h('b', {}, String(s.n)), h('span', {}, s.short)); }));
    dsCount.textContent = `ขั้น ${dsStep}/${DS.length}`;
    dsTitle.textContent = `${st.n}. ${st.name}`; dsHint.textContent = st.hint;
    const needStar = dsStep === 1 || dsStep === 4 || dsStep === 6, needR = dsStep >= 3;
    const msg = cur === 'piece' ? 'ทำตามขั้นได้เฉพาะภาพจริง (กลับไปแท็บภาพจริง)' : (needStar && !starPx) || (needR && !R) ? starMsg : '';
    dsMsg.textContent = msg; dsMsg.hidden = !msg;
    dsAct.replaceChildren(...ACT[dsStep].map(([l, fn], k) => h('button', { class: k ? '' : 'primary', disabled: !!prop || cur === 'piece', onclick: fn }, l)));
    if (dsExtraN !== dsStep * 10 + (R ? 1 : 0) + (starPx ? 2 : 0)) { dsExtraN = dsStep * 10 + (R ? 1 : 0) + (starPx ? 2 : 0); dsExtra.replaceChildren(...dsExtraFor(dsStep)); }
    if (dsStep === 1) lnShow();
    dsProp.hidden = !prop;
    if (prop) {
      const left = openPts().length, p = prop.pts[prop.i], fix = prop.pts.filter((q, k) => !prop.skip.has(k) && q.set.length).length;
      dsProp.replaceChildren(...[h('b', {}, prop.text),
        h('span', { class: 'small dim' }, prop.per ? `จุดที่ ${prop.i + 1}/${prop.pts.length} = กรอบเหลือง · เหลือ ${left} จุด · กะพริบ = หลังรับ ↔ ตอนนี้` : `${prop.pts[0].set.length} เม็ด กะพริบบนภาพ (หลังรับ ↔ ตอนนี้) · ภาพยังไม่เปลี่ยนจนกว่าจะกดรับ`),
        prop.per && p && p.kind ? h('span', { class: 'small' }, jagText(p)) : null,
        prop.per ? h('div', { class: 'row ds-proprow' }, h('button', { 'aria-label': 'จุดก่อน', onclick: () => propGo(-1) }, '‹'), h('button', { 'aria-label': 'จุดถัดไป', onclick: () => propGo(1) }, '›'),
          h('button', { class: 'primary', disabled: !(p && p.set.length), onclick: () => propAccept('one') }, 'รับจุดนี้'), h('button', { class: 'ghost', onclick: () => propSkip() }, 'ข้าม')) : null,
        h('div', { class: 'row ds-proprow' }, prop.per && !prop.all ? null : h('button', { class: prop.per ? '' : 'primary', onclick: () => propAccept('all') }, prop.per ? `รับทั้งหมด ${fix} จุด` : 'รับ'),
          h('button', { class: 'ghost', title: 'Esc', onclick: () => propCancel() }, prop.per ? 'เสร็จ' : 'ยกเลิก'))].filter(Boolean)); // replaceChildren would print a null as text
    }
    ghostSw.hidden = !starCv; ghostSw.classList.toggle('is-on', ghost); ghostSw.setAttribute('aria-checked', String(ghost));
    const pv = DS[dsStep - 2], nx = DS[dsStep];
    dsNav.replaceChildren(...[pv ? h('button', { onclick: () => dsGo(pv.n) }, `‹ ${pv.n}. ${pv.name}`) : h('span', {}), h('span', { class: 'sp' }), nx ? h('button', { onclick: () => dsGo(nx.n) }, `${nx.n}. ${nx.name} ›`) : null].filter(Boolean));
  }
  // set 364: layout: header · tool rail | option bar / canvas / view bar | colours + layers | (ทำตามขั้น, hidden by default, remembered)
  let dsOn = false; try { dsOn = localStorage.getItem('pxedSteps') === '1'; } catch { /* storage off */ }
  const dsSw = h('button', { class: 'switch', role: 'switch', title: 'แผงทำตามขั้น (จำไว้ทุกครั้งที่เปิด)', onclick: () => { dsOn = !dsOn; try { localStorage.setItem('pxedSteps', dsOn ? '1' : '0'); } catch { /* storage off */ } dsShow(); } }, h('span', { class: 'knob' }), 'ทำตามขั้น');
  function dsShow() { dsBox.hidden = !dsOn; pxRoot.classList.toggle('ds-on', dsOn); dsSw.classList.toggle('is-on', dsOn); dsSw.setAttribute('aria-checked', String(dsOn)); if (dsOn) sideTab = 'ds'; layoutPanels(); }
  // set 371 (owner A1 B1 C1): both side panels keep the canvas >= set 315 sizes
  //  wide (> 1100): ทำตามขั้น on → the sketch box moves to the top of the ทำตามขั้น column (A1)
  //  1100 and below: ทำตามขั้น shares the right column with the colours, tabs สี | ทำตามขั้น (B1)
  let sideTab = 'ds';
  const tabCol = h('button', { role: 'tab', onclick: () => { sideTab = 'col'; layoutPanels(); } }, 'สี · เลเยอร์'), tabDs = h('button', { role: 'tab', onclick: () => { sideTab = 'ds'; layoutPanels(); } }, 'ทำตามขั้น');
  const sideTabs = h('div', { class: 'seg pxed-sidetabs', role: 'tablist', 'aria-label': 'แผงขวา' }, tabCol, tabDs);
  function layoutPanels() {
    if (typeof pxRoot === 'undefined') return;
    const vw = window.innerWidth, wide = vw > 1100, narrow = vw <= 1100 && vw > 900;
    const skInDs = wide && dsOn && isChar && skOn;
    if (skInDs) { if (skBox.parentNode !== dsBox) dsBox.prepend(skBox); } else if (skBox.parentNode !== stageRow) stageRow.append(skBox);
    pxRoot.classList.toggle('sk-in-ds', skInDs);
    const tabs = narrow && dsOn; pxRoot.classList.toggle('ds-tabs', tabs); pxRoot.classList.toggle('tab-ds', tabs && sideTab === 'ds');
    if (tabs) { const host = sideTab === 'ds' ? dsBox : sideEl; if (sideTabs.parentNode !== host) host.prepend(sideTabs); } else sideTabs.remove();
    tabCol.classList.toggle('on', sideTab === 'col'); tabDs.classList.toggle('on', sideTab === 'ds'); tabCol.setAttribute('aria-selected', String(sideTab === 'col')); tabDs.setAttribute('aria-selected', String(sideTab === 'ds'));
  }
  titleEl.title = 'หันตามที่เห็นในขั้นภาพนิ่ง · บันทึกเป็นรอบใหม่ ภาพเดิมยังอยู่';
  const cutTools = h('span', { class: 'row nowrap pxed-cuttools' }, h('span', { class: 'seg' }, h('button', { class: 'on' }, 'ดู'), h('button', {}, 'ระบายใส่ชิ้น'), h('button', {}, 'เทสีชิ้น'), h('button', {}, 'ตั้งจุดหมุน')), h('span', { class: 'small pxed-pflbl', title: 'เครื่องมือทางซ้ายแก้เฉพาะเฟรมที่ดูอยู่ (เลือกเฟรมด้วย ◀ ▶) · เฟรม 1 ★ ก็วาดแยก ภาพ ★ ไม่เปลี่ยน (แก้ ★ ที่หน้าระบายสี)' }, 'วาดเฉพาะเฟรมนี้'), h('span', { class: 'small dim' }, '')); // set 374 C1: ดินสอ / ยางลบ live on the left rail for both pages · set 376 F1 E1: no ทุกเฟรม, a fixed label in the same spot
  function fitNow() { const st = stageEl, cs = getComputedStyle(st), padX = parseFloat(cs.paddingLeft) + parseFloat(cs.paddingRight) + 4, padY = parseFloat(cs.paddingTop) + parseFloat(cs.paddingBottom) + 4; const nz = Math.min(16, Math.floor(Math.min((st.clientWidth - padX) / (cutOn ? CUT.W : W), (st.clientHeight - padY) / (cutOn ? CUT.H : H)))); if (dlg.open && nz >= 2 && nz !== z) { z = nz; syncUi(); paint(); } if (cutOn) CUT.draw(); }
  const PARTS = []; // filled by the cut engine (drawParts)
  // set 364: tighter right panel in cut-out mode
  // set 364: rows reorder by dragging the ⋮⋮ grip (pointer events: mouse, pen and touch alike)
  const partsBox = h('div', { class: 'pxed-parts' }, ...PARTS.map(([n, c, px], k) => h('div', { class: 'pxed-part' + (k === 1 ? ' on' : '') },
    h('span', { class: 'pxed-grip', title: 'ลากขึ้นลงเพื่อสลับลำดับ (บนสุด = อยู่หน้าสุด)', 'aria-label': 'ลากเพื่อสลับลำดับ' }, '⋮⋮'), h('i', { style: `background:${c}` }), h('span', {}, n), h('span', { class: 'small dim sp' }, px + ' px'))));
  partsBox.addEventListener('pointerdown', (e) => {
    const grip = e.target.closest('.pxed-grip'); if (!grip) return;
    const row = grip.parentElement; e.preventDefault(); row.classList.add('drag');
    const mv = (ev) => { const others = [...partsBox.children].filter((r) => r !== row); const after = others.find((r) => { const b = r.getBoundingClientRect(); return ev.clientY < b.top + b.height / 2; }); partsBox.insertBefore(row, after || null); };
    const up = () => { row.classList.remove('drag'); window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); window.removeEventListener('pointercancel', up); };
    window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up); window.addEventListener('pointercancel', up);
  });
  const cutSide = h('div', { class: 'pxed-cutside' },
    h('div', { class: 'row nowrap pxed-cuthead' }, h('span', { class: 'lbl' }, 'ชิ้นส่วน'), h('span', { class: 'sp' }), h('button', { class: 'pxed-mini' }, '+ ชิ้นใหม่')),
    h('p', { class: 'small dim', style: 'margin:0' }, 'บนสุด = อยู่หน้าสุด · เริ่มทั้งภาพเป็น "ตัว" · กด + ชิ้นใหม่ แล้วระบาย'),
    partsBox,
    h('div', { class: 'pxed-cutopts' }, h('div', { class: 'lbl' }, 'เติมรู · อื่นๆ'),
      h('button', { class: 'switch is-on', role: 'switch' }, h('span', { class: 'knob' }), 'เติมรูอัตโนมัติ'), h('button', { class: 'switch is-on', role: 'switch' }, h('span', { class: 'knob' }), 'โชว์จุดที่เติม'),
      h('div', { class: 'row nowrap' }, h('button', { class: 'pxed-mini' }, 'ดาวน์โหลด rig.json'), h('button', { class: 'pxed-mini', title: 'ทุกพิกเซลกลับเป็น "ตัว" จุดหมุนและตารางกลับเป็น 0 (ย้อนได้ Ctrl+Z)' }, 'ล้างทั้งหมด'))));
  const FR = 8, vals = []; // filled by the cut engine (drawTable)
  // set 364: the table folds (owner A1), closed at first + remembered (B1)
  let tabOn = false; try { tabOn = localStorage.getItem('pxedCutTab') === '1'; } catch { /* storage off */ }
  const tabSw = h('button', { class: 'switch pxed-tabsw', role: 'switch', title: 'ตารางค่าของแต่ละชิ้นในแต่ละเฟรม (จำไว้ทุกครั้งที่เปิด)', onclick: () => { tabOn = !tabOn; try { localStorage.setItem('pxedCutTab', tabOn ? '1' : '0'); } catch { /* storage off */ } tabShow(); requestAnimationFrame(fitNow); } }, h('span', { class: 'knob' }), 'ตาราง ชิ้น × เฟรม');
  const cutFold = h('div', { class: 'pxed-cutfold' });
  function tabShow() { tabSw.classList.toggle('is-on', tabOn); tabSw.setAttribute('aria-checked', String(tabOn)); cutFold.hidden = !tabOn; }
  const cutTime = h('div', { class: 'pxed-cuttime', 'aria-label': 'ท่าแต่ละเฟรม' },
    h('div', { class: 'row nowrap' }, h('button', { class: 'primary' }, '▶ เล่น'), h('span', { class: 'small dim pxed-frlbl' }, 'เฟรม 1/8'),
      h('span', { class: 'seg' }, h('button', { class: 'on' }, 'ขึ้น-ลง'), h('button', {}, 'ซ้าย-ขวา'), h('button', {}, 'หมุน °')),
      h('label', { class: 'small' }, h('input', { type: 'checkbox', checked: true }), ' ไป-กลับ'), h('span', { class: 'small dim pxed-mslbl' }, '150 ms · 8 เฟรม'), h('span', { class: 'pxed-vsep' }), tabSw, h('span', { class: 'small dim pxed-finfo' })), // set 376 F1: fixed spots — no spacer centring, changing text in fixed slots / at the end
    cutFold);
  cutFold.append(
    h('table', { class: 'pxed-cuttab' }, h('tr', {}, h('th', {}, 'ชิ้น \\ เฟรม'), ...Array.from({ length: FR }, (_, k) => h('th', {}, k ? String(k + 1) : '1 ★'))),
      ...PARTS.map(([n, c], r) => h('tr', {}, h('th', {}, h('i', { style: `background:${c}` }), n), ...vals[r].map((v, k) => h('td', { class: k ? '' : 'lock' }, String(v)))))),
    h('div', { class: 'row nowrap small' }, h('b', {}, 'ตัวช่วยแกว่ง'), h('span', { class: 'dim' }, 'แถว ตัว · ระยะ −1 · ช้ากว่า 0 เฟรม'), h('button', {}, 'ใส่ในแถวนี้')));
  tabShow();
  const viewBar = h('div', { class: 'row pxed-viewbar' }, h('span', { class: 'lbl' }, 'ซูม'), zEl, zoomBtns, gridSw, greySw, h('span', { class: 'pxed-vsep' }), h('span', { class: 'lbl' }, 'พื้นหลัง'), bgSeg, h('span', { class: 'sp' }), posEl, swapSw);
  const optBar = h('div', { class: 'pxed-optbar' }, modeEl, moveRow, h('div', { class: 'row nowrap pxed-selrow' }, h('span', { class: 'lbl' }, 'ส่วนที่เลือก'), copyB, cutB, pasteB, delB, noneB), floatRow, cutTools);
  const stageRow = h('div', { class: 'pxed-stagerow' }, h('div', { class: 'pxed-stagecol' }, stageEl, frBar), skBox); let sideEl = null; // set 371b D3: frame bar under the picture, centred on it
  const pxRoot = h('div', { class: 'pxed pxed-v2' + (dsOn ? ' ds-on' : '') },
    h('nav', { class: 'pxed-rail', 'aria-label': 'เครื่องมือ' }, toolSeg, brushRow, h('span', { class: 'pxed-railsep' }), cutSheetSw, cutModeB), // set 380: ทั้งแผ่น ABOVE the cut button — the button grows to 2 lines (← กลับไปวาด) at 1100 px and would push a switch under it // set 374 D1: หัวแปรง under the tools (rows above the picture stay the same height)
    h('div', { class: 'pxed-main' }, tabSeg, pieceBar, optBar, pullBox, stageRow, viewBar, cutTime),
    sideEl = h('div', { class: 'pxed-side' },
      h('div', { class: 'pxed-paintside' }, playBox,
        h('div', { class: 'row nowrap' }, curSw, curTxt, colIn),
        h('div', { class: 'lbl' }, 'สีในภาพ'), pal, spotBox,
        h('div', { class: 'row nowrap' }, h('span', { class: 'lbl' }, 'สีที่เพิ่มเอง'), h('span', { class: 'sp' }), addBtn), addBox, myPal,
        lyrBox, editSw, editBox),
      cutSide),
    dsBox);
  [playBox].forEach((el) => el && el.classList.add('pxed-cuthide')); // set 374 C1 E1: in cut mode the whole paint panel shows except เล่นทุกเฟรม
  $('dlgBody').replaceChildren(
    h('div', { class: 'row nowrap pxed-head' }, titleEl, undoB, redoB, h('span', { class: 'sp' }), h('span', { class: 'small dim' }, 'แผงข้าง'), skSw, dsSw, h('span', { class: 'pxed-vsep' }), saveB, closeB),
    pxRoot, skBig);
  dsShow();
  // set 371 C1: the zoom refits whenever the picture box changes size (a side panel opens or closes, the window resizes)
  // set 371b ①: only when the box itself changes size — a zoom that adds scrollbars shrinks clientWidth too, and refitting then snapped the zoom back (+ did nothing)
  // set 371d A1: only a WIDTH change refits (side panels) — tool rows above the picture change its height, and refitting then made the zoom jump on every tool switch / paste; the piece tab keeps its own zoom
  let stBox = 0; new ResizeObserver(() => { const k = stageEl.offsetWidth; if (k === stBox) return; stBox = k; if (cur !== 'piece') requestAnimationFrame(fitNow); }).observe(stageEl);
  const onWin = () => { if (!pxRoot.isConnected) { window.removeEventListener('resize', onWin); return; } layoutPanels(); if (cur !== 'piece') requestAnimationFrame(fitNow); };
  window.addEventListener('resize', onWin);
  // ---- set 364 cut-out engine (samples 364b-364g r1-r8, port 364i): own canvas over the stage (the editor's canvas hides in cut mode)
  // picture = the one open in the editor (CUT.open) · state per picture in localStorage 'pxedCut:<item>:<round>:<frame|s>'
  const pxLoad = (k) => load(k), pxStash = () => stash(), pxSetTool = (k) => setTool(k), pxPaint = () => paint(); // set 374: CUT has its own load / setTool / draw
  const CUT = (() => {
    // the picture open in the editor (CUT.open), its state per picture
    let D = null, CW = 1, CH = 1, KEY = '', PX = new Uint32Array(1), PIC = null, MX = false;
    // set 380 (owner A1 B1 C2 D1): a frames sheet opened as ทั้งแผ่น → BX[f] = that sheet frame's own pixels (frame 1 = PX, drawn on as before);
    // the parts painted on frame 1 cut every frame at the same spots (B1) — a pixel where frame 1 has no part = ตัว · BX = null: one picture
    let BX = null;
    const bf = (f) => (BX && f > 0 ? Math.min(f, BX.length - 1) : 0); // which base a frame uses (0 = PX)
    const base = (f) => (bf(f) ? BX[bf(f)] : PX);
    const labOf = (ids) => (i) => (ids.has(S.labels[i]) ? S.labels[i] : 1);
    // set 378 (owner E1 B1 C1): the cut area = the picture + a margin OX / OY on both sides (same both sides: the picture stays in the middle,
    // ⇋ keeps it in place) · the margin grows by itself (no cap) so the furthest pixel of any frame keeps ROOM empty pixels around it,
    // never shrinks while the editor is open · labels / PX / pivots stay in PICTURE coords · S.patch keys: a number = picture index
    // (as before), "x,y" = a pixel outside the picture (picture coords) · frames (img / own / filled) are in AREA coords (EW × EH)
    const ROOM = 4; // ค่าเสนอ (owner C1)
    let OX = 0, OY = 0, EW = 1, EH = 1;
    const pIn = (x, y) => x >= 0 && y >= 0 && x < CW && y < CH;
    const inE = (x, y) => x >= -OX && y >= -OY && x < CW + OX && y < CH + OY;
    const eI = (x, y) => (y + OY) * EW + x + OX; // picture coords → area index
    const pE = (i) => eI(i % CW, (i / CW) | 0); // picture index → area index
    const pk = (x, y) => (pIn(x, y) ? String(y * CW + x) : x + ',' + y);
    function pxy(k) { const c = String(k).indexOf(','); if (c < 0) { const i = +k; return Number.isInteger(i) && i >= 0 && i < CW * CH ? [i % CW, (i / CW) | 0] : null; } const x = +String(k).slice(0, c), y = +String(k).slice(c + 1); return Number.isInteger(x) && Number.isInteger(y) ? [x, y] : null; }
    // every pixel of a new picture starts as one part "ตัว" (id 1); the owner paints the other parts (owner B2, set 364i: no auto-guess)
    function allBody(side) { return { labels: Array.from(PX, (v) => (v ? 1 : 0)), names: { 1: 'ตัว' }, side }; }
    const COLS = ['#7cc9a6', '#e2b34f', '#93b4ee', '#e0675e', '#c4587a', '#e0793c', '#b48ae6', '#d8c040', '#6fd0e0'];
    const N0 = 8;
    function waveOf(S, A, L) {
      const out = [];
      for (let f = 0; f < S.N; f++) {
        let v;
        if (f === 0) v = 0;
        else if (S.pp) { const t = Math.max(0, Math.min(1, (f - L) / Math.max(1, S.N - 1 - L))); v = A * (1 - Math.cos(Math.PI * t)) / 2; }
        else v = A * Math.sin(2 * Math.PI * (f - L) / S.N);
        out.push(Math.round(v) || 0);
      }
      return out;
    }
    function fresh() {
      const ids = Object.keys(D.names).map(Number);
      const zOrder = [3, ...ids.filter((i) => i >= 4), 1, 2].filter((i) => ids.includes(i)); // back → front: tail, legs, body, head
      const S = { side: D.side, labels: D.labels.slice(), parts: zOrder.map((id) => ({ id, name: D.names[id], pivot: null })), N: N0, table: {}, ms: 150, pp: true, hold: 0, fill: true, mark: true, v: 1, sel: 1, patch: {}, pown: {}, ppose: {} };
      S.parts.forEach((p) => { S.table[p.id] = Array.from({ length: S.N }, () => [0, 0, 0]); });
      return S;
    }
    function load() {
      try {
        const s = JSON.parse(localStorage.getItem(KEY) || 'null');
        if (!s || !Array.isArray(s.labels) || s.labels.length !== CW * CH || !Array.isArray(s.parts) || !s.table) return null;
        return s;
      } catch { return null; }
    }
    let S = null;
    const save = () => { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch { /* storage off */ } };
    // set 364: cut-mode undo / redo (D1) — in memory, starts again when the editor opens
    const UK = ['labels', 'parts', 'table', 'N', 'ms', 'pp', 'hold', 'fill', 'sel', 'side', 'patch', 'pown', 'ppose'];
    const snap = () => JSON.stringify(UK.map((k) => S[k]));
    let hist = [], hpx = [], hpos = 0, snapSeen = 0, quiet = false, cfLast = null; // hpx[n] = how many paint undo steps step n holds (set 374; 371b: true/false) · snapSeen = snapN already taken over · quiet = in an undo
    function commit(pxs = 0) { const c = snap(); if (c === hist[hpos] && !pxs) return; hist = hist.slice(0, hpos + 1); hpx = hpx.slice(0, hpos + 1); hist.push(c); hpx.push(pxs); if (hist.length > 200) { hist.shift(); hpx.shift(); } hpos = hist.length - 1; }
    function goHist(d) {
      if (float) { if (d < 0) cancelFloat(); else commitFloat(); settle(); syncUi(); pxPaint(); return; } // set 374: a floating piece goes first (like the paint page)
      settle(); const n = hpos + d; if (n < 0 || n >= hist.length) return;
      stop(); quiet = true; const back = cur, pxs = +(d < 0 ? hpx[hpos] : hpx[n]) || 0;
      if (pxs && back !== 'main') pxLoad('main'); // the paint steps belong to the main picture
      for (let j = 0; j < pxs; j++) { if (d < 0) undoRaw(); else redoRaw(); }
      hpos = n; const a = JSON.parse(hist[n]); UK.forEach((k, i) => { S[k] = a[i]; }); if (pxs) loadPX();
      snapSeen = snapN; if (fcur >= S.N) fcur = 0;
      if (back === 'cf') openCf(); // the frame's own pixels may have changed
      quiet = false; ppIn.checked = !!S.pp; swSync(); save(); rebuild(); drawParts(); drawTable(); draw(); syncUi(); pxPaint();
    }
    const part = (id) => S.parts.find((p) => p.id === id);
    const colOf = (id) => COLS[(id - 1) % COLS.length];

    // ---------- parts: pixels, pivots ----------
    let cache = {};
    function partImg(id, f = 0) { // set 380: the part's pixels in frame f's own picture (a sheet) — one picture = frame 1's
      const b = bf(f), k = 'p' + id + '_' + b; if (cache[k]) return cache[k];
      const a = new Uint32Array(CW * CH);
      if (!b) { for (let i = 0; i < CW * CH; i++) if (S.labels[i] === id && PX[i]) a[i] = PX[i]; }
      else { const B = BX[b], L = labOf(new Set(S.parts.map((p) => p.id))); for (let i = 0; i < CW * CH; i++) if (B[i] && L(i) === id) a[i] = B[i]; }
      return (cache[k] = a);
    }
    function autoPivot(id) { // pixels of this part that touch another part = the joint; body = bottom centre
      let sx = 0, sy = 0, n = 0, ax = 0, ay = 0, an = 0, maxY = 0;
      for (let y = 0; y < CH; y++) for (let x = 0; x < CW; x++) {
        const i = y * CW + x; if (S.labels[i] !== id || !PX[i]) continue;
        ax += x; ay += y; an++; if (y > maxY) maxY = y;
        if (id === 1) continue;
        for (const [nx, ny] of [[x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]]) {
          if (nx < 0 || ny < 0 || nx >= CW || ny >= CH) continue;
          const j = ny * CW + nx;
          if (PX[j] && S.labels[j] !== id && S.labels[j] !== 0) { sx += x; sy += y; n++; break; }
        }
      }
      if (!an) return [CW / 2, CH / 2];
      if (id === 1) return [Math.round(ax / an), maxY];
      return n ? [Math.round(sx / n), Math.round(sy / n)] : [Math.round(ax / an), Math.round(ay / an)];
    }
    const pivotOf = (p) => p.pivot || autoPivot(p.id);

    // ---------- RotSprite (Scale2x ×3, rotate, sample centres) ----------
    function scale2x(src, w, hh) {
      const o = new Uint32Array(w * hh * 4), W2 = w * 2;
      const g = (x, y) => (x < 0 || y < 0 || x >= w || y >= hh ? 0 : src[y * w + x]);
      for (let y = 0; y < hh; y++) for (let x = 0; x < w; x++) {
        const P = g(x, y), A = g(x, y - 1), B = g(x + 1, y), C = g(x - 1, y), Dd = g(x, y + 1);
        o[(2 * y) * W2 + 2 * x] = C === A && C !== Dd && A !== B ? A : P;
        o[(2 * y) * W2 + 2 * x + 1] = A === B && A !== C && B !== Dd ? B : P;
        o[(2 * y + 1) * W2 + 2 * x] = Dd === C && Dd !== B && C !== A ? C : P;
        o[(2 * y + 1) * W2 + 2 * x + 1] = B === Dd && B !== A && Dd !== C ? Dd : P;
      }
      return o;
    }
    function partBox(id, f = 0) { // [x0, y0, x1, y1] of the part's pixels (picture coords) or null
      const k = 'b' + id + '_' + bf(f); if (k in cache) return cache[k];
      const a = partImg(id, f); let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      for (let i = 0; i < CW * CH; i++) if (a[i]) { const x = i % CW, y = (i / CW) | 0; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
      return (cache[k] = x0 === Infinity ? null : [x0, y0, x1, y1]);
    }
    function rbox(id, deg, f = 0) { // set 378: where the part can land after turning deg° round its pivot (picture coords, before the move; 1 px spare)
      const b = partBox(id, f); if (!b) return null; if (!deg) return b;
      const [px, py] = pivotOf(part(id)), cx = px + 0.5, cy = py + 0.5, t = deg * Math.PI / 180, c = Math.cos(t), s = Math.sin(t);
      let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      for (const [u, v] of [[b[0], b[1]], [b[2] + 1, b[1]], [b[0], b[3] + 1], [b[2] + 1, b[3] + 1]]) {
        const X = cx + c * (u - cx) - s * (v - cy), Y = cy + s * (u - cx) + c * (v - cy);
        x0 = Math.min(x0, X); x1 = Math.max(x1, X); y0 = Math.min(y0, Y); y1 = Math.max(y1, Y);
      }
      return [Math.floor(x0 - 0.5) - 1, Math.floor(y0 - 0.5) - 1, Math.ceil(x1 - 0.5) + 1, Math.ceil(y1 - 0.5) + 1];
    }
    function rotated(id, deg, f = 0) { // set 378: flat [x, y, colour, …] in picture coords, NOT cut at the picture edge (a turned tail may stick out)
      const k = 'r' + id + '_' + deg + '_' + bf(f); if (cache[k]) return cache[k];
      const src = partImg(id, f), o = [];
      if (!deg) { for (let i = 0; i < CW * CH; i++) if (src[i]) o.push(i % CW, (i / CW) | 0, src[i]); return (cache[k] = o); }
      const b = rbox(id, deg, f); if (!b) return (cache[k] = o);
      const big = scale2x(scale2x(scale2x(src, CW, CH), CW * 2, CH * 2), CW * 4, CH * 4), BW = CW * 8, BH = CH * 8;
      const [px, py] = pivotOf(part(id));
      const cx = (px + 0.5) * 8, cy = (py + 0.5) * 8, t = deg * Math.PI / 180, c = Math.cos(t), s = Math.sin(t);
      for (let y = b[1]; y <= b[3]; y++) for (let x = b[0]; x <= b[2]; x++) {
        const X = (x + 0.5) * 8 - cx, Y = (y + 0.5) * 8 - cy;
        const u = Math.floor(c * X + s * Y + cx), v = Math.floor(-s * X + c * Y + cy);
        if (u >= 0 && v >= 0 && u < BW && v < BH && big[v * BW + u]) o.push(x, y, big[v * BW + u]);
      }
      return (cache[k] = o);
    }
    // set 378: how much margin the frames need now: [left, top, right, bottom] = ROOM past the furthest pixel (0 = fits)
    function need() {
      let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      const add = (a, b, c, d) => { if (a < x0) x0 = a; if (b < y0) y0 = b; if (c > x1) x1 = c; if (d > y1) y1 = d; };
      for (const B of [PX, ...(BX ? BX.slice(1) : [])]) for (let i = 0; i < CW * CH; i++) if (B[i]) { const x = i % CW, y = (i / CW) | 0; add(x, y, x, y); } // set 380: every sheet frame
      for (let f = 1; f < S.N; f++) for (const p of S.parts) { const [dx, dy, a] = poseOf(p.id, f), b = rbox(p.id, a, f); if (b) add(b[0] + dx, b[1] + dy, b[2] + dx, b[3] + dy); }
      for (let f = 0; f < S.N; f++) for (const [x, y, c] of patchPts(f)) if (c) add(x, y, x, y);
      if (x0 === Infinity) return [0, 0, 0, 0];
      return [Math.max(0, ROOM - x0), Math.max(0, ROOM - y0), Math.max(0, x1 - (CW - 1) + ROOM), Math.max(0, y1 - (CH - 1) + ROOM)];
    }
    let anchor = null; // set 378 E1: the picture's spot on the screen before the area grew → the stage scrolls so it stays there
    function grow() { // the margin grows to what the frames need (never shrinks while open) · true = it grew
      const [l, t, r, b] = need(), ox = Math.max(OX, l, r), oy = Math.max(OY, t, b);
      if (ox === OX && oy === OY && EW === CW + 2 * OX && EH === CH + 2 * OY) return false;
      const el = (pxRoot.classList.contains('cutpaint') ? cv : ccv), R = el.getBoundingClientRect();
      if (R.width && !anchor) anchor = { x: R.left + OX * R.width / EW, y: R.top + OY * R.height / EH };
      OX = ox; OY = oy; EW = CW + 2 * OX; EH = CH + 2 * OY; tmp.width = EW; tmp.height = EH;
      if (anchor) requestAnimationFrame(() => {
        const a = anchor; anchor = null; if (!a) return;
        const e2 = (pxRoot.classList.contains('cutpaint') ? cv : ccv), R2 = e2.getBoundingClientRect(); if (!R2.width) return;
        stageEl.scrollLeft += R2.left + OX * R2.width / EW - a.x; stageEl.scrollTop += R2.top + OY * R2.height / EH - a.y;
      });
      return true;
    }

    // ---------- compose one frame (frame 1 = the ★ exactly) + automatic hole fill ----------
    function frame(f) {
      const F = frame0(f); patchOn(f, F); return F;
    }
    // set 372b D1: the left-rail tools on a frame = pixels kept per frame (S.patch), drawn over everything, erase = clear
    // set 376 A1 C1: each of them belongs to a part (S.pown) and was drawn with that part at S.ppose → when the table moves or turns
    // the part, they move / turn with it (round the part's pivot, nearest pixel); no owner (drawn before set 376) = stays on the screen
    const poseOf = (id, f) => { let [dx, dy, a] = (S.table[id] && S.table[id][f]) || [0, 0, 0]; if (MX) { dx = -dx; a = -a; } return [dx, dy, a]; };
    function patchPts(f) { // set 378: [x, y, colour, part] in picture coords (may lie outside the picture), after following their part
      const out = [], P = S.patch && S.patch[f]; if (!P) return out;
      const O = (S.pown && S.pown[f]) || {}, R = (S.ppose && S.ppose[f]) || {};
      for (const k in P) {
        const q = pxy(k); if (!q) continue; const o = O[k] || 0; let [X, Y] = q;
        const r = R[o], p = o && part(o);
        if (p && r) {
          const c = poseOf(o, f);
          if (c[0] !== r[0] || c[1] !== r[1] || c[2] !== r[2]) {
            const [px, py] = pivotOf(p), x = X - r[0] - px, y = Y - r[1] - py, t = (c[2] - r[2]) * Math.PI / 180, cs = Math.cos(t), sn = Math.sin(t);
            X = Math.round(px + cs * x - sn * y + c[0]); Y = Math.round(py + sn * x + cs * y + c[1]);
          }
        }
        out.push([X, Y, P[k], o]);
      }
      return out;
    }
    function patchAt(f) { // area index → [colour, part]
      const out = new Map();
      for (const [X, Y, c, o] of patchPts(f)) if (inE(X, Y)) out.set(eI(X, Y), [c, o]);
      return out;
    }
    const labE = (j) => { const x = (j % EW) - OX, y = ((j / EW) | 0) - OY; return pIn(x, y) ? S.labels[y * CW + x] : 0; };
    function patchOn(f, F) {
      for (const [i, [c, o]] of patchAt(f)) { F.img[i] = c; F.own[i] = c ? (o || F.own[i] || labE(i) || 1) : 0; }
    }
    function frame0(f) {
      const img = new Uint32Array(EW * EH), own = new Int16Array(EW * EH), filled = [], mvs = {}, zi = {};
      if (f === 0) { for (let i = 0; i < CW * CH; i++) if (PX[i]) { const j = pE(i); img[j] = PX[i]; own[j] = S.labels[i]; } return { img, own, filled }; }
      S.parts.forEach((p, k) => { zi[p.id] = k; }); // drawing order: a lower number = drawn earlier = behind
      for (const p of S.parts) {
        let [dx, dy, a] = (S.table[p.id] && S.table[p.id][f]) || [0, 0, 0];
        if (MX) { dx = -dx; a = -a; } // set 364: the table holds what the screen shows
        mvs[p.id] = [dx, dy, a];
        const src = rotated(p.id, a, f);
        for (let k = 0; k < src.length; k += 3) {
          const X = src[k] + dx, Y = src[k + 1] + dy; if (!inE(X, Y)) continue; // set 378: past the picture edge = in the margin (grow() made it big enough)
          const j = eI(X, Y); img[j] = src[k + 2]; own[j] = p.id;
        }
      }
      if (!S.fill) return { img, own, filled };
      // set 373 (owner A1 B1 C1 D1): a hole takes its colour from the side its part came FROM — walk from the hole against that
      // pixel's own move (a turn: its own path around the pivot, B1); the first pixel of a part drawn BEHIND = that colour (what the
      // part hid); a part IN FRONT = the moved part's own nearest pixel toward the move (it stretches and stays joined); nothing
      // (outside the old picture) = stays empty. No direction (next to a turn's pivot) = the old fill below: most common of 4 neighbours.
      const old = [], put = [];
      const at = (X, Y) => (inE(X, Y) ? eI(X, Y) : -1); // set 378: area index (the hole itself is always inside the picture)
      const B = base(f), LB = bf(f) ? labOf(new Set(S.parts.map((p) => p.id))) : (i) => S.labels[i]; // set 380: a sheet frame's holes = ITS own pixels
      for (let i = 0; i < CW * CH; i++) {
        if (!B[i] || img[pE(i)]) continue;
        const L = LB(i), m = mvs[L]; if (!m) continue;
        const x = i % CW, y = (i / CW) | 0;
        let vx = m[0], vy = m[1];
        if (m[2]) { const [px, py] = pivotOf(part(L)), t = m[2] * Math.PI / 180, c = Math.cos(t), s = Math.sin(t), ux = x - px, uy = y - py; vx += c * ux - s * uy - ux; vy += s * ux + c * uy - uy; }
        const n = Math.max(Math.abs(vx), Math.abs(vy)); if (n < 0.5) { old.push(i); continue; }
        const sx = -vx / n, sy = -vy / n, reach = Math.ceil(n) + 2;
        for (let k = 1; k <= reach; k++) {
          const X = x + Math.round(k * sx), Y = y + Math.round(k * sy), j = at(X, Y); if (j < 0) break;
          if (img[j]) {
            if (own[j] !== L && zi[own[j]] < zi[L]) put.push([i, img[j]]);
            else if (own[j] !== L) for (let q = 1; q <= reach; q++) { const j2 = at(x - Math.round(q * sx), y - Math.round(q * sy)); if (j2 < 0) break; if (img[j2]) { if (own[j2] === L) put.push([i, img[j2]]); break; } }
            break;
          }
          if (!pIn(X, Y) || !B[Y * CW + X]) break; // outside the old picture: nothing behind
        }
      }
      for (const [i, c] of put) { const j = pE(i); img[j] = c; own[j] = LB(i); filled.push(j); }
      const op = (x, y) => inE(x, y) && img[eI(x, y)] !== 0;
      const near = (x, y, ddx, ddy) => op(x + ddx, y + ddy) || op(x + 2 * ddx, y + 2 * ddy);
      let todo = [];
      for (const i of old) {
        const x = i % CW, y = (i / CW) | 0;
        if ((near(x, y, -1, 0) && near(x, y, 1, 0)) || (near(x, y, 0, -1) && near(x, y, 0, 1))) todo.push(i);
      }
      for (let pass = 0; pass < 4 && todo.length; pass++) {
        const put = [], left = [];
        for (const i of todo) {
          const x = i % CW, y = (i / CW) | 0, cnt = new Map();
          for (const [nx, ny] of [[x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]]) if (op(nx, ny)) { const c = img[eI(nx, ny)]; cnt.set(c, (cnt.get(c) || 0) + 1); }
          if (cnt.size) { let best = 0, bc = 0; cnt.forEach((n, c) => { if (n > best) { best = n; bc = c; } }); put.push([i, bc]); } else left.push(i);
        }
        for (const [i, c] of put) { const j = pE(i); img[j] = c; own[j] = LB(i); filled.push(j); }
        todo = left;
      }
      return { img, own, filled };
    }

    // ---------- canvas ----------
    const ccv = h('canvas', { class: 'pxed-cut-cv', 'aria-label': 'ภาพชิ้นส่วน: เครื่องมือ ระบายใส่ชิ้น = ลากบนภาพ · ตั้งจุดหมุน = คลิก' });
    stageEl.firstChild.append(ccv);
    const tmp = document.createElement('canvas'); tmp.width = CW; tmp.height = CH;
    function toID(img) {
      const id = new ImageData(EW, EH), d = id.data;
      for (let i = 0; i < EW * EH; i++) { const c = img[i]; if (!c) continue; const o = i * 4; d[o] = c >>> 24; d[o + 1] = (c >>> 16) & 255; d[o + 2] = (c >>> 8) & 255; d[o + 3] = c & 255; }
      return id;
    }
    let fcur = 0, frames = [], tool = 'look', painting = false, timer = null, seqPos = 0;
    function rebuild() { cache = {}; grow(); frames = []; for (let f = 0; f < S.N; f++) frames.push(frame(f)); }
    function edge(g, zz) { // set 378 G1: thin dashed line on the old picture edge once the area has grown (white + black dashes: seen on any background)
      if (!OX && !OY) return;
      const x = OX * zz + 0.5, y = OY * zz + 0.5, w = CW * zz - 1, hh = CH * zz - 1;
      g.save(); g.lineWidth = 1; g.setLineDash([4, 4]); g.strokeStyle = 'rgba(255,255,255,0.85)'; g.strokeRect(x, y, w, hh);
      g.lineDashOffset = 4; g.strokeStyle = 'rgba(0,0,0,0.85)'; g.strokeRect(x, y, w, hh); g.restore();
    }
    function draw() {
      if (!frames.length) rebuild();
      const zz = z, F = frames[fcur] || frames[0];
      ccv.width = EW * zz; ccv.height = EH * zz; ccv.dataset.m = OX + ',' + OY; // set 378: the margin, for the tests (picture x = canvas x − OX)
      const g = ccv.getContext('2d'); g.imageSmoothingEnabled = false;
      tmp.getContext('2d').putImageData(toID(F.img), 0, 0); g.drawImage(tmp, 0, 0, EW * zz, EH * zz);
      if (tool === 'paint' || tool === 'fill' || tool === 'pivot') { // only the chosen part is tinted while painting / filling / setting a pivot (owner set 376 A1 B1 C1: the other parts' tints hid the character; not under the pencil: real colours)
        for (let i = 0; i < EW * EH; i++) if (F.own[i] && F.own[i] === S.sel) { g.globalAlpha = 0.55; g.fillStyle = colOf(F.own[i]); g.fillRect((i % EW) * zz, ((i / EW) | 0) * zz, zz, zz); }
        g.globalAlpha = 1;
      }
      if (grid && zz >= 4) {
        g.strokeStyle = bgK === 'white' || bgK === 'green' ? 'rgba(0,0,0,0.18)' : 'rgba(255,255,255,0.14)'; g.lineWidth = 1; g.beginPath();
        for (let x = 1; x < EW; x++) { g.moveTo(x * zz + 0.5, 0); g.lineTo(x * zz + 0.5, EH * zz); }
        for (let y = 1; y < EH; y++) { g.moveTo(0, y * zz + 0.5); g.lineTo(EW * zz, y * zz + 0.5); }
        g.stroke();
      }
      edge(g, zz);
      if (spot) { const lw = Math.max(1, Math.min(3, Math.round(zz / 6))), o = lw / 2; g.lineWidth = lw; g.strokeStyle = '#000'; g.beginPath(); for (let i = 0; i < EW * EH; i++) { const c = F.img[i]; if (c && c >>> 24 === spot[0] && ((c >>> 16) & 255) === spot[1] && ((c >>> 8) & 255) === spot[2]) g.rect((i % EW) * zz + o, ((i / EW) | 0) * zz + o, zz - lw, zz - lw); } g.stroke(); } // set 374 C1: สีในภาพ highlight here too
      if (S.mark && F.filled.length) { g.strokeStyle = '#ff5fd2'; g.lineWidth = 2; for (const i of F.filled) g.strokeRect((i % EW) * zz + 1, ((i / EW) | 0) * zz + 1, zz - 2, zz - 2); }
      if (tool === 'pivot') for (const p of S.parts) {
        const [px, py] = pivotOf(p), t = (S.table[p.id] && S.table[p.id][fcur]) || [0, 0, 0];
        const x = (px + OX + (MX ? -t[0] : t[0]) + 0.5) * zz, y = (py + OY + t[1] + 0.5) * zz, on = p.id === S.sel;
        g.lineWidth = on ? 3 : 2; g.strokeStyle = '#000'; g.beginPath(); g.arc(x, y, on ? 8 : 6, 0, 7); g.stroke();
        g.lineWidth = on ? 2 : 1; g.strokeStyle = on ? '#fff' : colOf(p.id); g.beginPath(); g.arc(x, y, on ? 8 : 6, 0, 7); g.moveTo(x - 12, y); g.lineTo(x + 12, y); g.moveTo(x, y - 12); g.lineTo(x, y + 12); g.stroke();
      }
      const pn = S.patch[fcur] ? Object.keys(S.patch[fcur]).length : 0;
      frLbl.textContent = 'เฟรม ' + (fcur + 1) + '/' + S.N + (fcur === 0 ? ' (★)' : ''); // set 376: the counts sit in their own slot at the end of the row, so ▶ never moves
      infoEl.textContent = [F.filled.length ? 'เติมรู ' + F.filled.length + ' จุด' : '', pn ? 'วาดแยก ' + pn + ' จุด' : ''].filter(Boolean).join(' · '); infoEl.title = infoEl.textContent;
      tabEl.querySelectorAll('th[data-f]').forEach((el) => el.classList.toggle('cur', +el.dataset.f === fcur));
      tabEl.querySelectorAll('td[data-f]').forEach((el) => el.classList.toggle('cur', +el.dataset.f === fcur));
    }

    // ---------- the placeholders of r1–r4b become live ----------
    const segBtns = [...cutTools.querySelectorAll('.seg')[0].children], hintEl = cutTools.querySelector('.small.dim');
    const TOOLS = [['look', 'กด ▶ เล่น หรือคลิกเลขเฟรมบนหัวตารางเพื่อดูทีละเฟรม'], ['paint', 'ระบาย = เลือกชิ้นทางขวาก่อน แล้วลากบนภาพ (ทำบนเฟรม 1) · คลิกขวาลาก = เม็ดของชิ้นที่เลือกกลับเป็น "ตัว"'], ['fill', 'เทสีชิ้น = เลือกชิ้นทางขวาก่อน แล้วคลิกในพื้นที่ที่ขอบชิ้นอื่นล้อมไว้ (ระบายขอบก่อน · หยุดที่ชิ้นอื่นกับที่ว่าง) · คลิกขวา = พื้นที่ชิ้นนั้นกลับเป็น "ตัว"'], ['pivot', 'คลิกบนภาพ = จุดหมุนของชิ้นที่เลือก (เช่น หางหมุนรอบโคนหาง)']]; // set 374 C1: ดินสอ / ยางลบ moved to the left rail
    const pfLbl = cutTools.querySelector('.pxed-pflbl'); // set 376 F1 E1: the left-rail tools always draw on the frame on screen (frame 1 ★ too, as its own pixels)
    function setTool(t) { // set 374: 'rail' = a left-rail tool works (the paint page's own engine on its canvas); the rest are the cut tools on this canvas
      if (cur === 'piece' && t !== 'rail') switchTo(homeK);
      commitFloat(); if (t !== 'rail' || tool !== 'rail') { setSel(null); rectD = null; lassoD = null; } settle();
      tool = t; if (t !== 'look') { stop(); if (t !== 'rail') fcur = 0; }
      if (t === 'rail') openCf(); else if (cur === 'cf') leaveCf();
      [...segBtns].forEach((b, k) => b.classList.toggle('on', TOOLS[k][0] === t));
      hintEl.hidden = true; // set 374 (rows keep their height: nothing above the picture moves when tools change): the hint shows in the option bar's hint row (modeEl)
      pfLbl.style.visibility = t === 'rail' ? '' : 'hidden';
      syncUi(); pxPaint();
    }
    function rail(k) { if (cur !== 'piece' && tool !== 'rail') setTool('rail'); pxSetTool(k); syncUi(); pxPaint(); } // a left-rail button while ตัดชิ้น is on
    [...segBtns].forEach((b, k) => { b.onclick = () => setTool(TOOLS[k][0]); });

    // parts list (top = front): rows from the state, drag order (r4b grip) is written back on release
    function counts() { const n = {}; for (let i = 0; i < CW * CH; i++) if (PX[i]) n[S.labels[i]] = (n[S.labels[i]] || 0) + 1; return n; }
    function drawParts() {
      const n = counts();
      partsBox.replaceChildren(...[...S.parts].reverse().map((p) => h('div', { class: 'pxed-part' + (p.id === S.sel ? ' on' : ''), 'data-id': p.id, onclick: (e) => { if (e.target.closest('.pxed-grip')) return; pick(p.id); } },
        h('span', { class: 'pxed-grip', title: 'ลากขึ้นลงเพื่อสลับลำดับ (บนสุด = อยู่หน้าสุด)', 'aria-label': 'ลากเพื่อสลับลำดับ' }, '⋮⋮'), h('i', { style: `background:${colOf(p.id)}` }), h('span', {}, p.name),
        h('span', { class: 'small dim sp' }, (n[p.id] || 0) + ' px' + (p.pivot ? ' · หมุนตั้งเอง' : '')),
        p.id === 1 ? h('span', { class: 'pxed-delgap' }) : h('button', { class: 'ghost pxed-del', title: 'ลบชิ้นนี้ · พิกเซลกลับไปเป็นของ "ตัว" (ย้อนได้ Ctrl+Z)', 'aria-label': 'ลบชิ้น ' + p.name, onclick: (e) => { e.stopPropagation(); delPart(p.id); } }, '✕'))));
    }
    function delPart(id) {
      stop(); for (let i = 0; i < S.labels.length; i++) if (S.labels[i] === id) S.labels[i] = 1;
      S.parts = S.parts.filter((p) => p.id !== id); delete S.table[id]; if (S.sel === id) S.sel = 1; changed();
    }
    partsBox.addEventListener('pointerdown', (e) => {
      if (!e.target.closest('.pxed-grip')) return;
      const up = () => { window.removeEventListener('pointerup', up); window.removeEventListener('pointercancel', up);
        const ids = [...partsBox.children].map((r) => +r.dataset.id).reverse(), old = S.parts.map((p) => p.id).join();
        if (ids.join() !== old) { S.parts = ids.map(part); changed(); } };
      window.addEventListener('pointerup', up); window.addEventListener('pointercancel', up);
    });
    function pick(id) { S.sel = id; save(); drawParts(); drawTable(); draw(); }
    cutSide.querySelector('.pxed-cuthead button').onclick = () => {
      const id = Math.max(...S.parts.map((p) => p.id)) + 1;
      S.parts.push({ id, name: 'ชิ้น ' + id, pivot: null }); S.table[id] = Array.from({ length: S.N }, () => [0, 0, 0]);
      S.sel = id; changed(); setTool('paint');
    };
    const opts = cutSide.querySelector('.pxed-cutopts'), [fillSw, markSw] = opts.querySelectorAll('.switch'), [dlB, resetB] = opts.querySelectorAll('.row button');
    function swSync() { for (const [b, k] of [[fillSw, 'fill'], [markSw, 'mark']]) { b.classList.toggle('is-on', !!S[k]); b.setAttribute('aria-checked', String(!!S[k])); } }
    fillSw.onclick = () => { S.fill = !S.fill; swSync(); changed(); };
    markSw.onclick = () => { S.mark = !S.mark; swSync(); save(); draw(); };
    dlB.onclick = () => {
      const rig = { w: CW, h: CH, margin: [OX, OY], star: PIC.file, frame: PIC.frame, mirrored: MX, side: S.side, labels: S.labels, parts: S.parts.map((p) => ({ id: p.id, name: p.name, pivot: pivotOf(p), set: !!p.pivot })),
        frames: S.N, table: S.table, ms: S.ms, pingpong: S.pp, hold: S.hold, fill: S.fill, patch: Object.fromEntries(Object.keys(S.patch).map((f) => [f, Object.fromEntries(patchPts(+f).map(([x, y, c]) => [pk(x, y), c]))])) }; // set 378: patch keys = picture index, or "x,y" outside the picture
      const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([JSON.stringify(rig)], { type: 'application/json' })); a.download = 'rig-' + PIC.name + '.json'; a.click();
    };
    resetB.onclick = () => { if (!confirm('ล้างทั้งหมด? ทุกพิกเซลกลับเป็น "ตัว" จุดหมุนและตารางกลับเป็น 0 (ย้อนได้ Ctrl+Z)')) return; stop(); D = allBody(S.side); S = fresh(); fcur = 0; save(); swSync(); changed(); };

    // player row
    const pRow = cutTime.firstChild, playB = pRow.querySelector('button.primary'), frLbl = pRow.querySelector('.pxed-frlbl'), vBtns = pRow.querySelector('.seg').children,
      ppIn = pRow.querySelector('input[type=checkbox]'), msLbl = pRow.querySelector('.pxed-mslbl'), infoEl = pRow.querySelector('.pxed-finfo');
    // set 372b D1: ◀ ▶ step through the frames (a tool that works on frame 1 hands over to ดู first)
    const stepF = (d) => { stop(); if (cur === 'piece') switchTo(homeK); if (tool === 'rail') { showF((fcur + d + S.N) % S.N); return; } if (tool !== 'look') setTool('look'); fcur = (fcur + d + S.N) % S.N; draw(); }; // set 374: the left-rail tools follow the frame
    function showF(f) { stop(); if (tool === 'rail') { if (cur === 'piece') switchTo(homeK); commitFloat(); settle(); fcur = f; openCf(); syncUi(); pxPaint(); } else { fcur = f; draw(); } } // set 376: a frame picked while a left-rail tool is on opens that frame for it
    const prevB = h('button', { class: 'pxed-mini pxed-fstep', title: 'เฟรมก่อนหน้า (← หรือ ,)', 'aria-label': 'เฟรมก่อนหน้า', onclick: () => stepF(-1) }, '◀'), nextB = h('button', { class: 'pxed-mini pxed-fstep', title: 'เฟรมถัดไป (→ หรือ .)', 'aria-label': 'เฟรมถัดไป', onclick: () => stepF(1) }, '▶');
    frLbl.before(prevB); frLbl.after(nextB);
    [...vBtns, ...cutTools.querySelectorAll('.seg button')].forEach((b) => { b.dataset.t = b.textContent; }); // set 376: the bold on-state keeps the button's width (style.css)
    const VK = [1, 0, 2]; // ขึ้น-ลง · ซ้าย-ขวา · หมุน °
    [...vBtns].forEach((b, k) => { b.onclick = () => { S.v = VK[k]; save(); drawTable(); }; });
    ppIn.onchange = () => { S.pp = ppIn.checked; save(); commit(); syncUi(); };
    function seq() { const a = [...Array(S.N).keys()]; return S.pp ? a.concat(a.slice(1, -1).reverse()) : a; }
    function tick() { const s = seq(); seqPos = (seqPos + 1) % s.length; fcur = s[seqPos]; draw(); timer = setTimeout(tick, S.ms + (fcur === 0 ? S.hold : 0)); }
    function stop() { if (timer) { clearTimeout(timer); timer = null; } playB.textContent = '▶ เล่น'; }
    playB.onclick = () => { if (timer) return stop(); if (tool !== 'look') setTool('look'); seqPos = Math.max(0, seq().indexOf(fcur)); playB.textContent = '⏸ หยุด'; timer = setTimeout(tick, S.ms + (fcur === 0 ? S.hold : 0)); };
    dlg.addEventListener('close', stop, { once: true });

    // table: rows in the parts-list order (top = front), one value type at a time, frame 1 locked
    const tabEl = cutFold.querySelector('table.pxed-cuttab');
    const shown = (v) => (S.v === 1 ? -v || 0 : v); // set 371b A1: in ขึ้น-ลง the box and its ▲ go up (+ = up on screen)
    let tabKey = '', hidK = '', hid = new Set();
    // set 376 D1 E1 F1: an eye on each row hides that row in the table only (the part stays on the picture); hidden rows fold into one "ซ่อนอยู่" line; remembered per picture ('<state key>:hide', not in the undo history)
    function hidSet() { if (hidK !== KEY) { hidK = KEY; try { hid = new Set(JSON.parse(localStorage.getItem(KEY + ':hide') || '[]').map(Number)); } catch { hid = new Set(); } } return hid; }
    function hideRow(id, on) { const hs = hidSet(); if (on) hs.add(id); else hs.delete(id); try { localStorage.setItem(KEY + ':hide', JSON.stringify([...hs])); } catch { /* storage off */ } tabKey = ''; drawTable(); draw(); requestAnimationFrame(fitNow); }
    function drawTable() {
      [...vBtns].forEach((b, k) => b.classList.toggle('on', VK[k] === S.v));
      const hs = hidSet(), shownP = [...S.parts].reverse().filter((p) => !hs.has(p.id)), hidP = [...S.parts].reverse().filter((p) => hs.has(p.id));
      const key = [S.N, S.v, S.sel, ...S.parts.map((p) => p.id + ':' + p.name + (hs.has(p.id) ? ':h' : ''))].join('|');
      if (key === tabKey && tabEl.isConnected) { // set 376 B1: same rows → only the numbers change, so the box keeps focus (↑ ↓ again) and a held ▲▼ keeps going
        tabEl.querySelectorAll('tr[data-pid]').forEach((tr) => { const p = part(+tr.dataset.pid); if (p) tr.querySelectorAll('input').forEach((el, f) => { const v = String(shown(S.table[p.id][f][S.v])); if (el.value !== v) el.value = v; }); });
      } else {
      tabKey = key;
      const head = h('tr', {}, h('th', {}, 'ชิ้น \\ เฟรม'), ...Array.from({ length: S.N }, (_, f) => h('th', { 'data-f': f, class: 'pxed-fh', title: 'ดูเฟรมนี้', onclick: () => showF(f) }, f ? String(f + 1) : '1 ★')));
      const rows = shownP.map((p) => h('tr', { class: p.id === S.sel ? 'sel' : '', 'data-pid': p.id },
        h('th', { class: 'pxed-rowh', onclick: () => pick(p.id) }, h('button', { class: 'ghost pxed-roweye', title: 'ซ่อนแถวนี้ในตาราง (ชิ้นบนภาพยังอยู่)', 'aria-label': 'ซ่อนแถว ' + p.name, onclick: (e) => { e.stopPropagation(); hideRow(p.id, true); } }, h('i', { class: 'pxed-eyemark' })), h('i', { style: `background:${colOf(p.id)}` }), p.name),
        ...Array.from({ length: S.N }, (_, f) => h('td', { 'data-f': f, class: f ? '' : 'lock' }, h('input', { type: 'number', step: 1, value: shown(S.table[p.id][f][S.v]), disabled: f === 0, 'aria-label': `${p.name} เฟรม ${f + 1}`,
          onfocus: () => { if (fcur !== f || tool !== 'rail') showF(f); },
          onchange: (e) => { let v = Math.round(+e.target.value || 0); v = Math.max(-360, Math.min(360, v)); e.target.value = v; S.table[p.id][f][S.v] = shown(v); changed(); } })))));
      if (hidP.length) rows.push(h('tr', { class: 'pxed-hidrow' }, h('th', {}, 'ซ่อนอยู่:'), h('td', { colspan: S.N },
        ...hidP.map((p) => h('button', { class: 'ghost pxed-unhide' + (p.id === S.sel ? ' sel' : ''), title: 'แสดงแถวนี้อีกครั้ง', 'aria-label': 'แสดงแถว ' + p.name, onclick: () => hideRow(p.id, false) }, h('i', { style: `background:${colOf(p.id)}` }), p.name)))));
      tabEl.replaceChildren(head, ...rows);
      }
      const p = part(S.sel); wvName.textContent = 'แถว ' + (p ? p.name : '-') + ' ·';
      wvUnit.textContent = S.v === 2 ? '°' : 'px';
      vHint.textContent = S.v === 1 ? 'บวก = ขึ้น · ลบ = ลง' : S.v === 0 ? 'ลบ = ซ้าย · บวก = ขวา' : 'บวก = ตามเข็มนาฬิกา รอบจุดหมุน'; vHint.title = vHint.textContent;
      msLbl.textContent = S.ms + ' ms · ' + S.N + ' เฟรม';
    }
    // swing helper: the dim placeholder text becomes amplitude + lag boxes
    const wvRow = cutFold.lastElementChild, wvTxt = wvRow.querySelector('.dim'), [wvGo] = wvRow.querySelectorAll('button');
    const wvName = h('span', { class: 'pxed-wvname' }), wvA = h('input', { type: 'number', class: 'pxed-wvin', value: 1, step: 1, 'aria-label': 'ระยะ' }), wvUnit = h('span', { class: 'pxed-wvunit' }), wvL = h('input', { type: 'number', class: 'pxed-wvin', value: 0, min: 0, step: 1, 'aria-label': 'ช้ากว่ากี่เฟรม' });
    const vHint = h('span', { class: 'dim pxed-vhint' }); // set 376: changing text at the end of the row, never squeezing the boxes before it
    wvTxt.replaceWith(h('span', { class: 'row nowrap pxed-wv' }, wvName, 'ระยะ', wvA, wvUnit, '· ช้ากว่า', wvL, 'เฟรม'));
    wvRow.append(h('span', { class: 'sp' }), vHint);
    wvGo.onclick = () => { const vals = waveOf(S, Math.round(+wvA.value || 0), Math.max(0, Math.round(+wvL.value || 0))); vals.forEach((v, f) => { S.table[S.sel][f][S.v] = shown(v); }); changed(); };

    // paint parts / set a pivot on the cut canvas
    function cell(e) { const r = ccv.getBoundingClientRect(), x = Math.floor((e.clientX - r.left) / r.width * EW); return [(MX ? EW - 1 - x : x) - OX, Math.floor((e.clientY - r.top) / r.height * EH) - OY]; } // set 378: picture coords (the margin = outside the picture)
    let paintLast = null; // set 372b: a fast drag joins its points (gaps in a painted edge let เทสีชิ้น leak through)
    // set 372d (owner A1 B1): a right-button drag = pixels of the CHOSEN part under the brush go back to ตัว (the picture stays; other parts untouched)
    function paintAt(e) {
      const [x1, y1] = cell(e), o = Math.floor((brushN - 1) / 2), un = painting === 'un'; let hit = false;
      walk(paintLast || [x1, y1], [x1, y1], (cx, cy) => {
        for (let y = cy - o; y < cy - o + brushN; y++) for (let x = cx - o; x < cx - o + brushN; x++) {
          if (x < 0 || y < 0 || x >= CW || y >= CH) continue;
          const i = y * CW + x;
          if (un) { if (PX[i] && S.sel !== 1 && S.labels[i] === S.sel) { S.labels[i] = 1; hit = true; } } else if (PX[i] && S.labels[i] !== S.sel) { S.labels[i] = S.sel; hit = true; }
        }
      });
      paintLast = [x1, y1];
      if (hit) { cache = {}; frames[0] = frame(0); draw(); }
    }
    // set 371b B1 → set 372b C2 (owner): เทสีชิ้น spreads over the pixels of the part clicked and stops only at other parts (the edge painted with ระบายใส่ชิ้น) and empty pixels — dark lines no longer count
    // set 372d (owner C1): right-click = the touching area of the part clicked (any part) goes back to ตัว
    function fillPart(e, un) {
      const [x0, y0] = cell(e); if (x0 < 0 || y0 < 0 || x0 >= CW || y0 >= CH) return;
      const i0 = y0 * CW + x0, L = S.labels[i0], to = un ? 1 : S.sel;
      if (!PX[i0]) { toast('คลิกบนภาพ (ไม่ใช่ที่ว่าง)'); return; }
      if (un && L === 1) { toast('จุดนี้เป็น "ตัว" อยู่แล้ว'); return; }
      if (!un && L === S.sel) { toast('จุดนี้เป็นชิ้นที่เลือกอยู่แล้ว · คลิกในพื้นที่ที่ขอบชิ้นล้อมไว้'); return; }
      const seen = new Uint8Array(CW * CH), st = [i0]; seen[i0] = 1;
      while (st.length) { const i = st.pop(), x = i % CW, y = (i / CW) | 0; S.labels[i] = to;
        for (const [nx, ny] of [[x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]]) { if (nx < 0 || ny < 0 || nx >= CW || ny >= CH) continue; const j = ny * CW + nx; if (seen[j] || !PX[j] || S.labels[j] !== L) continue; seen[j] = 1; st.push(j); } }
      changed();
    }
    // set 374 (owner B1 C1 G1): the left-rail tools are the paint page's own; after every finished step the parts follow here (replaces the 371b/372b pencil)
    const pack = (d, o) => (d[o + 3] ? (((d[o] << 24) | (d[o + 1] << 16) | (d[o + 2] << 8) | d[o + 3]) >>> 0) : 0);
    function loadPX() { const d = compose().data, ids = new Set(S.parts.map((p) => p.id)); for (let i = 0; i < CW * CH; i++) { const o = i * 4; PX[i] = d[o + 3] ? (((d[o] << 24) | (d[o + 1] << 16) | (d[o + 2] << 8) | d[o + 3]) >>> 0) : 0; if (PX[i] && !ids.has(S.labels[i])) S.labels[i] = 1; } cache = {}; }
    function settle() { // the main picture changed (ทุกเฟรม path; since set 376 F1 the rail tools in cut mode go to settleCf) → PX + parts (G1: ดินสอ / วาง / a new pixel = chosen part · recoloured = its part · moved = its own part) + one cut step
      if (!S || quiet || cur === 'piece' || float || stroke) return;
      if (cur === 'cf') { settleCf(); return; }
      const k = snapN - snapSeen, d = compose().data, N = new Uint32Array(CW * CH); let ch = false;
      for (let i = 0; i < CW * CH; i++) { N[i] = pack(d, i * 4); if (N[i] !== PX[i]) ch = true; }
      if (k <= 0 && !ch) { snapSeen = snapN; cutPlace.clear(); cutPen = false; return; }
      const ids = new Set(S.parts.map((p) => p.id));
      for (let i = 0; i < CW * CH; i++) {
        if (!N[i]) continue; const pl = cutPlace.get(i);
        if (pl && pl[0] === N[i]) S.labels[i] = ids.has(pl[1]) ? pl[1] : S.sel;
        else if (N[i] !== PX[i] && (!PX[i] || cutPen)) S.labels[i] = S.sel;
        if (!ids.has(S.labels[i])) S.labels[i] = 1;
      }
      PX = N; snapSeen = snapN; cutPlace.clear(); cutPen = false; cache = {};
      save(); commit(Math.max(0, k)); rebuild(); drawParts(); drawTable(); draw(); syncUi();
    }
    function settleCf() { // the frame on screen: what differs from the plain frame = that frame's own pixels (S.patch, 0 = cleared; they follow their part, set 376 A1)
      const cd = compose(); if (cd.width !== EW || cd.height !== EH) { cfLast = null; openCf(); pxPaint(); return; } // set 378: the area grew under the open frame → reopen it at the new size
      const d = cd.data, N = new Uint32Array(EW * EH);
      for (let i = 0; i < EW * EH; i++) N[i] = pack(d, i * 4);
      if (cfLast && cfLast.length === N.length && cfLast.every((v, i) => v === N[i])) return; cfLast = N;
      const F0 = frame0(fcur), B = F0.img, P = {}, O = {}, was = patchAt(fcur), ids = new Set(S.parts.map((p) => p.id)); let n = 0, same = true;
      for (let i = 0; i < EW * EH; i++) {
        if (N[i] === B[i]) continue; const key = pk((i % EW) - OX, ((i / EW) | 0) - OY); P[key] = N[i]; n++; // set 378: B1 — the margin can be drawn on too
        const w = was.get(i), pl = cutPlace.get(i); if (!w || w[0] !== N[i]) same = false;
        // set 376 A1: whose pixel — a placed piece keeps its parts · an unchanged one keeps its part · a pencil stroke / a new pixel = the chosen part (374 G1) · else the part it changed
        O[key] = pl && pl[0] === N[i] && ids.has(pl[1]) ? pl[1] : w && w[0] === N[i] && ids.has(w[1]) ? w[1] : N[i] && (!B[i] || cutPen) ? S.sel : (F0.own[i] || S.sel);
      }
      cutPlace.clear(); cutPen = false;
      if (same && n === was.size) return;
      if (!S.pown) S.pown = {}; if (!S.ppose) S.ppose = {};
      if (n) { S.patch[fcur] = P; S.pown[fcur] = O; const R = {}; for (const o of new Set(Object.values(O))) R[o] = poseOf(o, fcur); S.ppose[fcur] = R; } else { delete S.patch[fcur]; delete S.pown[fcur]; delete S.ppose[fcur]; }
      save(); commit();
      if (grow()) { rebuild(); cfLast = null; openCf(); pxPaint(); } else frames[fcur] = frame(fcur); // set 378 E1: drawn near the area edge → the area grows (ROOM kept)
      draw(); syncUi();
    }
    function openCf() { // เฉพาะเฟรมนี้: the frame on screen (its own pixels included) = the picture the left-rail tools work on
      const id = toID(frame(fcur).img), dk = { W: EW, H: EH, data: id, layers: [{ name: 'เฟรม ' + (fcur + 1), data: id, vis: true }], act: 0, undoS: [], redoS: [], dirty: false, z };
      if (cur === 'main') pxStash(); docs.cf = dk; homeK = 'cf'; cfLast = null; pxLoad('cf');
    }
    function leaveCf() { docs.cf = null; homeK = 'main'; cfLast = null; if (cur === 'cf') pxLoad('main'); }
    function labFloat(f) { // G1: a lifted piece keeps the part of every pixel (ย้าย / กลับด้าน / หมุน)
      const L = new Int16Array(f.w * f.h), n = {}, FO = cur === 'cf' ? frame(fcur).own : null; // set 376: on a frame, the parts as that frame shows them
      const w = FO ? EW : CW, hh = FO ? EH : CH; // set 378: the frame doc is the whole area, the main picture is the picture
      for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
        if (!f.d[(y * f.w + x) * 4 + 3]) continue; const X = f.x + x, Y = f.y + y; if (X < 0 || Y < 0 || X >= w || Y >= hh) continue;
        const l = (FO ? FO[Y * w + X] : S.labels[Y * w + X]) || 1; L[y * f.w + x] = l; n[l] = (n[l] || 0) + 1;
      }
      f.lab = L; f.labM = +(Object.keys(n).sort((a, b) => n[b] - n[a])[0] || 1);
    }
    function flush() { commitFloat(); settle(); }
    function leave() { if (cur === 'piece') switchTo(homeK); commitFloat(); setSel(null); settle(); if (cur === 'cf') leaveCf(); stop(); tool = 'look'; }
    function pickAt(e, quietPick) { const [x, y] = cell(e); if (!inE(x, y)) return; const c = (frames[fcur] || frames[0]).img[eI(x, y)]; if (!c) { if (!quietPick) toast('เม็ดนี้โปร่งใส ไม่มีสีให้ดูด'); return; } setColour([c >>> 24, (c >>> 16) & 255, (c >>> 8) & 255, 255]); } // Space held, like the paint page
    ccv.addEventListener('pointerdown', (e) => {
      if (picking) { pickAt(e); return; }
      if ((tool === 'fill' || tool === 'paint') && e.button !== 0 && e.button !== 2) return;
      if (tool === 'fill') { fcur = 0; fillPart(e, e.button === 2); return; }
      if (tool === 'paint' && e.button === 2 && S.sel === 1) { toast('คลิกขวา = คืนเม็ดของชิ้นที่เลือกเป็น "ตัว" · เลือกชิ้นอื่นทางขวาก่อน'); return; }
      if (tool === 'paint') { fcur = 0; painting = e.button === 2 ? 'un' : true; paintLast = null; ccv.setPointerCapture(e.pointerId); paintAt(e); }
      else if (tool === 'pivot') { const [x, y] = cell(e), p = part(S.sel); if (p && inE(x, y)) { p.pivot = [x, y]; changed(); } } // set 378: a pivot may sit in the margin
    });
    ccv.addEventListener('contextmenu', (e) => { if (tool === 'paint' || tool === 'fill') e.preventDefault(); }); // set 372d: right button = back to ตัว, no browser menu
    ccv.addEventListener('pointermove', (e) => { if (picking) pickAt(e, true); else if (painting) paintAt(e); });
    const endStroke = () => { if (painting) { painting = false; changed(); } }; // pointercancel / lost capture (pen leaves, OS gesture) end the stroke too
    for (const ev of ['pointerup', 'pointercancel', 'lostpointercapture']) ccv.addEventListener(ev, endStroke);

    function changed() { save(); commit(); rebuild(); drawParts(); drawTable(); draw(); if (cur === 'cf') { cfLast = null; openCf(); pxPaint(); } syncUi(); } // set 376: the frame open for the left-rail tools follows the table
    const pfN = () => Object.keys(S.patch).filter((f) => +f < S.N).reduce((a, f) => a + Object.keys(S.patch[f]).length, 0);
    // set 364: บันทึกเป็นเฟรม — one new frames round from the parts + table (E1 unstarred · F1 close + show it · G1 clone pad, player ms / ไป-กลับ, holes baked when on)
    const bakeB = h('button', { class: 'pxed-bake', title: 'อบชิ้นส่วนกับตารางเป็นรอบเฟรมใหม่ในขั้นเฟรม (ยังไม่ติดดาว) แล้วปิดหน้าวาด' }, 'บันทึกเป็นเฟรม');
    infoEl.before(bakeB); // set 376: the changing counts stay the last thing in the row
    // set 399: cut work = more than one part, a moved / turned part or a pixel drawn on one frame · S.baked = mark of the state in the last frames round
    const markOf = (s) => { const t = JSON.stringify(['labels', 'parts', 'table', 'N', 'ms', 'pp', 'hold', 'fill', 'patch', 'pown', 'ppose'].map((k) => s[k])); let a = 5381; for (let i = 0; i < t.length; i++) a = ((a * 33) ^ t.charCodeAt(i)) >>> 0; return t.length + '.' + a; };
    function unbaked(s) {
      if (!s || !Array.isArray(s.parts) || !s.table) return false;
      const work = s.parts.length > 1 || Object.values(s.table).some((row) => row.some((c) => c.some((v) => v))) || Object.values(s.patch || {}).some((o) => o && Object.keys(o).length);
      return !!work && s.baked !== markOf(s);
    }
    function bake() { // the sheet as it is now; .save() uploads it as a new frames round (unstarred) and marks this cut work as saved
        flush(); stop(); rebuild();
        // set 378 F1: each frame is big enough for every pixel of every frame (nothing cut), never less room than CLONE_PAD round the picture
        let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
        for (const F of frames) for (let i = 0; i < EW * EH; i++) if (F.img[i]) { const x = (i % EW) - OX, y = ((i / EW) | 0) - OY; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
        const [l, t, rr, b] = x0 === Infinity ? CLONE_PAD : [Math.max(CLONE_PAD[0], -x0), Math.max(CLONE_PAD[1], -y0), Math.max(CLONE_PAD[2], x1 - (CW - 1)), Math.max(CLONE_PAD[3], y1 - (CH - 1))];
        const fw = CW + l + rr, fh = CH + t + b, out = document.createElement('canvas');
        out.width = fw * S.N; out.height = fh; const g = out.getContext('2d');
        frames.forEach((F, f) => { const id = new ImageData(fw, fh), d = id.data; for (let i = 0; i < EW * EH; i++) { const c = F.img[i]; if (!c) continue; const o = ((((i / EW) | 0) - OY + t) * fw + (i % EW) - OX + l) * 4; d[o] = c >>> 24; d[o + 1] = (c >>> 16) & 255; d[o + 2] = (c >>> 8) & 255; d[o + 3] = c & 255; } g.putImageData(id, f * fw, 0); });
        // meta.pad = where the ★ still sits in each frame (รีเฟรมจากภาพ ★ uses it): a still = l / t / r / b · a frame of a sheet with a pad = that pad + l / t / r / b · without one = no pad
        const sp = fr ? r.meta && Array.isArray(r.meta.pad) && r.meta.pad.length === 4 ? r.meta.pad : null : [0, 0, 0, 0];
        const meta = { cols: S.N, rows: 1, fw, fh, n: S.N, ms: S.ms }; if (sp) meta.pad = [l + sp[0], t + sp[1], rr + sp[2], b + sp[3]]; if (S.pp) meta.pingpong = true;
        const holes = frames.reduce((a, F) => a + F.filled.length, 0), f = r.form || 1;
        const note = `ตัดชิ้น · ขยับ จาก${fr ? BX ? `ทั้งชุด ${PIC.sheetN} เฟรม` : `เฟรม ${fi + 1} ของชุด` : 'ภาพนิ่ง'} ${fmtDate(r.t)} · ${S.parts.length} ชิ้น · ${S.N} เฟรม · ${S.ms} ms${S.pp ? ' · ไป-กลับ' : ''}${S.fill ? ` · เติมรู ${holes} จุด` : ''}${pfN() ? ` · วาดแยกเฟรม ${pfN()} จุด` : ''}`;
        const nm = `cut_${S.N}_from_${PIC.name}.png`, mk = markOf(S), key = KEY;
        return { f, save: async () => { const nr = await saveSheet(it, f, out, meta, nm, note, MX, false); if (key === KEY) { S.baked = mk; save(); } return nr; } };
    }
    bakeB.onclick = async () => {
      bakeB.disabled = true; bakeB.textContent = 'กำลังบันทึก…';
      try {
        const bk = bake(), f = bk.f, nr = await bk.save();
        toast(`บันทึกเป็น ${S.N} เฟรมแล้ว (ยังไม่ติดดาว)`);
        close(); if (dlg.open) return; // the owner kept the editor open (unsaved drawing) — the round is saved anyway
        ui.step = 'frames'; ui.form = f; ui.sel = nr.id; render();
      } catch (e) { toast('บันทึกเป็นเฟรมไม่ได้: ' + e.message); }
      finally { bakeB.disabled = false; bakeB.textContent = 'บันทึกเป็นเฟรม'; }
    };
    function open(imgData, pic) {
      stop(); PIC = pic; MX = !!pic.mx; CW = imgData.width; CH = imgData.height; KEY = pic.key; OX = 0; OY = 0; EW = CW; EH = CH; anchor = null; tmp.width = CW; tmp.height = CH; // set 378: the area starts as the picture, rebuild() grows it
      const d = imgData.data; PX = new Uint32Array(CW * CH);
      for (let i = 0; i < CW * CH; i++) { const o = i * 4; if (d[o + 3]) PX[i] = ((d[o] << 24) | (d[o + 1] << 16) | (d[o + 2] << 8) | d[o + 3]) >>> 0; }
      // set 380: ทั้งแผ่น = pic.sheet holds frames 2…N of the sheet as on screen (same size as frame 1; another size = left out)
      BX = Array.isArray(pic.sheet) && pic.sheet.length > 1 ? [null, ...pic.sheet.slice(1).map((sd) => { if (!sd || sd.width !== CW || sd.height !== CH) return new Uint32Array(CW * CH); const a = new Uint32Array(CW * CH), q = sd.data; for (let i = 0; i < CW * CH; i++) a[i] = q[i * 4 + 3] ? pack(q, i * 4) : 0; return a; })] : null;
      S = load();
      if (!S) { D = allBody(pic.side); S = fresh(); if (BX) { if (Number.isInteger(pic.ms) && pic.ms > 0) S.ms = pic.ms; S.pp = !!pic.pp; } } // set 380: a whole sheet starts with its own speed + ไป-กลับ
      if (S.side == null) S.side = pic.side;
      if (!S.patch || typeof S.patch !== 'object') S.patch = {};
      for (const k of ['pown', 'ppose']) if (!S[k] || typeof S[k] !== 'object') S[k] = {}; // set 376 A1 (older saves have none: their per-frame pixels stay on the screen)
      const ids = new Set(S.parts.map((p) => p.id));
      for (let i = 0; i < CW * CH; i++) if (PX[i] && !ids.has(S.labels[i])) S.labels[i] = 1; // pixels drawn since = ตัว
      ccv.classList.toggle('flipx', MX); fcur = 0; hist = [snap()]; hpx = [0]; hpos = 0; snapSeen = snapN; cfLast = null; save();
      ppIn.checked = !!S.pp; swSync(); rebuild(); drawParts(); drawTable(); setTool('look');
    }
    return { get W() { return CW; }, get H() { return CH; }, open, bake, unbaked, // zoom fits the PICTURE, not the grown area (set 378 A1: a stale zoom after grow() made the eye's fitNow shrink the picture ×6→×5; the margin scrolls instead)
      draw, edge: (g, zz) => edge(g, zz), stop, step: stepF, undo: () => goHist(-1), redo: () => goHist(1), canU: () => hpos > 0, canR: () => hpos < hist.length - 1, rail, settle, flush, leave, labFloat, isRail: () => tool === 'rail', tool: () => tool, hint: () => (TOOLS.find((x) => x[0] === tool) || [0, ''])[1] };
  })();
  dlg.classList.add('pxed-dlg'); dlg.addEventListener('cancel', onCancel);
  palette(); myPalette(); if (palTop) setColour(palTop); syncUi(); paint(); // set 357: a click would turn the spotlight on · 357b: the most used colour, not the first swatch of the sorted rows
  dsDraw(); dsStar(); skDraw(); if (isChar) { skRuns.editor = true; setTimeout(skPoll, 0); } // after showModal (skPoll stops when the dialog is closed)
  dlg.showModal(); cv.focus({ preventScroll: true }); if (fr) tick();
  requestAnimationFrame(() => { // set 315 (owner A1): fit the zoom to the REAL picture box now it is laid out (fitZ above is only a guess from the window size)
    const st = stageEl, cs = getComputedStyle(st), padX = parseFloat(cs.paddingLeft) + parseFloat(cs.paddingRight) + 4, padY = parseFloat(cs.paddingTop) + parseFloat(cs.paddingBottom) + 4;
    const nz = Math.min(16, Math.floor(Math.min((st.clientWidth - padX) / W, (st.clientHeight - padY) / H)));
    if (dlg.open && nz >= 2 && nz !== z) { z = nz; syncUi(); paint(); }
  });
}

// ---------- queue / library / new item ----------
function queueDialog(it) {
  const body = $('dlgBody');
  const ta = h('textarea', { rows: 5, placeholder: 'เช่น เขียนพรอมต์ร่าง 1 ให้ตัวนี้ · ตัดพื้นภาพที่ติดดาว · วิดีโอมาแล้ว แตกเฟรมให้หน่อย' });
  const step = STEPS.find(([k]) => k === ui.step);
  let task = '';
  const vid = it.kind === 'character' ? pick(it, 'video', ui.form, ui.move) : null;
  const preset = h('button', { class: 'primary', disabled: !vid || job.state === 'run', title: vid ? '' : 'ต้องติดดาววิดีโอของร่าง/ท่านี้ก่อน', onclick: () => { $('dlg').close(); startFrames(it, vid); } }, 'ตัดเฟรม + สร้างเงา (ทำเลย)');
  const stl = it.kind === 'character' ? pick(it, 'still', ui.form) || latest(it, 'still', ui.form) : null;
  body.replaceChildren(h('h3', { style: 'margin-top:0' }, `ส่งงานให้ Claude: ${it.id} ${it.name || ''}`),
    showOld && it.kind === 'character' ? h('div', { class: 'tools' }, h('button', { class: 'primary', disabled: !stl, onclick: () => { $('dlg').close(); sendCheck(it, stl); } }, 'ตรวจภาพ + เขียนพรอมต์วิดีโอ'), h('span', { class: 'small dim' }, stl ? `ภาพนิ่งร่าง ${ui.form} ${stl.star ? 'ที่ติดดาว' : 'ล่าสุด'}` : 'วางภาพนิ่งก่อน')) : null,
    showOld && it.kind === 'character' ? h('div', { class: 'tools' }, preset, h('span', { class: 'small dim' }, vid ? 'โปรแกรมทำเองทันที ไม่ต้องรอ Claude · ช่องข้อความด้านล่างไว้สำหรับงานอื่นที่ต้องให้ Claude คิด' : 'ติดดาววิดีโอในขั้น "วิดีโอ" ก่อน ปุ่มนี้จึงจะกดได้')) : null,
    h('p', { class: 'small dim' }, `งานจะเข้าคิว พอคุณบอก Claude ว่า "ดูคิว" Claude จะทำทุกงานที่รออยู่ (ตอนนี้อยู่ขั้น: ${step ? step[1] : ''} ร่าง ${ui.form})`), ta,
    h('div', { class: 'tools' }, h('button', {
      class: 'primary', onclick: () => {
        const t = ta.value.trim(); if (!t) return;
        hub.queue.push({ id: uid('q'), item: it.id, task: task || undefined, video: task && vid ? vid.id : undefined, step: ui.step, form: ui.form, move: ui.move, t: new Date().toISOString(), text: t, state: 'open', reply: '' });
        $('dlg').close(); save().then(() => { toast('ส่งเข้าคิวแล้ว'); render(); });
      },
    }, 'ส่งเข้าคิว'), h('button', { onclick: () => $('dlg').close() }, 'ยกเลิก')));
  $('dlg').showModal(); ta.focus();
}
function renderQueue(m) {
  const open = hub.queue.filter((q) => q.state === 'open'), done = hub.queue.filter((q) => q.state === 'done').reverse(), cancel = hub.queue.filter((q) => q.state === 'cancel').reverse();
  m.append(h('h2', {}, 'งานที่ส่งถึง Claude'));
  m.append(h('div', { class: 'job' + (open.length ? '' : ' done') }, open.length
    ? [h('b', {}, `มี ${open.length} งานรอ Claude`), h('span', { class: 'small' }, 'พิมพ์ "ดูคิว" ในแชท Claude จะทำทุกงานที่รอ แล้วเขียนผลกลับมาที่นี่')]
    : [h('b', {}, 'ไม่มีงานค้าง'), h('span', { class: 'small' }, 'เปิดตัวละคร แล้วกด "ส่งงานให้ Claude"')]));
  const go = (q, step) => { const it = hub.items[q.item]; ui.tab = it ? tabOf(it) : 'chars'; ui.step = step; ui.form = q.form || 1; if (q.move) ui.move = q.move; openItem(q.item); };
  const card = (q) => {
    const it = hub.items[q.item];
    const state = q.state === 'open' ? ['รอ Claude', 'wait'] : q.state === 'done' ? [q.by === 'auto' ? 'โปรแกรมทำเสร็จ' : q.result === 'fail' ? 'ตรวจไม่ผ่าน' : q.task === 'check+veo' ? 'ตรวจผ่าน' : 'เสร็จแล้ว', q.result === 'fail' ? 'wait' : 'ok'] : ['ยกเลิกแล้ว', 'off'];
    return h('div', { class: 'q q-' + state[1], style: `--c: ${tribeVar(it?.tribe)}` },
      h('div', { class: 'row nowrap' }, h('b', { class: 'ell', style: 'font-size:17px' }, `${q.item} ${it?.name || ''}`),
        h('span', { class: 'sp' }), q.state === 'open' ? null : h('span', { class: 'pill st' }, state[0])), // open cards sit under the "รอ Claude" heading already
      h('div', { class: 'small dim' }, h('span', { class: 'pill' }, taskTh(q)), ` ร่าง ${q.form || 1}${q.move ? ' · ท่า' + moveTh(q.move) : ''} · ส่งเมื่อ ${fmtDate(q.t)}`),
      q.task ? null : h('div', { style: 'white-space:pre-wrap;margin-top:4px' }, q.text),
      q.reply ? h('div', { class: 'small', style: 'margin-top:6px;white-space:pre-wrap' }, (q.by === 'auto' ? 'โปรแกรม: ' : 'Claude: ') + q.reply) : null,
      q.state === 'done' && nextTh(q) ? h('div', { class: 'small next' }, nextTh(q)) : null,
      h('div', { class: 'tools' },
        q.state === 'done' && q.task === 'check+veo' ? (q.result === 'fail' ? h('button', { class: 'primary', onclick: () => go(q, 'prompt') }, 'เปิดขั้นพรอมต์') : h('button', { class: 'primary', onclick: () => go(q, 'veoin') }, 'เปิดภาพส่ง Veo (แท็บพรอมต์)'))
          : q.state === 'done' && q.task === 'frames+shadow' ? [h('button', { class: 'primary', onclick: () => go(q, 'frames') }, 'เปิดขั้นเฟรม'), h('button', { onclick: () => go(q, 'shadow') }, 'เปิดขั้นเงา')] : h('button', { class: 'ghost', onclick: () => go(q, q.step || 'still') }, 'เปิดตัวนี้'),
        q.state === 'open' ? h('button', { class: 'ghost', onclick: () => { q.state = 'cancel'; save().then(render); } }, 'ยกเลิกงานนี้') : null));
  };
  // set 246 UI pass: what each task does is said once here, not on every card; finished / cancelled lists fold away
  const kinds = [...new Set(open.map((q) => q.task || 'other'))];
  if (open.length) m.append(h('div', { class: 'small dim qhelp' }, kinds.map((k) => h('div', {}, h('b', {}, (TASK_TH[k] || 'งานอื่น') + ': '),
    k === 'frames+shadow' ? 'แตกวิดีโอที่ติดดาวเป็น 32 เฟรม → ใส่ในขั้น "เฟรม" → วางเงาเริ่มต้น'
      : k === 'check+veo' ? 'ตรวจภาพตามกฎ → ผ่าน: ตัดพื้น + ภาพส่ง Veo + พรอมต์วิดีโอ · ไม่ผ่าน: เหตุผล + พรอมต์ Gemini รุ่นแก้' : 'Claude ทำตามข้อความในการ์ด'))));
  if (open.length) m.append(h('h3', {}, `รอ Claude (${open.length})`), h('div', { class: 'qgrid' }, open.map(card)));
  for (const [title, list, isOpen] of [['เสร็จแล้ว', done, !open.length], ['ยกเลิก', cancel, false]])
    if (list.length) m.append(h('details', { class: 'qfold', open: isOpen || undefined }, h('summary', {}, h('b', {}, `${title} (${list.length})`)), h('div', { class: 'qgrid' }, list.map(card))));
}
// ---------- team + size (owner set 246: A scene on/off · B1 free slider + pixel snaps · C1 saved per creature + Godot export · D1 our 6, any slot changeable) ----------
// Background + slot feet points come from the Godot battle test (automon-scratch g/tests/s240_cuts.gd TEAMDUMP=1, 1920×1061, our half).
// Slot k = the game's row*2+lane on our side (row 0 = next to the middle, lane 0 = back, 1 = front).
const TEAM_BG = 'hub/_team/arena_battle_noui_1920x1061.png', TEAM_BG_OLD = 'hub/_team/arena_battle_1920x1061.png', TEAM_W = 1920, TEAM_H = 1061;
const TEAM_SLOTS = [[0.3607, 0.6311], [0.3907, 0.8079], [0.2493, 0.6311], [0.2449, 0.8079], [0.1379, 0.6311], [0.0991, 0.8079]];
const TEAM_IDS = ['HL-1', 'PL-1', 'WY-1', 'PT-1', 'SF-1', 'WN-1'];
const TEAM_SNAPS = [1, 1.5, 2, 2.5, 3];
const TEAM_GRID = [[4, 2, 0], [5, 3, 1]]; // cards laid out like the screen: back row on top, left to right
// scale k = screen px per picture px in the 1920×1061 battle view (1 = the picture at its own size); pixel sprites look even at whole/half steps
const teamDefaultK = (hgt) => (hgt <= 256 ? 2 : +(180 / hgt).toFixed(3));
function teamCfg() {
  const t = hub.settings.team && typeof hub.settings.team === 'object' ? hub.settings.team : (hub.settings.team = {});
  if (!Array.isArray(t.ids) || t.ids.length !== 6) t.ids = TEAM_IDS.slice();
  if (typeof t.showBg !== 'boolean') t.showBg = true;
  if (!Array.isArray(t.forms) || t.forms.length !== 6) t.forms = [1, 1, 1, 1, 1, 1]; // set 267 B1: form per slot (1 or 3)
  return t;
}
// owner set 262 (A1 C1): the team tab draws each creature's shadow from the shadow tab's values. SAME math as renderShadow
// (castGeo / silCanvas / warp / oval) — change both. fv = the frame as shown (mirrored when the still step shows it mirrored),
// sd = { feet (fractions of fv), cast, oval }, C = feet point on screen, sw/sh = drawn size, T = screen px per tile, k = camera squash
function drawUnitShadow(g, fv, sd, C, sw, sh, T, k) {
  const cast = sd.cast || SHADOW_DEFAULT.cast, o = { ...SHADOW_DEFAULT.oval, ...(sd.oval || {}) }, feet = sd.feet;
  const fw = fv.width, fh = fv.height, D = sunDir(), m = (cast.len ?? 1) * SUN_REACH;
  const bx = C.x + (cast.ox || 0) * T, by = C.y + (cast.oy || 0) * T * k;
  const a = sw / fw, c = -(sh / fh) * m * D.x, dd = -(sh / fh) * m * D.z * k;
  const e = bx - a * feet[0] * fw - c * feet[1] * fh, ff = by - dd * feet[1] * fh, silH = Math.max(1, Math.round(feet[1] * fh));
  const P = (u, v) => ({ x: a * u + c * v + e, y: dd * v + ff });
  const K = cast.k || {}, off = (pt, kk) => ({ x: pt.x + ((K[kk] || [0, 0])[0]) * T, y: pt.y + ((K[kk] || [0, 0])[1]) * T * k });
  const q = { tl: off(P(0, 0), 'tl'), tr: off(P(fw, 0), 'tr'), bl: off(P(0, silH), 'bl'), br: off(P(fw, silH), 'br') };
  if ((cast.len ?? 1) > 0 && silH > 0) {
    const bl = Math.round((cast.blur ?? 0.3) * 0.12 * fh), pad = bl * 2 + 1;
    const base = document.createElement('canvas'); base.width = fw; base.height = silH;
    const b2 = base.getContext('2d'); b2.drawImage(fv, 0, 0, fw, silH, 0, 0, fw, silH);
    b2.globalCompositeOperation = 'source-in'; b2.fillStyle = 'rgb(13,18,33)'; b2.fillRect(0, 0, fw, silH);
    b2.globalCompositeOperation = 'destination-in'; const fd = b2.createLinearGradient(0, silH, 0, 0); fd.addColorStop(0, '#000'); fd.addColorStop(1, 'rgba(0,0,0,.35)'); b2.fillStyle = fd; b2.fillRect(0, 0, fw, silH);
    const sil = document.createElement('canvas'); sil.width = fw + pad * 2; sil.height = silH + pad * 2;
    const sg2 = sil.getContext('2d'); if (bl > 0) sg2.filter = `blur(${bl}px)`; sg2.drawImage(base, pad, pad);
    const L = (u, t) => ({ x: (q.tl.x + (q.tr.x - q.tl.x) * u) * (1 - t) + (q.bl.x + (q.br.x - q.bl.x) * u) * t, y: (q.tl.y + (q.tr.y - q.tl.y) * u) * (1 - t) + (q.bl.y + (q.br.y - q.bl.y) * u) * t });
    const N = Object.values(K).some((v) => v[0] || v[1]) ? 40 : 1, u0 = -pad / fw, u1 = (fw + pad) / fw; // set 393: no corner moved = one affine piece, one draw (strips overlap 1 row and showed as dark lines)
    // strips go to a full-alpha layer first, then the layer gets the strength once (strips overlap 1 row; alpha per strip made stripes)
    const lay = document.createElement('canvas'); lay.width = g.canvas.width; lay.height = g.canvas.height;
    const lg = lay.getContext('2d'); lg.imageSmoothingEnabled = true;
    for (let i = 0; i < N; i++) {
      const y0 = (sil.height * i) / N, y1 = (sil.height * (i + 1)) / N, t0 = (y0 - pad) / silH, t1 = (y1 - pad) / silH;
      const A = L(u0, t0), B = L(u1, t0), Cc = L(u0, t1);
      const aa = (B.x - A.x) / sil.width, bb = (B.y - A.y) / sil.width, cc = (Cc.x - A.x) / (y1 - y0), d2 = (Cc.y - A.y) / (y1 - y0);
      lg.setTransform(aa, bb, cc, d2, A.x - cc * y0, A.y - d2 * y0);
      lg.drawImage(sil, 0, y0, sil.width, Math.min(sil.height - y0, y1 - y0 + 1), 0, y0, sil.width, Math.min(sil.height - y0, y1 - y0 + 1));
    }
    g.save(); g.setTransform(1, 0, 0, 1, 0, 0); g.globalAlpha = Math.max(0.05, cast.str ?? 0.5); g.drawImage(lay, 0, 0); g.restore();
  }
  if (o.on !== false) {
    const ox = C.x + o.dx * T, oy = C.y + o.dy * T * k, rw = o.w * T / 2, rh = Math.max(2, o.h * T * k / 2);
    g.save(); g.translate(ox, oy); g.scale(1, rh / rw);
    const rg = g.createRadialGradient(0, 0, 0, 0, 0, rw); rg.addColorStop(0, `rgba(0,0,0,${0.55 * o.a})`); rg.addColorStop(0.6, `rgba(0,0,0,${0.35 * o.a})`); rg.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = rg; g.beginPath(); g.arc(0, 0, rw, 0, Math.PI * 2); g.fill(); g.restore();
  }
}
// owner set 262 (C1): the team tab plays the ★ idle frames (8 PixelLab frames) of every creature; the whole frame, not trimmed
const teamFrCache = new Map();
function teamFrames(r) {
  if (!teamFrCache.has(r.id)) teamFrCache.set(r.id, loadImg(r.file).then((img) => {
    const n = r.meta.n || r.meta.cols * r.meta.rows, cells = [];
    for (let i = 0; i < n; i++) cells.push(keyed(img, ...sheetFrame(img, r.meta, i)));
    const mir = mirrorOf(r), views = cells.map((c) => { if (!mir) return c; const v = document.createElement('canvas'); v.width = c.width; v.height = c.height; const g = v.getContext('2d'); g.translate(c.width, 0); g.scale(-1, 1); g.drawImage(c, 0, 0); return v; });
    return { c: cells[0], cells, views, w: r.meta.fw, h: r.meta.fh, x0: 0, y0: 0, r, seq: frameSeq(r.meta), ms: Math.max(30, r.meta.ms || 150), fi: 0 };
  }).catch(() => null));
  return teamFrCache.get(r.id);
}
let teamAnim = 0;
// the picture the game will show: the cut of the starred form-1 still, else that still
function teamRound(it) { return usedPic(it, 1); } // owner set 248: the picture in use, from the still step
const teamSprCache = new Map();
function teamSprite(r) {
  if (!teamSprCache.has(r.id)) teamSprCache.set(r.id, loadImg(r.file).then((img) => {
    const c = keyed(img), p = c.getContext('2d').getImageData(0, 0, c.width, c.height).data;
    let x0 = c.width, y0 = c.height, x1 = -1, y1 = -1;
    for (let y = 0; y < c.height; y++) for (let x = 0; x < c.width; x++) if (p[(y * c.width + x) * 4 + 3] > 8) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    if (x1 < 0) return null;
    const o = document.createElement('canvas'); o.width = x1 - x0 + 1; o.height = y1 - y0 + 1;
    o.getContext('2d').drawImage(c, x0, y0, o.width, o.height, 0, 0, o.width, o.height);
    return { c: o, w: img.naturalWidth, h: img.naturalHeight, x0, y0, r }; // r = the round (its form picks scale / shadow, set 267); x0/y0 = where the trimmed sprite sits in the whole picture
  }).catch(() => null));
  return teamSprCache.get(r.id);
}
// set 246 UI pass: big canvas cropped to our half + one side panel for the picked creature (mini formation, size, position, feet).
// Owner picks: creatures are LOCKED to their slot (drag on the picture = swap slots); a creature can be unlocked (items[ID].free) and
// then dragged freely, even floating; slot buttons in the panel swap by drag for every creature. The feet point is the SAME value
// as the shadow tab (items[ID].shadow.feet, owner B1), so the shadow keeps matching the feet. No wheel sizing; Ctrl+Z undo.
const TEAM_CROP = { x: 0, y: 330, w: 1100, h: 731 }; // our half of the 1920×1061 battle view
const teamUndo = [], teamRedo = [];
let teamApi = null; // keyboard hooks of the open team tab
function teamSnap() {
  const t = teamCfg(), ids = new Set(t.ids.filter(Boolean));
  for (const it of Object.values(hub.items)) if (it.scale || it.scale3 || it.offset || it.rot || it.free || it.shadow || it.shadow3) ids.add(it.id);
  const items = {};
  for (const id of ids) { const it = hub.items[id]; if (it) items[id] = { scale: it.scale || null, scale3: it.scale3 || null, offset: it.offset || null, rot: it.rot || 0, free: !!it.free, shadow: it.shadow || null, shadow3: it.shadow3 || null }; }
  return JSON.stringify({ ids: t.ids.slice(), forms: t.forms.slice(), items, rows: hub.settings.sizeRows || null }); // rows = order of the size page (set 395)
}
function teamPush() { const s = teamSnap(); if (teamUndo[teamUndo.length - 1] !== s) teamUndo.push(s); if (teamUndo.length > 60) teamUndo.shift(); teamRedo.length = 0; }
function teamRestore(s) {
  const o = JSON.parse(s), t = teamCfg(); t.ids = o.ids; if (o.forms) t.forms = o.forms; if (o.rows) hub.settings.sizeRows = o.rows; else delete hub.settings.sizeRows;
  for (const it of Object.values(hub.items)) {
    const v = o.items[it.id];
    if (!v) { delete it.scale; delete it.scale3; delete it.offset; delete it.rot; delete it.free; continue; }
    if (v.rot) it.rot = v.rot; else delete it.rot;
    for (const key of ['scale', 'scale3', 'offset', 'shadow', 'shadow3']) { if (v[key]) it[key] = v[key]; else delete it[key]; }
    if (v.free) it.free = true; else delete it.free;
  }
}
function renderTeam(m) {
  clearInterval(teamAnim); teamAnim = 0;
  if (!showOld && ui.sizeView !== 'field') return renderSizes(m); // owner set 393 A1 B2: every creature x form in tribe rows (sizes.js); the 6 slots stay behind a view button
  const t = teamCfg();
  const sizeOnly = !showOld; // owner set 262 A1: only the size is set here; position = slot centre + feet / shadow from the shadow tab
  if (ui.teamSel == null) ui.teamSel = 1;
  if (ui.teamWhole == null) ui.teamWhole = false;
  ui.teamFeet = false; // feet mode never survives a re-render
  const chars = Object.values(hub.items).filter((it) => it.kind === 'character' && !it.boss); // set 349c: bosses are not team members
  const crop = ui.teamWhole ? { x: 0, y: 0, w: TEAM_W, h: TEAM_H } : TEAM_CROP;
  const cv = h('canvas', { width: crop.w, height: crop.h, class: 'team-cv', tabindex: 0, 'aria-label': 'ทีมจำลอง 6 ช่องบนฉากต่อสู้ คลิกเพื่อเลือก ลากเพื่อสลับหรือย้าย' });
  const sprs = new Array(6).fill(null), boxes = new Array(6).fill(null), anchors = new Array(6).fill(null);
  let drag = null;
  let bg = null;
  // set 267 B1: each slot shows form 1 or 3 (t.forms); size and shadow are kept per form (scale / scale3, shadow / shadow3)
  const fOf = (k) => (t.forms[k] === 3 ? 3 : 1), formOf = (r) => (r?.form === 3 ? 3 : 1);
  const SC = (it, s) => it?.[fk('scale', formOf(s?.r))], SH = (it, r) => it?.[fk('shadow', formOf(r))];
  const stale = (it, s) => { const c = SC(it, s); return !sizeOnly && !!(s && c && Array.isArray(c.size) && (c.size[0] !== s.w || c.size[1] !== s.h)); }; // size was set on another picture
  const kOf = (it, s) => { const c = SC(it, s); return c && typeof c.k === 'number' && !stale(it, s) ? c.k : teamDefaultK(s ? s.h : 180); };
  const rotOf = (it) => (!sizeOnly && it?.free && Number.isFinite(it.rot) ? it.rot : 0); // degrees clockwise on screen, around the feet (owner B1/C1 set 247: unlocked only)
  const offOf = (it) => (!sizeOnly && it?.free && it.offset && typeof it.offset === 'object' ? [Number(it.offset.x) || 0, Number(it.offset.y) || 0] : [0, 0]);
  // feet from the shadow tab count only when they were set on this same picture (same round, or same pixel size)
  const feetLinked = (it, s, r) => { const d = SH(it, r); return !!(d && Array.isArray(d.feet) && s && r && (d.round === r.id || (Array.isArray(d.size) && d.size[0] === s.w && d.size[1] === s.h))); };
  const feetOther = (it, s, r) => { const d = SH(it, r); return !!(d && Array.isArray(d.feet) && !feetLinked(it, s, r)); };
  const shadowOf = (it, s, r) => { // the shadow-tab values for the frame showing now (a frame with its own shadow uses that one)
    if (!feetLinked(it, s, r)) return null;
    const d = SH(it, r), own = s.cells && sameSheet(it, d.round, r) && d.frames?.[s.fi];
    return own ? { ...d, feet: own.feet || d.feet, cast: own.cast || d.cast } : d;
  };
  const anchorOf = (it, s, r) => { const sd = shadowOf(it, s, r); return sd ? [sd.feet[0] * s.w - s.x0, sd.feet[1] * s.h - s.y0] : [s.c.width / 2, s.c.height]; }; // picture px of the (trimmed) sprite, unmirrored
  const slotXY = (k) => [TEAM_SLOTS[k][0] * TEAM_W - crop.x, TEAM_SLOTS[k][1] * TEAM_H - crop.y];
  const byDepth = [0, 1, 2, 3, 4, 5].sort((a, b) => TEAM_SLOTS[a][1] - TEAM_SLOTS[b][1]); // back row first
  function place(k) { // where slot k's creature is drawn: box [x, y, w, h] + the feet point on screen
    const it = hub.items[t.ids[k]], s = sprs[k], r = s?.r || teamRound(it);
    if (!s || !it || !r) return null;
    const kk = kOf(it, s), [ax, ay] = anchorOf(it, s, r), mir = mirrorOf(r);
    const w = Math.round(s.c.width * kk), hh = Math.round(s.c.height * kk);
    const [sx, sy] = slotXY(k), [ox, oy] = offOf(it), fx = sx + ox, fy = sy + oy;
    const adx = (mir ? s.c.width - ax : ax) * kk;
    return { box: [Math.round(fx - adx), Math.round(fy - ay * kk), w, hh], feet: [fx, fy], s, r, it, kk, mir };
  }
  function draw() {
    const g = cv.getContext('2d');
    g.imageSmoothingEnabled = true;
    if (t.showBg && bg) g.drawImage(bg, crop.x, crop.y, crop.w, crop.h, 0, 0, crop.w, crop.h);
    else {
      g.fillStyle = '#2a2d33'; g.fillRect(0, 0, crop.w, crop.h);
      g.strokeStyle = '#3d424c'; g.lineWidth = 2; g.beginPath();
      for (const yy of [0.6311, 0.8079]) { g.moveTo(0, yy * TEAM_H - crop.y); g.lineTo(crop.w, yy * TEAM_H - crop.y); }
      g.stroke();
    }
    for (let k = 0; k < 6; k++) { // slot marks: where the game puts each slot's feet
      const [x, y] = slotXY(k), on = ui.teamSel === k;
      g.save(); g.strokeStyle = on ? '#ffd34d' : 'rgba(255,255,255,0.35)'; g.lineWidth = on ? 3 : 2; g.setLineDash(on ? [] : [6, 5]);
      g.beginPath(); g.ellipse(x, y, 46, 13, 0, 0, Math.PI * 2); g.stroke(); g.restore();
      if (!hub.items[t.ids[k]]) { g.fillStyle = 'rgba(255,255,255,0.6)'; g.font = '600 22px "Leelawadee UI", sans-serif'; g.textAlign = 'center'; g.fillText(`ช่อง ${k + 1} ว่าง`, x, y - 22); }
    }
    g.imageSmoothingEnabled = false;
    const swapping = drag?.moved && drag.kind === 'swap';
    if (sizeOnly) for (const k of byDepth) { // shadows first, so no shadow covers a creature
      const p = place(k); if (!p || (swapping && drag.k === k)) continue;
      const sd = shadowOf(p.it, p.s, p.r); if (!sd) continue;
      const fv = p.s.views ? p.s.views[p.s.fi] : (() => { const v = document.createElement('canvas'); v.width = p.s.c.width; v.height = p.s.c.height; const vg = v.getContext('2d'); if (p.mir) { vg.translate(v.width, 0); vg.scale(-1, 1); } vg.drawImage(p.s.c, 0, 0); return v; })();
      const feetV = [p.mir ? 1 - (sd.feet[0] * p.s.w - p.s.x0) / p.s.c.width : (sd.feet[0] * p.s.w - p.s.x0) / p.s.c.width, (sd.feet[1] * p.s.h - p.s.y0) / p.s.c.height];
      const T = p.s.h * p.kk * TILE / SPR_H, kq = Math.sin((hub.settings.camPitch || 40) * Math.PI / 180);
      drawUnitShadow(g, fv, { ...sd, feet: feetV }, { x: p.feet[0], y: p.feet[1] }, p.box[2], p.box[3], T, kq);
      g.imageSmoothingEnabled = false;
    }
    for (const k of byDepth) {
      const p = place(k);
      boxes[k] = p ? p.box : null; anchors[k] = p ? p.feet : null;
      if (!p) continue;
      if (p.it.free && (p.feet[0] !== slotXY(k)[0] || p.feet[1] !== slotXY(k)[1])) { // unlocked + moved: dotted line from the slot to the feet
        const [sx, sy] = slotXY(k); g.save(); g.strokeStyle = 'rgba(140,200,255,0.8)'; g.lineWidth = 2; g.setLineDash([4, 4]);
        g.beginPath(); g.moveTo(sx, sy); g.lineTo(p.feet[0], p.feet[1]); g.stroke(); g.restore();
      }
      if (swapping && drag.k === k) continue; // drawn under the pointer below
      g.save(); turn(g, p); paint(g, p.s, p.r, ...p.box); g.restore();
    }
    const b = boxes[ui.teamSel];
    if (b && !swapping) {
      const free = hub.items[t.ids[ui.teamSel]]?.free;
      g.save(); const ps = place(ui.teamSel); if (ps) turn(g, ps); g.strokeStyle = free ? '#8cc8ff' : '#ffd34d'; g.lineWidth = 3; g.setLineDash([10, 6]); g.strokeRect(b[0] - 5, b[1] - 5, b[2] + 10, b[3] + 10); g.restore();
    }
    if (ui.teamFeet && anchors[ui.teamSel]) { // feet mode: a cross where the feet meet the ground
      const [x, y] = anchors[ui.teamSel];
      g.save(); g.strokeStyle = '#000'; g.lineWidth = 5;
      for (const c of ['#000', '#ff5ad1']) { g.strokeStyle = c; g.lineWidth = c === '#000' ? 5 : 2; g.beginPath(); g.moveTo(x - 22, y); g.lineTo(x + 22, y); g.moveTo(x, y - 22); g.lineTo(x, y + 22); g.stroke(); }
      g.restore();
    }
    if (swapping && boxes[drag.k]) { // the dragged creature follows the pointer; the slot it would land on lights up
      const tk = dropSlot();
      if (tk != null && tk !== drag.k) {
        const [tx, ty] = slotXY(tk); g.save(); g.fillStyle = 'rgba(255,211,77,0.25)'; g.strokeStyle = '#ffd34d'; g.lineWidth = 4;
        g.beginPath(); g.ellipse(tx, ty, 60, 18, 0, 0, Math.PI * 2); g.fill(); g.stroke();
        g.fillStyle = '#ffd34d'; g.font = '600 22px "Leelawadee UI", sans-serif'; g.textAlign = 'center';
        g.fillText(hub.items[t.ids[tk]] ? `สลับกับช่อง ${tk + 1}` : `ย้ายไปช่อง ${tk + 1}`, tx, ty + 44); g.restore();
      }
      const [x, y, w, hh] = boxes[drag.k], it = hub.items[t.ids[drag.k]];
      g.save(); g.globalAlpha = 0.85; paint(g, sprs[drag.k], sprs[drag.k].r || teamRound(it), Math.round(x + drag.cur[0] - drag.p0[0]), Math.round(y + drag.cur[1] - drag.p0[1]), w, hh); g.restore();
    }
  }
  function turn(g, p) { const a = rotOf(p.it); if (!a) return; g.translate(p.feet[0], p.feet[1]); g.rotate(a * Math.PI / 180); g.translate(-p.feet[0], -p.feet[1]); }
  function paint(g, s, r, x, y, w, hh) {
    g.save();
    if (mirrorOf(r)) { g.translate(x + w, y); g.scale(-1, 1); g.drawImage(s.c, 0, 0, w, hh); } // turned the way the still step shows it (owner set 248)
    else g.drawImage(s.c, x, y, w, hh);
    g.restore();
  }
  function dropSlot() { // nearest slot to where the dragged creature's feet are now (within reach)
    const [fx, fy] = anchors[drag.k] || slotXY(drag.k), px = fx + drag.cur[0] - drag.p0[0], py = fy + drag.cur[1] - drag.p0[1];
    let best = null, bd = 170;
    for (let k = 0; k < 6; k++) { const [x, y] = slotXY(k), d = Math.hypot(x - px, (y - py) * 1.6); if (d < bd) { bd = d; best = k; } }
    return best;
  }
  const toCv = (e) => { const rc = cv.getBoundingClientRect(); return [(e.clientX - rc.left) * crop.w / rc.width, (e.clientY - rc.top) * crop.h / rc.height]; };
  const hit = (e) => {
    const [x, y] = toCv(e);
    return byDepth.slice().reverse().find((k) => boxes[k] && x >= boxes[k][0] && x <= boxes[k][0] + boxes[k][2] && y >= boxes[k][1] && y <= boxes[k][1] + boxes[k][3]);
  };
  function pickSlot(k) { if (ui.teamSel !== k) ui.teamFeet = false; ui.teamSel = k; sync(); draw(); }
  function swapSlots(a, b) {
    if (a === b) return;
    change(() => { [t.ids[a], t.ids[b]] = [t.ids[b], t.ids[a]]; [t.forms[a], t.forms[b]] = [t.forms[b], t.forms[a]]; [sprs[a], sprs[b]] = [sprs[b], sprs[a]]; ui.teamSel = b; ui.teamFeet = false; });
    toast(hub.items[t.ids[a]] ? `สลับช่อง ${a + 1} กับช่อง ${b + 1} แล้ว` : `ย้ายไปช่อง ${b + 1} แล้ว`);
  }
  // feet point (shared with the shadow tab): stored as fractions of the whole picture, like the shadow editor
  function setFeet(it, s, r, ax, ay) {
    const fx = +Math.min(1, Math.max(0, (ax + s.x0) / s.w)).toFixed(4), fy = +Math.min(1, Math.max(0, (ay + s.y0) / s.h)).toFixed(4);
    const key = fk('shadow', formOf(r)), base = it[key] ? JSON.parse(JSON.stringify(it[key])) : JSON.parse(JSON.stringify(SHADOW_DEFAULT));
    if (base.round !== r.id) delete base.frames;
    it[key] = { ...base, feet: [fx, fy], size: [s.w, s.h], round: r.id };
  }
  cv.addEventListener('pointerdown', (e) => {
    const k = hit(e); if (k == null) return;
    e.preventDefault(); cv.focus({ preventScroll: true });
    const it = hub.items[t.ids[k]];
    if (ui.teamFeet && k !== ui.teamSel) ui.teamFeet = false;
    const kind = sizeOnly ? 'swap' : ui.teamFeet ? 'feet' : it?.free ? 'move' : 'swap';
    const p = place(k);
    drag = { k, it, kind, c0: [e.clientX, e.clientY], p0: toCv(e), cur: toCv(e), moved: false, o0: offOf(it), a0: p ? anchorOf(it, p.s, p.r) : null, p };
    cv.setPointerCapture(e.pointerId); cv.classList.add('grabbing'); pickSlot(k);
  });
  cv.addEventListener('pointermove', (e) => {
    if (!drag) { cv.classList.toggle('over', hit(e) != null); return; }
    if (!drag.it) return;
    if (!drag.moved && Math.hypot(e.clientX - drag.c0[0], e.clientY - drag.c0[1]) < 6) return; // a click is not a move
    if (!drag.moved && drag.kind !== 'swap') teamPush();
    drag.moved = true; drag.cur = toCv(e);
    const dx = drag.cur[0] - drag.p0[0], dy = drag.cur[1] - drag.p0[1];
    if (drag.kind === 'move') drag.it.offset = { x: Math.max(-400, Math.min(400, Math.round(drag.o0[0] + dx))), y: Math.max(-300, Math.min(300, Math.round(drag.o0[1] + dy))) };
    if (drag.kind === 'feet' && drag.p) { // the picture follows the pointer, the feet cross stays on the ground
      const { s, r, kk, mir } = drag.p;
      setFeet(drag.it, s, r, drag.a0[0] - (mir ? -dx : dx) / kk, drag.a0[1] - dy / kk);
    }
    if (drag.kind === 'swap') draw(); else { sync(); draw(); }
  });
  const endDrag = () => {
    const d = drag; if (!d) return;
    const tk = d.kind === 'swap' && d.moved ? dropSlot() : null; // reads the drag still in progress
    drag = null; cv.classList.remove('grabbing');
    if (d.kind === 'swap') { if (tk != null && tk !== d.k) swapSlots(d.k, tk); else draw(); return; }
    if (d.moved) saveSoon();
    sync(); draw();
  };
  cv.addEventListener('pointerup', endDrag); cv.addEventListener('pointercancel', endDrag);
  // ---- changes (all go through here: undo snapshot, redraw, save) ----
  let lastPush = 0;
  function change(fn, coalesce) { const now = Date.now(); if (!coalesce || now - lastPush > 800) teamPush(); lastPush = now; fn(); sync(); draw(); saveSoon(); }
  const cur = () => hub.items[t.ids[ui.teamSel]];
  function setK(v, coalesce) {
    const it = cur(), s = sprs[ui.teamSel], r = s?.r || teamRound(it); if (!it || !s) return;
    change(() => { it[fk('scale', formOf(r))] = { k: +Math.min(8, Math.max(0.05, v)).toFixed(3), size: [s.w, s.h], round: r.id }; }, coalesce);
  }
  function nudge(dx, dy) { // arrows: feet mode = move the picture 1 picture px; unlocked = move 1 screen px
    const it = cur(), p = place(ui.teamSel); if (!it || !p || sizeOnly) return false;
    if (ui.teamFeet) { const [ax, ay] = anchorOf(it, p.s, p.r); change(() => setFeet(it, p.s, p.r, ax - (p.mir ? -dx : dx), ay - dy), true); return true; }
    if (!it.free) return false;
    const [ox, oy] = offOf(it);
    change(() => { it.offset = { x: Math.max(-400, Math.min(400, ox + dx)), y: Math.max(-300, Math.min(300, oy + dy)) }; }, true);
    return true;
  }
  function after(msg) { Promise.all([0, 1, 2, 3, 4, 5].map(loadSlot)).then(() => { sync(); draw(); }); sync(); saveSoon(); toast(msg); }
  function undo() { if (!teamUndo.length) { toast('ไม่มีอะไรให้ย้อนกลับ'); return; } teamRedo.push(teamSnap()); teamRestore(teamUndo.pop()); after('ย้อนกลับแล้ว'); }
  function redo() { if (!teamRedo.length) { toast('ไม่มีอะไรให้ทำซ้ำ'); return; } teamUndo.push(teamSnap()); teamRestore(teamRedo.pop()); after('ทำซ้ำแล้ว'); }
  teamApi = { undo, redo, nudge, rotate: (d) => rotate(d) }; // rotate is defined with the panel below
  // ---- side panel ----
  const formation = h('div', { class: 'formation', role: 'group', 'aria-label': 'เลือกช่อง ลากปุ่มไปวางบนปุ่มอื่นเพื่อสลับ' });
  const slotBtns = [];
  for (const [ri, row] of TEAM_GRID.entries()) {
    formation.append(h('span', { class: 'frow' }, ri ? 'แถวหน้า' : 'แถวหลัง'));
    for (const k of row) {
      const b = h('button', { class: 'fslot', draggable: 'true', title: 'คลิกเพื่อเลือก · ลากไปวางบนช่องอื่นเพื่อสลับ', onclick: () => pickSlot(k) });
      b.addEventListener('dragstart', (e) => { e.dataTransfer.setData('text/plain', String(k)); e.dataTransfer.effectAllowed = 'move'; b.classList.add('dragging'); });
      b.addEventListener('dragend', () => { b.classList.remove('dragging'); slotBtns.forEach((x) => x.classList.remove('dropto')); });
      b.addEventListener('dragover', (e) => { e.preventDefault(); e.dataTransfer.dropEffect = 'move'; b.classList.add('dropto'); });
      b.addEventListener('dragleave', () => b.classList.remove('dropto'));
      b.addEventListener('drop', (e) => { e.preventDefault(); b.classList.remove('dropto'); const a = Number(e.dataTransfer.getData('text/plain')); if (Number.isInteger(a) && a >= 0 && a < 6) swapSlots(a, k); });
      slotBtns[k] = b; formation.append(b);
    }
  }
  formation.append(h('span', {}), h('span', { class: 'small faint toward' }, 'ลากปุ่มเพื่อสลับช่อง · ศัตรูอยู่ทางขวา →'));
  const nameEl = h('div', { class: 'insp-name' });
  // owner set 355 C1: the slot's creature is picked from a picture grid under the scene (tribe tabs + search), not a long menu
  function setSlotId(k, id) {
    if ((t.ids[k] || '') === id) return;
    ui.teamFeet = false;
    change(() => { t.ids[k] = id; if (!usedPic(hub.items[id], 3)) t.forms[k] = 1; sprs[k] = null; });
    loadSlot(k).then(() => { sync(); draw(); });
  }
  if (!ui.teamTribe) ui.teamTribe = 'all';
  const idNum = (it) => parseInt(it.id.split('-')[1], 10) || 0;
  const pickTiles = new Map(), pickTitle = h('b', { class: 'tpick-title' }), pickGrid = h('div', { class: 'tpick-grid' });
  const clearBtn = h('button', { class: 'ghost', onclick: () => setSlotId(ui.teamSel, '') }, 'เอาออกจากช่องนี้');
  const pickQ = h('input', { type: 'search', class: 'tpick-q', placeholder: 'ค้นหารหัสหรือชื่อ', 'aria-label': 'ค้นหาตัวละคร', value: ui.teamQ || '', oninput: (e) => { ui.teamQ = e.target.value; fillPick(); } });
  const pickTabs = h('div', { class: 'seg tpick-tabs', role: 'group', 'aria-label': 'เลือกเผ่า' }, [['all', 'ทุกเผ่า', ''], ...TRIBES.map(([tt, th]) => [tt, th, tribeVar(tt)])].map(([v, l, c]) => h('button', {
    'data-t': v, style: c ? `--c: ${c}` : '', class: ui.teamTribe === v ? 'on' : '', 'aria-pressed': String(ui.teamTribe === v),
    onclick: () => { ui.teamTribe = v; pickTabs.querySelectorAll('button').forEach((b) => { const on = b.dataset.t === v; b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); }); fillPick(); },
  }, l)));
  const picker = h('section', { class: 'tpick', 'aria-label': 'เลือกตัวละครลงช่อง' }, h('div', { class: 'row tpick-head' }, pickTitle, h('span', { class: 'sp' }), pickQ, clearBtn), pickTabs, pickGrid);
  function pickTile(it) {
    const r = usedPic(it, 1);
    const b = h('button', { class: 'tpick-tile', title: `${it.id} ${it.name || ''} · กดเพื่อวางลงช่องที่เลือก`, onclick: () => setSlotId(ui.teamSel, it.id) },
      h('span', { class: 'tpick-pic' }, r && isImage(r.file) ? pickPic(r) : h('span', { class: 'small faint' }, 'ไม่มีภาพ')),
      h('span', { class: 'tpick-id' }, it.id), h('span', { class: 'tpick-name' }, it.name || '—'), h('span', { class: 'tpick-in' }));
    pickTiles.set(it.id, b);
    return b;
  }
  function pickPic(r) { // trimmed to its pixels (same cache as the scene), turned the way the still step shows it
    const c = h('canvas', { class: 'tpick-img', width: 1, height: 1 });
    teamSprite(r).then((s) => {
      if (!s) return; c.width = s.c.width; c.height = s.c.height;
      const g = c.getContext('2d'); if (mirrorOf(r)) { g.translate(c.width, 0); g.scale(-1, 1); } g.drawImage(s.c, 0, 0);
    });
    return c;
  }
  function fillPick() {
    const q = (ui.teamQ || '').trim().toLowerCase(), known = new Set(TRIBES.map(([tt]) => tt));
    const groups = [...TRIBES.map(([tt, th]) => [tt, th, tribeVar(tt), (it) => it.tribe === tt]), ['other', 'อื่น ๆ', 'var(--dim)', (it) => !known.has(it.tribe)]];
    pickGrid.replaceChildren(); pickTiles.clear();
    let n = 0;
    for (const [tt, th, c, test] of groups) {
      if (ui.teamTribe !== 'all' && ui.teamTribe !== tt) continue;
      const list = chars.filter((it) => test(it) && (!q || it.id.toLowerCase().includes(q) || (it.name || '').toLowerCase().includes(q))).sort((a, b) => idNum(a) - idNum(b));
      if (!list.length) continue;
      n += list.length;
      pickGrid.append(h('div', { class: 'tpick-row' }, h('span', { class: 'tpick-tribe', style: `--c: ${c}` }, th), h('div', { class: 'tpick-tiles' }, list.map(pickTile))));
    }
    if (!n) pickGrid.append(h('p', { class: 'small dim' }, q ? 'ไม่พบตัวที่ค้นหา' : 'ไม่มีตัวละครในเผ่านี้'));
    markPick();
  }
  function markPick() {
    const k = ui.teamSel, it = hub.items[t.ids[k]];
    pickTitle.textContent = `เลือกตัวลงช่อง ${k + 1}` + (it ? ` · ตอนนี้ ${it.id} ${it.name || ''}` : ' · ตอนนี้ว่าง');
    clearBtn.disabled = !it;
    for (const [id, b] of pickTiles) {
      const at = t.ids.map((x, j) => (x === id ? j + 1 : 0)).filter(Boolean), on = t.ids[k] === id;
      b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); b.classList.toggle('inteam', at.length > 0);
      b.querySelector('.tpick-in').textContent = at.length ? 'ช่อง ' + at.join(', ') : '';
    }
  }
  const kVal = h('b', { class: 'kval' }), kInfo = h('div', { class: 'small dim' }), kWarn = h('div', { class: 'small warn' });
  const range = h('input', { type: 'range', min: 0.25, max: 4, step: 0.01, 'aria-label': 'ขนาด', oninput: (e) => setK(Number(e.target.value), true) });
  const snaps = TEAM_SNAPS.map((v) => [v, h('button', { onclick: () => setK(v) }, `${v}×`)]);
  const step = (d) => { const it = cur(); setK(+(kOf(it, sprs[ui.teamSel]) + d).toFixed(2), true); };
  const undoBtn = h('button', { onclick: () => undo(), title: 'Ctrl+Z' }, 'ย้อนกลับ'), redoBtn = h('button', { onclick: () => redo(), title: 'Ctrl+Y' }, 'ทำซ้ำ');
  const resetK = h('button', { class: 'ghost', onclick: () => { const it = cur(), key = fk('scale', fOf(ui.teamSel)); if (it?.[key]) change(() => { delete it[key]; }); } }, 'คืนขนาดเริ่มต้น');
  // set 267 B1: ร่าง 1 / ร่าง 3 for this slot (ร่าง 3 needs a form-3 still in the hub)
  const formBtns = [1, 3].map((f) => h('button', { 'aria-pressed': 'false', onclick: () => { const k = ui.teamSel; if (fOf(k) === f) return; ui.teamFeet = false; change(() => { t.forms[k] = f; sprs[k] = null; }); loadSlot(k).then(() => { sync(); draw(); }); } }, `ร่าง ${f}`));
  const formInfo = h('div', { class: 'small dim' });
  // position: lock switch (on = locked to the slot centre)
  const lockSw = h('button', { class: 'switch', role: 'switch', onclick: () => { const it = cur(); if (!it) return; change(() => { if (it.free) { delete it.free; delete it.offset; delete it.rot; } else it.free = true; }); } }, h('span', { class: 'knob' }), 'ล็อคตำแหน่ง'); // lock = back to the slot centre, upright (owner A1 set 247; Ctrl+Z brings it back)
  const posInfo = h('div', { class: 'small dim' });
  const pad = h('div', { class: 'pad' },
    h('span', {}), h('button', { 'aria-label': 'ขยับขึ้น', onclick: () => nudge(0, -1) }, '↑'), h('span', {}),
    h('button', { 'aria-label': 'ขยับไปทางหลัง', onclick: () => nudge(-1, 0) }, '←'), h('button', { 'aria-label': 'ขยับลง', onclick: () => nudge(0, 1) }, '↓'), h('button', { 'aria-label': 'ขยับไปทางหน้า', onclick: () => nudge(1, 0) }, '→'));
  const resetO = h('button', { class: 'ghost', onclick: () => { const it = cur(); if (it?.offset) change(() => { delete it.offset; }); } }, 'กลับกลางช่อง');
  function setRot(v, coalesce) { const it = cur(); if (!it?.free || sizeOnly) return false; let a = Math.round(v); a = ((a + 180) % 360 + 360) % 360 - 180; change(() => { if (a) it.rot = a; else delete it.rot; }, coalesce); return true; }
  const rotate = (d) => setRot(rotOf(cur()) + d, true);
  const rotVal = h('b', { class: 'kval' });
  const rotRange = h('input', { type: 'range', min: -180, max: 180, step: 1, 'aria-label': 'องศาการหมุน', oninput: (e) => setRot(Number(e.target.value), true) });
  const rotL = h('button', { class: 'pm', title: 'หมุนทวนเข็ม 1° (Q · Shift = 15°)', 'aria-label': 'หมุนทวนเข็ม', onclick: (e) => rotate(e.shiftKey ? -15 : -1) }, '⟲');
  const rotR = h('button', { class: 'pm', title: 'หมุนตามเข็ม 1° (E · Shift = 15°)', 'aria-label': 'หมุนตามเข็ม', onclick: (e) => rotate(e.shiftKey ? 15 : 1) }, '⟳');
  const rotReset = h('button', { class: 'ghost', onclick: () => setRot(0) }, 'กลับ 0°');
  const freeBox = h('div', { class: 'freebox' }, h('div', { class: 'row nowrap' }, pad, posInfo), resetO,
    h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'หมุน'), h('span', { class: 'sp' }), rotVal),
    h('div', { class: 'row nowrap' }, rotL, rotRange, rotR), h('div', { class: 'row' }, h('span', { class: 'small dim' }, 'หมุนรอบจุดเท้า · Q / E ทีละ 1° · Shift = 15°'), h('span', { class: 'sp' }), rotReset));
  // feet point
  const feetBtn = h('button', { onclick: () => {
    const it = cur(), p = place(ui.teamSel); if (!it || !p) return;
    if (!ui.teamFeet && feetOther(it, p.s, p.r) && !confirm('จุดเท้าในแท็บเงาของตัวนี้ตั้งไว้กับภาพอื่น (เช่นเฟรม) ถ้าปรับที่นี่ เงาจะเปลี่ยนไปใช้ภาพนิ่งนี้แทน ทำต่อไหม')) return;
    ui.teamFeet = !ui.teamFeet; sync(); draw(); cv.focus({ preventScroll: true });
  } }, 'ปรับจุดเท้า');
  const feetInfo = h('div', { class: 'small dim' });
  const feetReset = h('button', { class: 'ghost', onclick: () => {
    const it = cur(), p = place(ui.teamSel); if (!it || !p) return;
    const g = guessFeet(p.s.c); change(() => setFeet(it, p.s, p.r, g[0] * p.s.c.width, g[1] * p.s.c.height));
  } }, 'หาจุดเท้าอัตโนมัติ');
  const body = h('div', { class: 'insp-body' },
    h('div', { class: 'insp-sec' }, h('div', { class: 'lbl' }, 'ตัวละครในช่องนี้'), h('div', { class: 'small dim' }, 'เปลี่ยนตัว: กดรูปในตารางใต้ฉาก'),
      h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'ร่าง'), h('span', { class: 'sp' }), h('span', { class: 'seg teamform' }, formBtns)), formInfo),
    h('div', { class: 'insp-sec' }, h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'ขนาด'), h('span', { class: 'sp' }), kVal),
      h('div', { class: 'row nowrap' }, h('button', { class: 'pm', 'aria-label': 'เล็กลง', onclick: () => step(-0.05) }, '−'), range, h('button', { class: 'pm', 'aria-label': 'ใหญ่ขึ้น', onclick: () => step(0.05) }, '+')),
      h('div', { class: 'seg snaps' }, snaps.map((x) => x[1])), kInfo, kWarn, resetK),
    sizeOnly ? h('div', { class: 'insp-sec' }, h('div', { class: 'lbl' }, 'ตำแหน่ง + เงา'), h('div', { class: 'small dim shadowinfo' })) : '',
    sizeOnly ? '' : h('div', { class: 'insp-sec' }, h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'ตำแหน่ง'), h('span', { class: 'sp' }), lockSw), freeBox, h('div', { class: 'small dim lockinfo' })),
    sizeOnly ? '' : h('div', { class: 'insp-sec' }, h('div', { class: 'row' }, h('span', { class: 'lbl' }, 'จุดเท้า'), h('span', { class: 'sp' }), feetBtn), feetInfo, feetReset));
  const shadowInfo = body.querySelector('.shadowinfo');
  const lockInfo = body.querySelector('.lockinfo');
  const panel = h('aside', { class: 'panel insp' }, formation, nameEl, body);
  function sync() {
    const k = ui.teamSel, it = cur(), s = sprs[k], r = s?.r || teamRound(it);
    if (shadowInfo) shadowInfo.textContent = !s ? '' : `ยืนกลางช่อง · จุดเท้าและเงามาจากแท็บเงา${feetLinked(it, s, r) ? '' : ' (ยังไม่ได้ตั้งกับภาพนี้ ใช้ขอบล่างกลางภาพ ไม่มีเงา)'}${s.cells ? ` · เล่นท่ายืน ${s.cells.length} เฟรม` : ' · ยังไม่มีเฟรมท่ายืนที่ติดดาว ใช้ภาพนิ่ง'} · แก้ตำแหน่ง/เงาที่แท็บเงา`;
    slotBtns.forEach((b, j) => {
      const x = hub.items[t.ids[j]]; b.classList.toggle('on', j === k); b.setAttribute('aria-pressed', String(j === k));
      b.replaceChildren(...[h('span', { class: 'n' }, String(j + 1)), x ? h('b', {}, x.id) : h('span', { class: 'faint' }, 'ว่าง'), x && fOf(j) === 3 ? h('span', { class: 'freetag', title: 'ช่องนี้ใช้ร่าง 3' }, 'ร่าง 3') : null, x?.free && !sizeOnly ? h('span', { class: 'freetag', title: 'ปลดล็อคตำแหน่งอยู่' }, 'อิสระ') : null].filter(Boolean));
      const sp = sprs[j]; if (sp) { const c = document.createElement('canvas'); c.width = sp.c.width; c.height = sp.c.height; const g = c.getContext('2d'); if (mirrorOf(sp.r || teamRound(x))) { g.translate(c.width, 0); g.scale(-1, 1); } g.drawImage(sp.c, 0, 0); c.className = 'fthumb'; c.draggable = false; b.prepend(c); }
    });
    nameEl.textContent = it ? `ช่อง ${k + 1} · ${it.id} ${it.name || ''}` : `ช่อง ${k + 1} · ว่าง`;
    markPick();
    const has3 = !!usedPic(it, 3);
    formBtns.forEach((b, i) => { const f = i ? 3 : 1, on = !!it && fOf(k) === f; b.classList.toggle('on', on); b.setAttribute('aria-pressed', String(on)); b.disabled = !it || (f === 3 && !has3 && fOf(k) !== 3); });
    formInfo.textContent = !it ? '' : !has3 ? 'ตัวนี้ยังไม่มีภาพนิ่งร่าง 3 ในหน้าตัวละคร' : fOf(k) === 3 ? 'ร่าง 3 · ขนาดและเงาตั้งแยกจากร่าง 1' : '';
    const kk = kOf(it, s), [ox, oy] = offOf(it);
    for (const el of [range, ...snaps.map((x) => x[1]), resetK, lockSw, feetBtn, feetReset, ...body.querySelectorAll('.pm')]) el.disabled = !s;
    range.value = String(kk); kVal.textContent = s ? `×${kk.toFixed(2)}` : '—';
    kInfo.textContent = !it ? 'เลือกตัวละครจากตารางใต้ฉาก' : !s ? `ตัวนี้ยังไม่มีภาพนิ่งร่าง ${fOf(k)} วางภาพในหน้าตัวละครก่อน` : `สูง ${Math.round(s.c.height * kk)} px บนจอ · 1× 2× 3× = พิกเซลเท่ากันทุกเม็ด${SC(it, s) ? '' : ' · ยังเป็นขนาดเริ่มต้น'}`;
    kWarn.textContent = stale(it, s) ? `ขนาดที่ตั้งไว้ (×${SC(it, s).k}) เป็นของภาพเก่า ${SC(it, s).size[0]}×${SC(it, s).size[1]} ตอนนี้ใช้ขนาดเริ่มต้นแทน ปรับใหม่ได้เลย` : '';
    snaps.forEach(([v, bt]) => { const on = !!s && Math.abs(kk - v) < 0.005; bt.classList.toggle('on', on); bt.setAttribute('aria-pressed', String(on)); });
    resetK.disabled = !s || !SC(it, s);
    const locked = !it?.free;
    lockSw.classList.toggle('is-on', !!s && locked); lockSw.setAttribute('aria-checked', String(!!s && locked));
    freeBox.hidden = !s || locked;
    if (lockInfo) lockInfo.textContent = !s ? '' : locked ? 'ยืนกลางช่อง · ลากตัวบนภาพไปวางช่องอื่นเพื่อสลับ' : 'ปลดล็อคแล้ว · ลากตัวบนภาพเพื่อขยับหรือให้ลอย · สลับช่องให้ลากปุ่มช่องด้านบน';
    posInfo.textContent = !s ? '' : ox || oy ? `${ox ? `${ox > 0 ? 'ไปหน้า' : 'ไปหลัง'} ${Math.abs(ox)}` : ''}${ox && oy ? ' · ' : ''}${oy ? `${oy > 0 ? 'ลง' : 'ลอยขึ้น'} ${Math.abs(oy)}` : ''} px` : 'กลางช่อง';
    resetO.disabled = !s || !it.offset;
    const ra = rotOf(it); rotRange.value = String(ra); rotVal.textContent = `${ra}°`; rotReset.disabled = !s || !ra;
    feetBtn.classList.toggle('on', ui.teamFeet); feetBtn.setAttribute('aria-pressed', String(!!ui.teamFeet));
    feetBtn.textContent = ui.teamFeet ? 'เสร็จ' : 'ปรับจุดเท้า';
    feetInfo.textContent = !s ? '' : ui.teamFeet ? 'ลากตัวละครให้เท้าแตะกากบาทชมพู · ปุ่มลูกศรขยับทีละ 1 เม็ด · ใช้ค่าเดียวกับแท็บเงา'
      : feetLinked(it, s, r) ? `ใช้จุดเท้าเดียวกับแท็บเงา (${SH(it, r).feet.map((v) => Math.round(v * 100) + '%').join(', ')})`
        : feetOther(it, s, r) ? 'แท็บเงาตั้งจุดเท้าไว้กับภาพอื่น ตอนนี้ใช้ขอบล่างกลางภาพแทน' : 'ยังไม่ได้ตั้ง ใช้ขอบล่างกลางภาพ';
    undoBtn.disabled = !teamUndo.length; redoBtn.disabled = !teamRedo.length;
    const same = t.ids.filter((x) => x && x === t.ids[k]).length > 1;
    nameEl.title = same ? 'ตัวนี้อยู่หลายช่อง ขนาด/ตำแหน่งเปลี่ยนพร้อมกันทุกช่อง' : '';
    nameEl.classList.toggle('dup', same);
  }
  async function loadSlot(k) {
    const it = hub.items[t.ids[k]], fo = fOf(k), src = sizeOnly && it ? shadowSource(it, fo) : null, fr = src?.slot === 'frames' ? src : null; // set 355 A1: frames hidden = the ★ still · set 393: the same picture as the shadow tab (★ frames older than the ★ still are skipped)
    if (fr?.meta) { const f = await teamFrames(fr); if (f) { sprs[k] = f; return; } }
    const r = it ? usedPic(it, fo) : null; sprs[k] = r && isImage(r.file) ? await teamSprite(r).catch(() => null) : null;
  }
  let playing = true;
  const playBtn = h('button', { class: 'teamplay', onclick: () => { playing = !playing; playBtn.textContent = playing ? '⏸ หยุดท่ายืน' : '▶ เล่นท่ายืน'; } }, '⏸ หยุดท่ายืน');
  function animate() { // every creature on its own frame time (seq + ms of its ★ frames)
    if (!cv.isConnected) { clearInterval(teamAnim); teamAnim = 0; return; }
    if (!playing || drag) return;
    const now = performance.now(); let ch = false;
    for (const s of new Set(sprs)) { if (!s?.cells) continue; const i = seqAt(s.seq, s.ms, now); if (i !== s.fi) { s.fi = i; s.c = s.cells[i]; ch = true; } }
    if (ch) draw();
  }
  m.append(h('div', { class: 'row' }, h('h2', {}, 'ปรับขนาด'), showOld ? '' : sizeViewSeg(), h('span', { class: 'sp' }),
    h('span', { class: 'seg' }, [[false, 'ฝั่งเรา'], [true, 'ทั้งฉาก']].map(([v, l]) => h('button', { class: ui.teamWhole === v ? 'on' : '', 'aria-pressed': String(ui.teamWhole === v), onclick: () => { ui.teamWhole = v; render(); } }, l))),
    h('button', { class: 'switch' + (t.showBg ? ' is-on' : ''), role: 'switch', 'aria-checked': String(t.showBg), onclick: () => { t.showBg = !t.showBg; saveSoon(); render(); } }, h('span', { class: 'knob' }), 'ฉากหลัง'),
    sizeOnly && framesOn() ? playBtn : '', undoBtn, redoBtn));
  if (sizeOnly) m.append(h('p', { class: 'small dim' }, 'คลิกตัวละครหรือปุ่มช่องเพื่อเลือก · ลากไปวางช่องอื่นเพื่อสลับ · ที่นี่ปรับได้แค่ขนาด · ตำแหน่งเท้าและเงามาจากแท็บเงาของแต่ละตัว · Ctrl+Z ย้อนกลับ · บันทึกเอง · กด "ส่งค่าเข้า Godot" ด้านบนเมื่อพอใจ'));
  else m.append(h('p', { class: 'small dim' }, 'คลิกตัวละครหรือปุ่มช่องเพื่อเลือก · ตัวที่ล็อค: ลากไปวางช่องอื่นเพื่อสลับ · ตัวที่ปลดล็อค: ลากเพื่อขยับ/ลอย · Q/E หมุน · Ctrl+Z ย้อนกลับ · Ctrl+Y ทำซ้ำ · บันทึกเอง · กด "ส่งค่าเข้า Godot" ด้านบนเมื่อพอใจ'));
  m.append(h('div', { class: 'team-layout' }, h('div', { class: 'team-main' }, h('div', { class: 'team-wrap' }, cv), picker), panel));
  fillPick(); sync(); draw();
  Promise.all([loadImg(TEAM_BG).then((i) => { bg = i; }).catch(() => loadImg(TEAM_BG_OLD).then((i) => { bg = i; }).catch(() => {})), ...[0, 1, 2, 3, 4, 5].map(loadSlot)]).then(() => { sync(); draw(); });
  if (sizeOnly) teamAnim = setInterval(animate, 30);
}
// team tab keys (bound once): Ctrl+Z undo, arrows = feet / unlocked position — not while typing in a field
document.addEventListener('keydown', (e) => {
  if (ui.tab !== 'team' || !teamApi || e.target.closest?.('input, select, textarea')) return;
  if ((e.ctrlKey || e.metaKey) && e.code === 'KeyZ' && !e.shiftKey) { e.preventDefault(); teamApi.undo(); return; } // physical keys: Thai layout types ผ / ั
  if ((e.ctrlKey || e.metaKey) && (e.code === 'KeyY' || (e.code === 'KeyZ' && e.shiftKey))) { e.preventDefault(); teamApi.redo(); return; }
  const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[e.key];
  if (d) { const n = e.shiftKey ? 10 : 1; if (teamApi.nudge(d[0] * n, d[1] * n)) e.preventDefault(); return; }
  if (!e.ctrlKey && !e.metaKey && !e.altKey && (e.code === 'KeyQ' || e.code === 'KeyE')) { if (teamApi.rotate((e.code === 'KeyQ' ? -1 : 1) * (e.shiftKey ? 15 : 1))) e.preventDefault(); } // physical keys (Thai layout)
});

let libCache = null;
async function renderLibrary(m) {
  m.append(h('h2', {}, 'คลังเดิม (art/library)'), h('p', { class: 'dim' }, 'ไฟล์ทุกชิ้นที่อยู่ในคลังถาวร อ่านอย่างเดียว ไฟล์ที่นี่ไม่ถูกลบหรือเขียนทับ · เลือกภาพฉากเพื่อใช้เป็นพื้นหลังตอนดูตัวละครในฉากและตอนตั้งเงา'));
  const box = h('div', {}); m.append(box);
  if (!libCache) libCache = await api('/api/library').catch(() => []);
  const tb = h('table', { class: 'lib' }, h('tr', {}, ['', 'ไฟล์', 'คืออะไร', 'ที่มา', 'สิทธิ์', ''].map((t) => h('th', {}, t))));
  for (const r of libCache) {
    const rel = 'lib/' + r.file;
    const pic = isImage(r.file) && !/[[\]*]| \/ /.test(r.file); // INDEX rows that name a group of files (tree_[ABC]…) have no single picture
    const isBg = hub.settings.arenaBg === rel;
    tb.append(h('tr', {}, h('td', {}, pic ? h('img', { src: fileUrl(rel), alt: '', loading: 'lazy' }) : h('span', { class: 'faint small' }, r.file.split('.').pop())),
      h('td', { class: 'small' }, r.file), h('td', { class: 'small dim' }, r.what), h('td', { class: 'small' }, `${r.source || ''} ${r.date || ''}`), h('td', { class: 'small faint' }, r['licence-status'] || ''),
      h('td', {}, pic ? h('button', { class: isBg ? 'on' : 'ghost', onclick: () => { hub.settings.arenaBg = isBg ? '' : rel; save().then(render); } }, isBg ? 'พื้นฉากอยู่' : 'ใช้เป็นพื้นฉาก') : null)));
  }
  box.append(tb);
}
function newItemDialog() {
  const body = $('dlgBody');
  const kind = h('select', {}, Object.entries(KIND_TH).filter(([k]) => k !== 'character').map(([k, v]) => h('option', { value: k }, v)));
  const id = h('input', { type: 'text', placeholder: 'รหัสภาษาอังกฤษ เช่น stone-runes', maxlength: 40 });
  const nm = h('input', { type: 'text', placeholder: 'ชื่อที่อ่านง่าย เช่น เสาหินรูน' });
  const err = h('p', { class: 'small bad' });
  body.replaceChildren(h('h3', { style: 'margin-top:0' }, 'เพิ่มรายการใหม่'), h('div', { class: 'checks' }, h('label', {}, 'ประเภท ', kind), h('label', {}, 'รหัส ', id), h('label', {}, 'ชื่อ ', nm)), err,
    h('div', { class: 'tools' }, h('button', {
      class: 'primary', onclick: () => {
        const v = id.value.trim();
        if (!/^[A-Za-z0-9][A-Za-z0-9_-]{0,39}$/.test(v)) { err.textContent = 'รหัสใช้ได้เฉพาะ a-z 0-9 - _ ไม่เกิน 40 ตัว'; return; }
        if (hub.items[v]) { err.textContent = 'มีรหัสนี้อยู่แล้ว'; return; }
        hub.items[v] = { id: v, kind: kind.value, name: nm.value.trim(), tribe: '', prompts: [], rounds: [], notes: '', inGame: false, shadow: null };
        $('dlg').close(); ui.step = 'still'; save().then(() => openItem(v));
      },
    }, 'เพิ่ม'), h('button', { onclick: () => $('dlg').close() }, 'ยกเลิก')));
  $('dlg').showModal(); id.focus();
}

// ---------- boot ----------
function applyOld() {
  const b = $('oldBtn'); b.classList.toggle('is-on', showOld); b.setAttribute('aria-checked', String(showOld));
  document.querySelectorAll('#tabs [data-old]').forEach((t) => { t.hidden = !showOld; });
  if (!showOld && ['other', 'library', 'queue'].includes(ui.tab)) { ui.tab = 'chars'; const it = hub.items?.[ui.item]; if (it && it.kind !== 'character') ui.item = null; }
}
// owner set 355 A1: "แสดงเฟรม" switch (off = every idle-frame display hidden; saved in hub.json so the Godot export follows it)
function applyFrames() { const b = $('framesBtn'), on = framesOn(); b.classList.toggle('is-on', on); b.setAttribute('aria-checked', String(on)); }
$('framesBtn').addEventListener('click', () => {
  if (!hub) return;
  if (framesOn()) delete hub.settings.showFrames; else hub.settings.showFrames = true;
  applyFrames(); saveSoon(); render(); toast(framesOn() ? 'แสดงเฟรมแล้ว' : 'ซ่อนเฟรมแล้ว (ไฟล์ยังอยู่ครบ)');
});
$('oldBtn').addEventListener('click', () => { showOld = !showOld; try { localStorage.setItem('hubShowOld', showOld ? '1' : '0'); } catch { /* storage off */ } applyOld(); render(); });
applyOld();
// Grey view (owner set 309 B1 C1): whole page shows pictures + swatches in greyscale to check light and shadow; per browser, never written to hub.json.
let greyOn = false; try { greyOn = localStorage.getItem('hubGrey') === '1'; } catch { /* storage off */ }
function applyGrey() {
  for (const b of [$('greyBtn'), ...document.querySelectorAll('.grey-sw')]) { b.classList.toggle('is-on', greyOn); b.setAttribute('aria-checked', String(greyOn)); }
  document.documentElement.classList.toggle('grey', greyOn);
}
function toggleGrey() { greyOn = !greyOn; try { localStorage.setItem('hubGrey', greyOn ? '1' : '0'); } catch { /* storage off */ } applyGrey(); }
$('greyBtn').addEventListener('click', toggleGrey); // also the switch inside the pixel editor (the dialog covers the header)
applyGrey();
document.querySelectorAll('#tabs button').forEach((b) => b.addEventListener('click', () => { ui.tab = b.dataset.tab; if (ITEM_TABS.includes(ui.tab)) { const it = hub.items[ui.item]; if (it && tabOf(it) !== ui.tab) ui.item = null; } render(); }));
$('search').addEventListener('input', (e) => { ui.railQ = e.target.value; renderRail(); });
$('boardBtn').addEventListener('click', () => { ui.item = null; render(); });
$('exportBtn').addEventListener('click', async () => { try { if (!(await flushSave())) return; const r = await api('/api/export', { method: 'POST' }); if (r.library) { await hubRefresh(); render(); } toast(`เขียน ${r.file} แล้ว (เงา ${r.units} ตัว · ชื่อ ${r.names} ตัว)${r.library ? ` · เก็บเข้าคลังถาวร ${r.library} ไฟล์` : ''}${r.sample ? ' · ส่งภาพ ขนาด เงา ทั้ง 2 ร่างเข้าตัวอย่าง Godot แล้ว' : ''}`); if (r.sampleErr) toast('ส่งเข้าตัวอย่าง Godot ไม่สำเร็จ: ' + r.sampleErr); } catch (e) { toast(e.message); } });
$('dlg').addEventListener('click', (e) => { if (e.target === $('dlg') && !$('dlg').classList.contains('pxed-dlg')) $('dlg').close(); }); // the pixel editor closes only by its own buttons
api('/api/game').then((j) => { gameInfo = j; if (hub) render(); }).catch(() => { gameInfo = {}; });
api('/api/hub').then((j) => { hub = j; applyFrames(); render(); pollJob(); }).catch((e) => { $('main').append(h('p', { class: 'bad' }, 'โหลดข้อมูลไม่ได้: ' + e.message)); });
