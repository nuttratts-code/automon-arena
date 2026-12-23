'use strict';
// Panels, input, sound and the main loop. innerHTML only ever gets constants from stones.js and numbers.
{
const $ = id => document.getElementById(id);
const PANELS = ['start', 'pick', 'rig', 'end', 'codex'];
let mode = 'start', sel = null, offer = [], slotsSeen = 3, codexFrom = 'start', best = 0;
try { best = Math.max(0, Math.min(86400, Number(localStorage.getItem('deep-stones-best')) || 0)); } catch {}

const clock = t => `${Math.floor(t / 60)}:${String(Math.floor(t % 60)).padStart(2, '0')}`;
function show(name) { // null = play
  mode = name || 'play'; for (const p of PANELS) $(p).hidden = p !== name;
  $('hud').hidden = !S || name === 'start' || name === 'end' || name === 'codex'; $('joy').hidden = true; stick = null; keys.clear(); steer();
  if (name) { const p = $(name); p.scrollTop = 0; if (name === 'start') poster($('art')); else (p.querySelector('#go:not(:disabled),.card') || p.querySelector('button'))?.focus({ preventScroll: true }); } else { cv.focus({ preventScroll: true }); if (S) S.safeT = Math.max(S.safeT, .5); }
}

// ---------- stones as pictures: round = skill, six-sided = support ----------
function gemSVG(id) {
  const d = STONES[id], c = COLORS[d.el], skill = d.kind === 'skill', k = skill ? 'M24 2A22 22 0 1 0 24 46A22 22 0 1 0 24 2Z' : 'M21 3Q24 1.300 27 3L41 11Q44 12.800 44 16V32Q44 35.200 41 37L27 45Q24 46.700 21 45L7 37Q4 35.200 4 32V16Q4 12.800 7 11Z';
  const cut = skill ? 'M24 46A22 22 0 0 0 46 24C38 36 22 40 6 36A22 22 0 0 0 24 46Z' : 'M44 24V32Q44 35.200 41 37L27 45Q24 46.700 21 45L7 37C22 40 36 36 44 24Z';
  return `<svg class="gem" viewBox="0 0 48 48" aria-hidden="true"><path d="${k}" fill="${c}"/><path d="${cut}" fill="#0b2f36" opacity=".2"/><path d="${skill ? 'M8 20A17 17 0 0 1 21 7' : 'M9 17L22 9'}" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" opacity=".85"/><path d="${GLYPH[id]}" transform="translate(11 11.500) scale(1.080)" fill="none" stroke="#0b2f36" stroke-width="2.100" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
}
const label = id => `${STONES[id].name} ${isSkill(id) ? 'หินสกิล' : 'หินเสริม'}`;
const effect = (id, lv) => isSkill(id) ? `${STONES[id].info} ดาเมจ ${resolve(id, lv, []).dmg.toFixed(0)}` : STONES[id].text(lv - 1);
const works = id => STONES[id].need ? `ใช้กับ: ${STONES[id].need.map(t => TAGS[t]).join(', ')}` : STONES[id].link ? 'ต้องมีสกิล 2 ก้อนขึ้นไปบนเชือกเดียวกัน' : 'ใช้ได้กับทุกสกิล';
const stone = (id, lv, cls = '', at = '') => `<button type="button" class="st ${cls}" data-id="${id}" ${at} aria-label="${label(id)} เลเวล ${lv}">${gemSVG(id)}<span class="lvl">${lv}</span></button>`;

// ---------- first screen ----------
$('demo').innerHTML = `<div class="rope">${['bolt', 'split', 'pierce'].map(i => `<span class="st">${gemSVG(i)}</span>`).join('')}</div><p>ลูกไอเดือด + แยกร่าง + ทะลุ = ยิงทีละ 3 ลูก ทะลุทั้งแถว ย้ายหินเมื่อไหร่ก็ได้ สกิลเปลี่ยนทันที</p>`;
$('starters').innerHTML = Object.keys(SKILLS).map(id => `<button type="button" data-start="${id}">${gemSVG(id)}<span>${STONES[id].name}</span><small>${STONES[id].info}</small></button>`).join('');
$('starters').onclick = e => { const b = e.target.closest('[data-start]'); if (!b) return; wake(); newRun(b.dataset.start); slotsSeen = 3; strip(); show(null); say('ลงน้ำแล้ว ว่ายหลบฝูงไว้'); };
$('codexBtn').onclick = () => { codexFrom = 'start'; show('codex'); };
$('codexBack').onclick = () => show(codexFrom);
$('allStones').innerHTML = Object.keys(STONES).map(id => `<div class="stone">${gemSVG(id)}<div><b>${STONES[id].name}</b><p>${isSkill(id) ? `${STONES[id].info} (${STONES[id].tags.map(t => TAGS[t]).join(', ')})` : `${effect(id, 1)}. ${works(id)}`}</p></div></div>`).join('');
const bestText = () => { $('best').textContent = best ? `รอดนานสุด ${clock(best)}` : ''; };

// ---------- level up ----------
function level() {
  offer = offers();
  if (!offer.length) { S.pending = 0; S.hp = Math.min(S.maxHp, S.hp + 25); return show(null); } // every stone is at its top level
  cards(); show('pick'); snd('level');
}
function cards() {
  const n = sockets(S.lv).reduce((a, b) => a + b);
  $('pickTitle').textContent = `เลเวล ${S.lv - S.pending + 1} เลือกหิน 1 ก้อน`;
  $('pickNote').textContent = n > slotsSeen ? `เชือกได้ช่องใหม่ ${n - slotsSeen} ช่อง` : S.pending > 1 ? `เลือกได้อีก ${S.pending} ครั้ง` : 'เลือกซ้ำก้อนเดิม = หินก้อนนั้นเลเวลขึ้น';
  $('cards').innerHTML = offer.map((id, i) => {
    const l = S.levels[id] || 0, own = Object.keys(S.levels).filter(isSkill);
    const fit = isSkill(id) ? '' : id === 'fuse' ? own.filter(k => k !== 'blades') : own.filter(k => resolve(k, 1, [[id, 1]]).used.length);
    const f = isSkill(id) ? '' : `<span class="fit ${fit.length ? '' : 'no'}">${fit.length ? 'ใช้กับ ' + fit.map(k => STONES[k].name).join(', ') : 'ยังไม่มีสกิลที่ใช้ได้'}</span>`;
    return `<button type="button" class="card" data-pick="${i}">${gemSVG(id)}<b>${STONES[id].name}</b><em>${isSkill(id) ? 'หินสกิล' : 'หินเสริม'}, ${l ? `เลเวล ${l} เป็น ${l + 1}` : 'ก้อนใหม่'}</em><span>${effect(id, l + 1)}</span>${f}</button>`;
  }).join('');
  $('reroll').textContent = `สุ่มใหม่ (เหลือ ${S.rerolls})`; $('reroll').disabled = !S.rerolls;
}
function choose(i) { const id = offer[i]; if (!id || mode !== 'pick') return; const isNew = gain(id); snd('place'); S.pending--; after(isNew ? id : null); }
function after(id) {
  const n = sockets(S.lv).reduce((a, b) => a + b), more = n > slotsSeen; slotsSeen = n; strip();
  if (id || (more && S.bag.length)) return rig(id);
  S.pending > 0 ? level() : show(null);
}
$('cards').onclick = e => { const b = e.target.closest('[data-pick]'); if (b) choose(+b.dataset.pick); };
$('reroll').onclick = () => { if (S.rerolls > 0) { S.rerolls--; offer = offers(); cards(); } };
$('skip').onclick = () => { S.pending--; S.hp = Math.min(S.maxHp, S.hp + 25); after(null); };

// ---------- arrange ----------
function rig(id) { sel = id ? { id, from: null } : null; $('rigFoot').hidden = false; $('quitFoot').hidden = true; drawRig(); show('rig'); }
function drawRig(hover) {
  const hint = sel && !sel.from ? suggest(sel.id, S.strings, S.levels) : null;
  $('ropes').innerHTML = S.strings.map((row, s) => {
    const at = nextUnlock(S.lv, s); if (!row.length) return `<div class="row"><span class="later">เชือกเส้นที่ ${s + 1} เปิดที่เลเวล ${at}</span></div>`;
    const list = compile([row], S.levels), used = new Set(list.flatMap(c => c.st.used)), dead = row.filter(i => i && !isSkill(i) && !used.has(i));
    const cells = row.map((i, n) => i ? stone(i, S.levels[i], `${sel?.from && sel.id === i ? 'sel' : ''} ${dead.includes(i) ? 'idle' : ''}`, `data-s="${s}" data-i="${n}"`)
      : `<button type="button" class="slot ${hint && hint[0] === s && hint[1] === n ? 'here' : ''}" data-s="${s}" data-i="${n}" aria-label="ช่องว่าง เชือก ${s + 1} ช่อง ${n + 1}"></button>`).join('');
    const nums = list.map(c => `<div><b>${STONES[c.id].name}</b>&ensp; ${describe(c).map(([k, v]) => `<span>${k} <b>${v}</b></span>`).join(' ')}</div>`).join('');
    const bad = dead.length ? `<div class="warn">${dead.map(i => STONES[i].name).join(', ')} ยังไม่มีผลบนเชือกนี้</div>` : '';
    return `<div class="row"><div class="rope">${cells}${at ? `<span class="lock" title="ช่องนี้เปิดที่เลเวล ${at}">Lv${at}</span>` : ''}</div><div class="nums">${nums || (dead.length ? '' : 'เชือกว่าง ใส่หินสกิลก่อน')}${bad}</div></div>`;
  }).join('');
  $('bag').innerHTML = S.bag.length ? S.bag.map(i => stone(i, S.levels[i], sel && !sel.from && sel.id === i ? 'sel' : '')).join('') : '<p>ว่าง หินที่ถอดออกจะมาอยู่ตรงนี้</p>';
  $('rigNote').textContent = !casters.length ? 'ต้องมีหินสกิลบนเชือกอย่างน้อย 1 ก้อน' : sel ? (sel.from ? 'แตะช่องที่จะย้ายไป หรือแตะกระเป๋าเพื่อถอดออก' : hint ? 'แตะช่องที่ต้องการ ช่องขอบเหลืองคือที่แนะนำ' : 'แตะช่องที่ต้องการ หรือเก็บไว้ในกระเป๋าก่อน') : 'แตะหินแล้วแตะช่องปลายทาง หรือลากไปวางก็ได้';
  $('go').disabled = !casters.length; detail(hover || sel?.id);
}
function detail(id) {
  if (!id) { $('detail').innerHTML = '<p>แตะหินเพื่อดูว่ามันทำอะไร</p>'; return; }
  const l = S.levels[id] || 1;
  $('detail').innerHTML = `<h3>${STONES[id].name}</h3><p>${isSkill(id) ? 'หินสกิล' : 'หินเสริม'} เลเวล ${l}${l >= MAX_LV ? ' (สูงสุด)' : ''}</p><p>${effect(id, l)}</p><p style="color:var(--soft)">${isSkill(id) ? 'ชนิด: ' + STONES[id].tags.map(t => TAGS[t]).join(', ') : works(id)}</p>${l < MAX_LV && !isSkill(id) ? `<p style="color:var(--soft)">เลเวลหน้า: ${effect(id, l + 1)}</p>` : ''}`;
}
const place = (id, from, to) => { if (from && to && from.s === to.s && from.i === to.i) return; move(id, from, to); snd('place'); sel = null; strip(); drawRig(id); };
const where = el => el?.dataset.s != null ? { s: +el.dataset.s, i: +el.dataset.i } : null;
let drag = null;
$('rig').addEventListener('pointerdown', e => { const b = e.target.closest('.st'); if (b) drag = { id: b.dataset.id, from: where(b), x: e.clientX, y: e.clientY, on: false }; });
addEventListener('pointermove', e => {
  if (!drag) return;
  if (!drag.on && Math.hypot(e.clientX - drag.x, e.clientY - drag.y) > 8) { drag.on = true; $('ghost').innerHTML = gemSVG(drag.id); $('ghost').hidden = false; sel = { id: drag.id, from: drag.from }; drawRig(); }
  if (drag.on) { $('ghost').style.left = e.clientX + 'px'; $('ghost').style.top = e.clientY + 'px'; }
});
let dropped = 0; // the click that follows a drop is not a tap
addEventListener('pointerup', e => {
  const d = drag; drag = null; $('ghost').hidden = true; if (!d?.on) return; dropped = performance.now();
  const t = document.elementFromPoint(e.clientX, e.clientY), to = where(t?.closest('[data-s]')); sel = null;
  if (to) return place(d.id, d.from, to), drawRig(d.id);
  if (t?.closest('[data-bag]') && d.from) return place(d.id, d.from, null);
  drawRig(d.id);
});
addEventListener('pointercancel', () => { drag = null; $('ghost').hidden = true; });
$('rigGrid').onclick = e => {
  if (performance.now() - dropped < 250) return;
  const c = e.target.closest('[data-s]'), b = e.target.closest('#bag .st');
  if (c) {
    const to = where(c), id = S.strings[to.s][to.i];
    if (sel && !(sel.from && sel.from.s === to.s && sel.from.i === to.i)) return place(sel.id, sel.from, to);
    sel = sel || !id ? null : { id, from: to }; return drawRig(id);
  }
  if (b) { sel = sel && !sel.from && sel.id === b.dataset.id ? null : { id: b.dataset.id, from: null }; return drawRig(b.dataset.id); }
  if (e.target.closest('[data-bag]') && sel?.from) place(sel.id, sel.from, null);
};
$('rigGrid').addEventListener('pointerover', e => { const b = e.target.closest('.st'); if (b && e.pointerType === 'mouse' && !drag) detail(b.dataset.id); });
$('go').onclick = () => { if (casters.length) S.pending > 0 ? level() : show(null); };
$('quit').onclick = () => { $('rigFoot').hidden = true; $('quitFoot').hidden = false; $('quitNo').focus(); };
$('quitNo').onclick = () => { $('rigFoot').hidden = false; $('quitFoot').hidden = true; $('go').focus(); };
$('quitYes').onclick = () => { S = null; bestText(); show('start'); };
$('rigBtn').onclick = () => { if (mode === 'play') rig(); };

// ---------- end ----------
function end() {
  const old = best; best = Math.max(best, Math.floor(S.t)); try { localStorage.setItem('deep-stones-best', best); } catch {}
  $('endTitle').textContent = S.won ? 'ล้มปลาโคมได้แล้ว' : 'ฝูงกลืนคุณไป';
  $('endNote').textContent = S.won ? 'เชือกชุดนี้ใช้ได้จริง ลองเริ่มด้วยหินสกิลก้อนอื่นดู' : S.t < 160 ? 'ช่วงต้นลองใส่หินเสริมบนเชือกเดียวกับสกิลหลักให้ครบก่อน' : S.t > old ? 'ไปได้ไกลกว่าเดิม' : `สถิติเดิมคือ ${clock(old)}`;
  $('endFacts').innerHTML = [[clock(S.t), 'เวลาที่รอด'], [S.lv, 'เลเวล'], [S.kills, 'ตัวที่ล้มได้']].map(([v, k]) => `<div><b>${v}</b>${k}</div>`).join('');
  const d = Object.entries(S.dmgBy).sort((a, b) => b[1] - a[1]), top = d[0]?.[1] || 1;
  $('endBars').innerHTML = d.map(([id, v]) => `<div class="dmg"><b>${STONES[id].name}</b><i style="width:${Math.max(1, v / top * 100)}%;background:${{ heat: '#ff8f4a', cold: '#4fb4d8', shock: '#e5b926', phys: '#7a9a9c' }[STONES[id].el]}"></i><span>${Math.round(v).toLocaleString('en-US')}</span></div>`).join('') || '<p>ยังไม่ได้ทำดาเมจ</p>';
  $('endRopes').innerHTML = S.strings.filter(r => r.some(Boolean)).map(r => `<div class="rope">${r.filter(Boolean).map(i => `<span class="st">${gemSVG(i)}<span class="lvl">${S.levels[i]}</span></span>`).join('')}</div>`).join('');
  show('end');
}
$('again').onclick = () => { S = null; bestText(); show('start'); };

// ---------- in play ----------
function strip() { $('strip').innerHTML = S.strings.filter(r => r.length).map(r => `<div class="mini">${r.map(i => i ? gemSVG(i) : '<i></i>').join('')}</div>`).join(''); }
let sayT = 0; function say(t) { $('say').textContent = t; $('say').classList.add('on'); clearTimeout(sayT); sayT = setTimeout(() => $('say').classList.remove('on'), 2200); }
function hud() {
  $('xp').firstElementChild.style.width = Math.min(100, S.xp / needXp(S.lv) * 100) + '%';
  $('lv').textContent = `เลเวล ${S.lv}`; $('kills').textContent = `${S.kills.toLocaleString('en-US')} ตัว`; $('clock').textContent = clock(S.t);
  $('boss').hidden = !S.boss; if (S.boss) { $('boss').firstElementChild.textContent = FOES[S.boss.kind].name; $('boss').querySelector('i').style.width = Math.max(0, S.boss.hp / S.boss.maxHp * 100) + '%'; }
}
const keys = new Set(); let stick = null;
const DIR = { KeyW: [0, -1], ArrowUp: [0, -1], KeyS: [0, 1], ArrowDown: [0, 1], KeyA: [-1, 0], ArrowLeft: [-1, 0], KeyD: [1, 0], ArrowRight: [1, 0] };
function steer() {
  let x = stick?.dx || 0, y = stick?.dy || 0; for (const k of keys) { x += DIR[k][0]; y += DIR[k][1]; }
  const l = Math.hypot(x, y); input.x = l > 1 ? x / l : x; input.y = l > 1 ? y / l : y;
}
addEventListener('keydown', e => {
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  if (mode === 'play') {
    if (DIR[e.code]) { keys.add(e.code); steer(); e.preventDefault(); }
    else if (e.code === 'KeyE' || e.code === 'Escape') { rig(); e.preventDefault(); }
  } else if (e.repeat) return;
  else if (mode === 'pick') { if (/^(Digit|Numpad)[123]$/.test(e.code)) choose(+e.code.slice(-1) - 1); else if (e.code === 'KeyR') $('reroll').click(); }
  else if (mode === 'rig' && (e.code === 'KeyE' || e.code === 'Escape')) $('go').click();
  else if (mode === 'codex' && e.code === 'Escape') $('codexBack').click();
});
addEventListener('keyup', e => { keys.delete(e.code); steer(); });
addEventListener('blur', () => { keys.clear(); steer(); });
document.addEventListener('visibilitychange', () => { if (document.hidden && mode === 'play') rig(); });
cv.addEventListener('pointerdown', e => { if (mode !== 'play' || stick) return; cv.setPointerCapture(e.pointerId); stick = { id: e.pointerId, x: e.clientX, y: e.clientY, dx: 0, dy: 0 }; const j = $('joy'); j.style.left = e.clientX + 'px'; j.style.top = e.clientY + 'px'; j.firstElementChild.style.translate = '0 0'; j.hidden = false; });
cv.addEventListener('pointermove', e => {
  if (!stick || e.pointerId !== stick.id) return;
  const x = e.clientX - stick.x, y = e.clientY - stick.y, l = Math.hypot(x, y) || 1, m = Math.min(1, l / 44); stick.dx = l < 6 ? 0 : x / l * m; stick.dy = l < 6 ? 0 : y / l * m; steer();
  $('joy').firstElementChild.style.translate = `${x / l * Math.min(l, 50)}px ${y / l * Math.min(l, 50)}px`;
});
for (const t of ['pointerup', 'pointercancel']) cv.addEventListener(t, e => { if (stick?.id === e.pointerId) { stick = null; $('joy').hidden = true; steer(); } });

// ---------- sound: short tones made in the browser ----------
let ac = null, sound = true; const lastAt = {};
try { sound = localStorage.getItem('deep-stones-sound') !== '0'; } catch {}
function wake() { try { ac = ac || new (window.AudioContext || window.webkitAudioContext)(); ac.resume(); } catch {} }
const TONE = { hit: [210, 130, .05, 'triangle', .035, .06], pick: [880, 1250, .07, 'sine', .035, .05], level: [440, 990, .3, 'triangle', .1, .2], place: [300, 520, .1, 'triangle', .12, 0], ouch: [160, 70, .18, 'sawtooth', .08, .1], boss: [90, 55, .7, 'sawtooth', .12, .5],
  heat: [320, 150, .12, 'triangle', .05, .12], cold: [980, 420, .1, 'sine', .04, .12], shock: [700, 1500, .07, 'square', .02, .12], phys: [130, 60, .2, 'sine', .11, .12] };
function snd(k) {
  if (!ac || !sound) return; const [a, b, d, type, vol, gap] = TONE[k], t = ac.currentTime; if (t - (lastAt[k] ?? -9) < gap) return; lastAt[k] = t;
  const o = ac.createOscillator(), v = ac.createGain(); o.type = type; o.frequency.setValueAtTime(a, t); o.frequency.exponentialRampToValueAtTime(b, t + d); v.gain.setValueAtTime(vol, t); v.gain.exponentialRampToValueAtTime(.0008, t + d); o.connect(v).connect(ac.destination); o.start(t); o.stop(t + d);
}
const sndLabel = () => { $('sndBtn').textContent = sound ? 'เสียงเปิด' : 'เสียงปิด'; $('sndBtn').setAttribute('aria-pressed', sound); };
$('sndBtn').onclick = () => { sound = !sound; wake(); sndLabel(); try { localStorage.setItem('deep-stones-sound', sound ? '1' : '0'); } catch {} if (mode === 'play') cv.focus({ preventScroll: true }); };

// ---------- loop ----------
Object.assign(hooks, { level, end, sound: snd, say });
let last = 0, acc = 0, tick = 0;
function frame(ms) {
  requestAnimationFrame(frame);
  const dt = Math.min(.1, (ms - last) / 1000 || 0); last = ms;
  if (mode === 'play') { acc += dt; while (acc >= 1 / 60 && mode === 'play') { acc -= 1 / 60; step(1 / 60); } } else acc = 0;
  draw(ms / 1000); if (S && ++tick % 6 === 0) hud();
}
function boot(d) { // d = a run kept over a page update
  fit(); sndLabel(); bestText(); new ResizeObserver(() => poster($('art'))).observe($('art'));
  if (d?.run && loadRun(d.run)) { slotsSeen = sockets(S.lv).reduce((a, b) => a + b); strip(); rig(); } else show('start');
  requestAnimationFrame(frame);
}
const hot = window.claude?.hot;
hot?.snapshot?.(() => ({ run: saveRun() }));
hot?.ready ? hot.ready(boot) : boot(hot?.data);
}
