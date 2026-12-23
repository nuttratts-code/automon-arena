'use strict';
// Stone data + the pure maths of a string (no page, no canvas). Tested by stones.test.js.
// Skill stones cast by themselves. Support stones change every skill stone on the SAME string.
// All numbers here are first proposals (ค่าเสนอ) for the prototype.

const MAX_LV = 5;
const TAGS = { proj: 'กระสุน', area: 'วงกว้าง', arc: 'กระโดดหาเป้า', orbit: 'วนรอบตัว', mine: 'วางดัก', tower: 'ป้อม', hold: 'ค้างบนพื้น',
  heat: 'ร้อน', cold: 'เย็น', shock: 'ไฟฟ้า', phys: 'แรงกระแทก' };
const COLORS = { heat: '#ff8f4a', cold: '#8fdcf5', shock: '#ffe066', phys: '#a5bfc4', sup: '#f59ab0' };

const pc = v => Math.round(v * 100);

// ---------- skill stones ----------
const SKILLS = {
  bolt: { name: 'ลูกไอเดือด', el: 'heat', tags: ['proj', 'area', 'heat'], info: 'ยิงใส่ตัวใกล้สุด โดนแล้วแตกเป็นวงเล็กและติดไฟ',
    base: { dmg: 13, cd: .85, speed: 400, burst: .6, burstR: 44, burn: .18 } },
  spear: { name: 'หอกน้ำแข็ง', el: 'cold', tags: ['proj', 'cold'], info: 'พุ่งเร็ว ทะลุเป็นแถว ทำให้เป้าช้าลง',
    base: { dmg: 16, cd: 1, speed: 640, pierce: 2, chill: .25 } },
  arc: { name: 'สายปลาไหล', el: 'shock', tags: ['arc', 'shock'], info: 'สายไฟกระโดดจากตัวหนึ่งไปอีกตัว เป้าโดนแรงขึ้น',
    base: { dmg: 11, cd: 1.05, chain: 3, shock: .12 } },
  nova: { name: 'คลื่นกระแทก', el: 'phys', tags: ['area', 'phys'], info: 'ระเบิดคลื่นรอบตัว ผลักศัตรูออกไป',
    base: { dmg: 17, cd: 1.5, radius: 118 } },
  blades: { name: 'ใบพัดวน', el: 'phys', tags: ['orbit', 'phys'], info: 'ใบพัดหมุนรอบตัวตลอดเวลา ไม่ต้องร่าย',
    base: { dmg: 9, cd: .45, count: 2, radius: 82 } },
  mine: { name: 'ไข่ลาวา', el: 'heat', tags: ['mine', 'area', 'heat'], info: 'วางไข่ไว้ใกล้ตัว ศัตรูเหยียบแล้วระเบิดวงกว้าง',
    base: { dmg: 32, cd: 1.6, radius: 84, burn: .15, dur: 12 } },
  tower: { name: 'ปะการังไฟ', el: 'shock', tags: ['tower', 'proj', 'shock'], info: 'ปักปะการังลงพื้น ยิงศัตรูแทนเรา 9 วินาที',
    base: { dmg: 9, cd: 5, speed: 460, dur: 9, shock: .1 } },
  whirl: { name: 'วังน้ำวน', el: 'cold', tags: ['area', 'hold', 'cold'], info: 'เปิดวังน้ำใต้ฝูง ดูดเข้ากลางและกัดเรื่อยๆ',
    base: { dmg: 6, cd: 4, radius: 92, dur: 3, chill: .3 } },
};

// ---------- support stones ----------
// need = works only on a skill with one of these tags (null = every skill). n = level - 1.
const SUPPORTS = {
  split: { name: 'แยกร่าง', need: ['proj', 'arc', 'mine', 'orbit'],
    text: n => `จำนวน +${n >= 3 ? 3 : 2} แต่ดาเมจต่อลูกเหลือ ${pc(.62 + .05 * n)}%`,
    apply: (s, n) => { s.count += n >= 3 ? 3 : 2; s.dmg *= .62 + .05 * n; } },
  pierce: { name: 'ทะลุ', need: ['proj'], text: n => `กระสุนทะลุเพิ่ม ${2 + n} ตัว`, apply: (s, n) => { s.pierce += 2 + n; } },
  chain: { name: 'เด้งต่อ', need: ['proj', 'arc'], text: n => `โดนแล้วเด้งหาตัวใหม่อีก ${2 + (n >> 1)} ครั้ง ดาเมจเหลือ ${pc(.82 + .04 * n)}%`,
    apply: (s, n) => { s.chain += 2 + (n >> 1); s.dmg *= .82 + .04 * n; } },
  burst: { name: 'แตกปลาย', need: ['proj', 'arc'], text: n => `ทุกครั้งที่โดน ระเบิดวงเล็กแรง ${pc(.45 + .1 * n)}% ของดาเมจ`,
    apply: (s, n) => { s.burst += .45 + .1 * n; s.burstR = Math.max(s.burstR, 40) + 10; s.tags.add('area'); } },
  wide: { name: 'ขยายวง', need: ['area', 'orbit'], text: n => `วงและรัศมีกว้างขึ้น ${pc(.3 + .1 * n)}%`, apply: (s, n) => { s.areaMul *= 1.3 + .1 * n; } },
  rapid: { name: 'เร่งจังหวะ', need: null, text: n => `ร่ายเร็วขึ้น ${pc(.35 + .1 * n)}% ดาเมจเหลือ 90%`, apply: (s, n) => { s.rateMul *= 1.35 + .1 * n; s.dmg *= .9; } },
  heavy: { name: 'ถ่วงหนัก', need: null, text: n => `ดาเมจ +${pc(.5 + .15 * n)}% แต่ร่ายช้าลงเหลือ 80%`, apply: (s, n) => { s.dmg *= 1.5 + .15 * n; s.rateMul *= .8; } },
  ember: { name: 'เชื้อร้อน', need: null, text: n => `ดาเมจ +${pc(.15 + .05 * n)}% และติดไฟแรง ${pc(.25 + .08 * n)}% ต่อวินาที`,
    apply: (s, n) => { s.dmg *= 1.15 + .05 * n; s.burn += .25 + .08 * n; } },
  frost: { name: 'เชื้อเย็น', need: null, text: n => `ดาเมจ +${pc(.1 + .05 * n)}% และทำให้ช้าลงอีก ${pc(.25 + .05 * n)}%`,
    apply: (s, n) => { s.dmg *= 1.1 + .05 * n; s.chill += .25 + .05 * n; } },
  spark: { name: 'เชื้อไฟฟ้า', need: null, text: n => `เป้าที่โดน รับดาเมจทุกอย่างเพิ่มอีก ${pc(.2 + .05 * n)}%`, apply: (s, n) => { s.shock += .2 + .05 * n; } },
  keen: { name: 'คมกริบ', need: null, text: n => `โอกาสคริติคอล +${pc(.18 + .06 * n)}% คริแรงขึ้นเป็น 2.5 เท่า`, apply: (s, n) => { s.crit += .18 + .06 * n; s.critMul = 2.5; } },
  echo: { name: 'ก้องซ้ำ', need: ['proj', 'area', 'arc', 'mine'], text: n => `ร่ายซ้ำอีก 1 ครั้งทันที ดาเมจครั้งละ ${pc(.68 + .05 * n)}%`,
    apply: (s, n) => { s.echo = 1; s.dmg *= .68 + .05 * n; } },
  leech: { name: 'ดูดชีพ', need: null, text: n => `ดาเมจที่ทำได้ ${(1.2 + .4 * n).toFixed(1)}% กลับมาเป็นเลือด`, apply: (s, n) => { s.leech += .012 + .004 * n; } },
  corpse: { name: 'ซากระเบิด', need: null, text: n => `ศัตรูที่ตาย ระเบิดแรง ${pc(.2 + .06 * n)}% ของเลือดเต็มมัน`, apply: (s, n) => { s.corpse += .2 + .06 * n; } },
  fuse: { name: 'ชนวน', need: null, link: true, text: n => `สกิลซ้ายสุดโดนศัตรู มีโอกาส ${pc(.25 + .07 * n)}% จุดสกิลอื่นในสายเดียวกันตรงนั้น (สกิลอื่นเลิกร่ายเอง)`,
    apply: () => {} },
};

const STONES = {};
for (const [id, d] of Object.entries(SKILLS)) STONES[id] = { id, kind: 'skill', ...d };
for (const [id, d] of Object.entries(SUPPORTS)) STONES[id] = { id, kind: 'sup', el: 'sup', ...d };
const isSkill = id => STONES[id].kind === 'skill';

// ---------- strings: which socket opens at which level ----------
const UNLOCK = [[1, 0], [1, 0], [1, 0], [3, 1], [3, 1], [5, 1], [7, 0], [9, 2], [9, 2], [11, 1], [13, 2], [15, 0], [17, 2], [19, 1], [21, 0]];
function sockets(lv) { const n = [0, 0, 0]; for (const [at, s] of UNLOCK) if (lv >= at) n[s]++; return n; }
const nextUnlock = (lv, s) => { const u = UNLOCK.find(([at, k]) => k === s && at > lv); return u ? u[0] : 0; };

// ---------- maths ----------
// sups = [[id, level], …]. Returns final numbers; `used` = the supports that changed this skill.
function resolve(id, lv, sups) {
  const k = STONES[id], b = k.base;
  const s = { id, lv, tags: new Set(k.tags), dmg: b.dmg * (1 + .3 * (lv - 1)), cd: b.cd, rateMul: 1, areaMul: 1, count: b.count || 1, pierce: b.pierce || 0,
    chain: b.chain || 0, speed: b.speed || 0, radius: b.radius || 0, burst: b.burst || 0, burstR: b.burstR || 0, burn: b.burn || 0, chill: b.chill || 0,
    shock: b.shock || 0, crit: .05, critMul: 2, echo: 0, leech: 0, corpse: 0, dur: b.dur || 0, used: [] };
  // `burst` first: it turns a skill into an area skill, so `wide` on the same string works whatever the order
  const order = [...sups].sort((a, z) => (z[0] === 'burst') - (a[0] === 'burst'));
  for (const [sid, slv] of order) {
    const p = STONES[sid];
    if (p.link || (p.need && !p.need.some(t => s.tags.has(t)))) continue;
    p.apply(s, slv - 1); s.used.push(sid);
  }
  s.radius *= s.areaMul; s.burstR *= s.areaMul;
  s.chill = Math.min(.7, s.chill); s.crit = Math.min(1, s.crit);
  s.rate = s.rateMul / s.cd;
  return s;
}

// strings = [[id|null,…]×3], levels = {id: level}. Returns every skill that is on a string, ready to cast.
function compile(strings, levels) {
  const out = [];
  strings.forEach((row, si) => {
    const ids = row.filter(Boolean), skills = ids.filter(isSkill), sups = ids.filter(i => !isSkill(i)).map(i => [i, levels[i]]);
    const list = skills.map(id => ({ id, str: si, st: resolve(id, levels[id], sups), timer: 0, triggered: false, fuse: null }));
    const targets = list.slice(1).filter(c => c.id !== 'blades'); // spinning blades are always on, nothing to trigger
    if (ids.includes('fuse') && targets.length) {
      list[0].fuse = { chance: .25 + .07 * (levels.fuse - 1), targets: targets.map(c => ({ c, ready: 0, gap: Math.max(.4, .45 * c.st.cd / c.st.rateMul) })) };
      for (const c of targets) c.triggered = true;
      for (const c of list) c.st.used.push('fuse');
    }
    out.push(...list);
  });
  return out;
}

// Does support `id` change any skill of this string?
const worksOn = (id, row, levels) => compile([row], levels).some(c => c.st.used.includes(id));

// Best empty socket for a stone: [string, index] or null.
function suggest(id, strings, levels) {
  const free = strings.map(r => r.indexOf(null));
  if (isSkill(id)) { // a string without a skill first
    let i = strings.findIndex((r, s) => free[s] >= 0 && !r.some(x => x && isSkill(x)));
    if (i < 0) i = strings.findIndex((r, s) => free[s] >= 0);
    return i < 0 ? null : [i, free[i]];
  }
  let best = null, score = 0;
  strings.forEach((r, s) => {
    if (free[s] < 0) return;
    const row = r.slice(); row[free[s]] = id;
    const n = compile([row], levels).filter(c => c.st.used.includes(id)).length;
    if (n > score) { score = n; best = [s, free[s]]; }
  });
  return best;
}

// Short stat list for the player: [[label, value], …]
function describe(c) {
  const s = c.st, f1 = v => (v < 10 ? v.toFixed(1) : String(Math.round(v))).replace(/\.0$/, ''), o = [['ดาเมจ', f1(s.dmg)]];
  if (c.triggered) o.push(['ร่าย', 'เมื่อชนวนติด']);
  else if (s.id === 'blades') o.push(['หมุนตี', `${f1(s.rate)}/วิ`]);
  else o.push(['ร่าย', `${f1(s.rate)}/วิ${s.echo ? ' ×2' : ''}`]);
  if (s.count > 1) o.push(['จำนวน', s.count]);
  if (s.pierce) o.push(['ทะลุ', s.pierce]);
  if (s.chain) o.push([s.id === 'arc' ? 'กระโดด' : 'เด้ง', s.chain]);
  if (s.radius) o.push(['รัศมี', Math.round(s.radius)]);
  if (s.burst) o.push(['ระเบิด', `${pc(s.burst)}%`]);
  if (s.burn) o.push(['ติดไฟ', `${pc(s.burn)}%`]);
  if (s.chill) o.push(['ช้าลง', `${pc(s.chill)}%`]);
  if (s.shock) o.push(['รับเจ็บ', `+${pc(s.shock)}%`]);
  if (s.crit > .05) o.push(['คริ', `${pc(s.crit)}%`]);
  return o;
}

// ---------- icons (24×24 line drawings, all drawn for this prototype) ----------
const GLYPH = {
  bolt: 'M12 21a6 6 0 0 1-6-6c0-3 2-4 2-7 2 1 3 2 3 4 2-2 2-5 1-9 4 2 6 7 6 12a6 6 0 0 1-6 6Z',
  spear: 'M4 20 14 10M14 10l-1-4 7-3-3 7-3 0ZM7 13l4 4',
  arc: 'M3 8l6 1-3 5 8-2-3 6 10-3',
  nova: 'M12 10a2 2 0 1 0 0 4 2 2 0 0 0 0-4M12 5.500a6.500 6.500 0 1 0 0 13 6.500 6.500 0 0 0 0-13M4 4l2 2M20 4l-2 2M4 20l2-2M20 20l-2-2',
  blades: 'M12 12c-2-5 0-8 4-9 1 4 0 7-4 9ZM12 12c5 0 7 3 6 7-4 0-6-2-6-7ZM12 12c-3 4-7 4-9 1 2-3 6-4 9-1Z',
  mine: 'M12 3c4 0 7 6 7 10.500a7 7 0 0 1-14 0C5 9 8 3 12 3ZM8 12l3 2-1 3M14 8l-1 3 3 2',
  tower: 'M12 21V9M12 15l-5-3V7M12 12l5-3V5M12 9V3M8 21h8M7 12l-3-1M17 9l3-1',
  whirl: 'M12 12c1-2 4-1 4 2 0 3-4 5-7 3-4-2-4-8 0-11 5-3 11 0 12 6',
  split: 'M4 12h6M10 12l9-7M10 12h10M10 12l9 7M15 5h4v4M15 19h4v-4',
  pierce: 'M3 12h17M16 8l4 4-4 4M9 5v5M9 14v5M13 6v4M13 14v4',
  chain: 'M3 18l5-11 5 9 4-10 4 6M18 12h3V9',
  burst: 'M12 3l2 6 6-2-4 5 4 5-6-2-2 6-2-6-6 2 4-5-4-5 6 2Z',
  wide: 'M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6M12 6V2M12 22v-4M6 12H2M22 12h-4M10 4l2-2 2 2M10 20l2 2 2-2M4 10l-2 2 2 2M20 10l2 2-2 2',
  rapid: 'M4 5l7 7-7 7M12 5l7 7-7 7',
  heavy: 'M9 7a3 3 0 1 1 6 0M7 8h10l3 12H4Z',
  ember: 'M12 21a6 6 0 0 1-6-6c0-5 6-6 5-12 4 3 7 7 7 12a6 6 0 0 1-6 6ZM12 21c-3-2-2-5 0-7 2 2 3 5 0 7',
  frost: 'M12 2v20M3.500 7l17 10M20.500 7l-17 10M9 4l3 3 3-3M9 20l3-3 3 3',
  spark: 'M13 2 5 13h6l-1 9 9-12h-6Z',
  keen: 'M12 2l4 10-4 10-4-10ZM2 12h20',
  echo: 'M5 12h2M10 8a6 6 0 0 1 0 8M14 5a10 10 0 0 1 0 14M18 3a14 14 0 0 1 0 18',
  leech: 'M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11ZM9 14a3 3 0 0 0 3 3',
  corpse: 'M3 12h13M7 8v8M11 9v6M16 8c4 0 5 2 5 4s-1 4-5 4ZM18 12h.01M3 8v8',
  fuse: 'M4 18a3 3 0 1 0 6 0 3 3 0 0 0-6 0M9 16c3-2 1-6 5-8M17 3v3M21 7h-3M19.500 4.500l-2 2M14 3l1 2',
};

if (typeof module !== 'undefined') module.exports = { STONES, TAGS, COLORS, GLYPH, MAX_LV, isSkill, sockets, nextUnlock, resolve, compile, worksOn, suggest, describe };
