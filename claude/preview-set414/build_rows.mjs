// Set 414b: group 1 rows (word list, skills, foods) → rows.json for the review page. Reads the sample's data, never writes there.
import fs from 'node:fs';
import * as L from 'file:///D:/GitHub/automon-arena/src/game/labels.js';
import * as S from 'file:///D:/GitHub/automon-arena/src/core/stage.js';
import * as RR from 'file:///D:/GitHub/automon-arena/src/core/runrunes.js';
import * as N from './newtext.mjs';
import { shopSections, fieldWord } from './shop_rows.mjs'; // group 2
import { fightSections } from './fight_rows.mjs'; // group 3
import { menuSections, DYN, OFF4 } from './menu_rows.mjs'; // group 4
const G = 'D:/GitHub/automon-scratch/s339zzf/g/data/', OUT = 'D:/GitHub/automon-scratch/set414/';
const lab = JSON.parse(fs.readFileSync(G + 'labels.json', 'utf8'));
const chars = JSON.parse(fs.readFileSync(G + 'game.json', 'utf8')).derived.characters;
const names = Object.fromEntries(chars.map(c => [c.id, c.name]));
const fold = t => { const p = t.map(x => x.split(/(\d+(?:\.\d+)?)/)); return p[0].map((x, i) => new Set(p.map(a => a[i])).size === 1 ? x : p.map(a => a[i]).join('/')).join(''); };

// ---- word list ----
const W = (key, old, body, why, kind = 'เปลี่ยน') => ({ key: 'word/' + key, name: '', old, trig: '', body, kind, why });
const words = [
  W('game', 'run, รัน, เกม', 'เกม', 'เริ่มเกมใหม่ จบเกม เกมละ 1 ครั้ง'),
  W('round', 'แมตช์, ด่าน, รอบ', 'รอบ', 'ช่วงต่อสู้เรียกว่า "สู้" เช่น เมื่อเริ่มสู้'),
  W('gold', 'เงิน, ทอง', 'ทอง', 'ตอนนี้หน้าร้านเขียน "เงิน" แต่ปุ่มแลกหัวใจเขียน "ทอง"'),
  W('heal', 'ฮีล, ฟื้น, ฟื้น HP', 'ฟื้น HP', 'เขียนแบบเดียวทุกที่'),
  W('perhit', 'ไฟ/ฮิต, ช็อต/ฮิต, เกราะ/ฮิต, ฟื้น/ฮิต', 'ไฟต่อฮิต, ช็อตต่อฮิต, เกราะต่อฮิต, ฟื้น HP ต่อฮิต', 'ตอนนี้มีทั้ง "/ฮิต" และ "ต่อฮิต" ใช้แบบที่อ่านออกเสียงได้'),
  W('shock', 'ช็อต, สายฟ้า', 'ช็อต', 'สายฟ้าใช้เป็นชื่อเผ่าอย่างเดียว'),
  W('level', 'เลเวล, Lv', 'เลเวล', 'ใช้ Lv เฉพาะบนป้ายเล็ก'),
  W('give', 'ตัวที่ใส่, สวม, ใส่ให้', 'จัดให้ 1 ตัว', 'คำที่คุณเลือกไว้เมื่อ 10 ธ.ค. แต่ในเกมยังเขียน "ใส่" กับ "สวม"'),
  W('food', 'รูน, อาหาร', 'อาหาร', 'ยังมีอาหาร 2 อย่างที่เขียนว่า "รูน"'),
  W('foe', 'คู่แข่ง, ศัตรู', 'ศัตรู', 'เขียนแบบเดียวทุกที่'),
  W('startarmor', 'เกราะสะสม', 'เกราะตอนเริ่มสู้', 'ค่านี้คือเกราะที่ได้ทุกครั้งที่เริ่มสู้ คำเดิมอ่านแล้วไม่รู้ว่าได้ตอนไหน'),
  W('hitdmg', 'ดาเมจตีที่ทำ +15%', 'ตีแรงขึ้น 15%', 'สั้นกว่า และไม่ปนกับพลังโจมตีซึ่งเป็นอีกค่า'),
  W('cd', 'คูลดาวน์ −10%, คูลดาวน์ช้าลง +5%', 'คูลดาวน์ลดลง 10%, คูลดาวน์ช้าลง 5%', 'บอกเป็นคำ คนเล่นไม่ต้องแปลเครื่องหมาย'),
  W('sec', 'วิ, วินาที', 'วินาที', 'ในประโยคเขียนเต็ม ตัวเลขบนการ์ดไม่ต้องมีหน่วย'),
  W('press', 'แตะ, กด', 'กด', 'เกมนี้เล่นบนคอม'),
  W('keep', 'ดาเมจ, HP, คูลดาวน์, มัลติฮิต, มึนงง, ล้ม, ชุบ, เลน, แถว', 'ใช้คำเดิมทั้งหมด', 'คนเล่นเกมรู้จักคำพวกนี้แล้ว', 'คงไว้'),
];

// ---- skills ----
const WHY = { // rows whose reason is more than "one sentence now"
  'HL-4/0': 'บอกว่าเกราะนี้ได้ตอนเริ่มสู้ และทั้งทีมคือทุกตัวที่เผ่าเดียวกัน',
  'HL-7/0': 'ตัด "ติดตัว" เพราะ "ทุกครั้งที่ได้เกราะ" บอกอยู่แล้วว่าทำงานตลอด',
  'PL-2/0': 'ตัด "เป้าหมาย" ที่ซ้ำสองครั้ง',
  'PL-5/0': '"ไฟทั้งหมด" แทน "รวมกัน" ที่ห้อยท้าย',
  'PL-7/0': 'เอาข้อความในวงเล็บมาอยู่ในประโยค',
  'SF-4/0': 'เงื่อนไขต้องอยู่บนสนามย้ายจากวงเล็บท้ายมาไว้ข้างหน้า',
  'SF-6/0': 'ตัด "ตัวเอง"',
  'SF-7/0': 'เพิ่มคำเชื่อมให้อ่านเป็นประโยค',
  'SF-8/0': 'เพิ่มคำเชื่อมให้อ่านเป็นประโยค',
  'WY-2/0': 'บอกว่าตัวนี้เป็นคนทำดาเมจ',
  'WY-3/0': 'เหมือนเดิมแต่เป็นประโยค ที่เลเวล 1 เกมขึ้น +0 เพราะค่าเลเวล 1 เป็น 0',
  'WY-4/0': 'บอกว่าตัวนี้เป็นคนทำดาเมจ',
  'WY-7/0': 'บอกชื่อตัวที่ไม่ได้ผล ใช้ "แต่" เพราะครึ่งหลังเป็นข้อเสีย',
  'PT-4/0': '"ของแต่ละตัว" แทน "ของตัวที่ได้รับ"',
  'PT-5/0': 'ใช้ "และ" แทนเครื่องหมาย /',
  'PT-6/0': 'บอกชื่อตัวที่ไม่ถูกสุ่ม ตัด Lv1–2 เพราะการ์ดขึ้นเฉพาะสกิลของเลเวลนั้นอยู่แล้ว',
  'PT-6/1': 'บอกชื่อตัวที่ไม่ถูกสุ่ม ตัด Lv3 เพราะการ์ดขึ้นเฉพาะสกิลของเลเวลนั้นอยู่แล้ว',
  'PT-8/0': 'รวมสองผลเป็นประโยคเดียว ยังยาวที่สุดในเกม',
  'WN-5/0': 'ย้าย "สุ่ม" มาไว้หน้า ตัด Lv1–2 เพราะการ์ดขึ้นเฉพาะสกิลของเลเวลนั้นอยู่แล้ว',
  'WN-5/1': 'ย้าย "สุ่ม" มาไว้หน้า ตัด Lv3 เพราะการ์ดขึ้นเฉพาะสกิลของเลเวลนั้นอยู่แล้ว',
  'WN-6/0': '"ของแต่ละตัว" แทน "ของตัวที่ได้รับ"',
  'WN-7/0': 'บอกว่าตัวนี้เป็นคนลด',
  'WN-8/1': 'ตัด "ดูดเลือด" ในวงเล็บ เพราะประโยคบอกครบแล้ว',
};
function whySkill(c, i, g, old, nw) {
  const k = `${c.id}/${i}`; if (WHY[k]) return WHY[k];
  const s = g[0], a = [];
  if (s.do === 'burn' || s.do === 'shock') a.push('บอกว่าตัวนี้ทำให้ศัตรูติด');
  if (s.skipSameId) a.push('บอกชื่อตัวที่ไม่ได้ แทน "ตัวชนิดเดียวกัน"');
  if (/→ ตัวเอง/.test(old) && !/ตัวเอง/.test(nw)) a.push('ตัด "ตัวเอง"');
  if (/\/ฮิต/.test(old)) a.push(/เกราะ\/ฮิต/.test(old) ? '"เกราะต่อฮิต" แทน "เกราะ/ฮิต"' : '"ฟื้น HP ต่อฮิต" แทน "ฟื้น/ฮิต"');
  if (/คูลดาวน์ −/.test(old)) a.push('"ลดลง" แทนเครื่องหมายลบ');
  return a.length ? a.join(' และ ') : 'เอาลูกศรออก ต่อเป็นประโยคเดียว';
}
const byTribe = new Map();
for (const c of chars) {
  L.skillGroups(c.skills || []).forEach((g, i) => {
    const o = lab.skills[c.id][i], old = fold((o.lv || [1, 2, 3]).map(l => o.text[l - 1])), n = N.groupNew(g, c.name, names);
    if (!byTribe.has(c.tribe)) byTribe.set(c.tribe, []);
    byTribe.get(c.tribe).push({ key: `skill/${c.id}/${i}`, id: c.id, name: c.name, old, trig: n.trig, body: n.body, kind: 'เปลี่ยน',
      why: whySkill(c, i, g, old, n.body) + (o.lv ? `` : ''), lv: o.lv ? `สกิลของเลเวล ${o.lv.join(' และ ')}` : '' });
  });
}

// ---- foods ----
const FWHY = {
  gold: '"ทอง" แทน "เงิน" และ "รอบ" แทน "แมตช์"', shopSlots: 'บอกว่าช่องที่เพิ่มคือตัวให้เลือกซื้อ', freeRoll: '"รอบละ" แทน "/แมตช์"',
  heartTrade: 'ข้อความเดิมเขียน "รูน" เงื่อนไขทั้งสามยังอยู่ครบ', lure: '"3 เท่า" แทน "×3"', fastMerge: 'เดิมอ่านแล้วไม่รู้ว่าใครใช้ 2 ตัว',
  lifesteal: 'ตัด "ดูดเลือด" ใช้ประโยคเดียวกับสกิลของอสูรอมตะ', eCd: 'ตัดเครื่องหมายบวกที่ซ้ำกับ "ช้าลง"', eMaxHp: 'ใช้ประโยคเดียวกับสกิลของทัณฑ์อสูร',
  addTribe: '"นับเป็น" แทน "ได้เพิ่ม" เพราะยังเป็นเผ่าเดิมด้วย', flag: 'ตัดเครื่องหมายบวกที่ซ้ำกับ "เพิ่ม"', bossDmg: '"แรงขึ้น" แทนเครื่องหมายบวก',
  lastStand: '"ตีแรงขึ้น" แทน "ดาเมจตีที่ทำ" และเชื่อมสองผลเป็นประโยค', growth: 'บอกว่าเพิ่มทุกครั้งที่ชนะติดกัน', glass: 'ใช้ "แต่" เพราะครึ่งหลังเป็นข้อเสีย', fortress: 'ใช้ "แต่" เพราะครึ่งหลังเป็นข้อเสีย',
  revive: 'รอบละ 1 ครั้งอยู่ในประโยค ไม่ใช้วงเล็บ', avoidDeath: 'บอกผลที่เกิดกับตัวนี้ แทนคำอธิบายระบบ', taunt: 'ใช้ "และ" แทนจุดคั่น บอกว่าเกราะได้ตอนเริ่มสู้',
  link: 'บอกว่าคู่ช่วยรับแทน', buddy: '"เป้าหมาย" แทน "เป้า"', permUp: '"เพิ่มขึ้น" แทนเครื่องหมายบวก', shadow: 'เกมละ 1 ครั้งอยู่ในประโยค "เลเวล" แทน "Lv"',
  scout: 'ข้อความเดิมเขียน "รูน" สองที่ "กด" แทน "แตะ"', regen: '"วินาที" แทน "วิ" และบอกว่าคิดจาก HP ของแต่ละตัว', freeze: 'บอกเวลาของบอสเป็นวินาที แทนให้คนเล่นคิด 50% เอง',
  hitDmg: '"ตีแรงขึ้น" แทน "ดาเมจตีที่ทำ +"', armor: 'บอกว่าเกราะได้ตอนเริ่มสู้', cd: '"ลดลง" แทนเครื่องหมายลบ', armorHit: '"เกราะต่อฮิต" แทน "เกราะ/ฮิต"', healHit: '"ฟื้น HP ต่อฮิต" แทน "ฟื้น/ฮิต"',
  armorAmp: '"มากขึ้น" แทนเครื่องหมายบวก', burnAmp: '"มากขึ้น" แทนเครื่องหมายบวก', shockAmp: '"แรงขึ้น" แทนเครื่องหมายบวก',
  interest: '"ทอง" แทน "เงิน"', allyDownDmg: '"ตีแรงขึ้น" แทน "ดาเมจตีที่ทำ +"', armorShare: 'ย้าย "สุ่ม" มาไว้หน้า', hpToArmorHit: 'เขียนเป็นเหตุแล้วผล', regenLow: '"วินาที" แทน "วิ"',
  healAmp: '"มากขึ้น" แทนเครื่องหมายบวก', eBurn: 'บอกว่าติดตั้งแต่เริ่มสู้', eShock: 'บอกว่าติดตั้งแต่เริ่มสู้', eDmgTaken: '"โดนตีแรงขึ้น" แทน "ดาเมจตีที่โดน +"', eHealCut: '"น้อยลง" แทนเครื่องหมายลบ', eArmorCut: '"น้อยลง" แทนเครื่องหมายลบ',
};
const foodRow = (r, key, old) => { return { key, id: r.id, name: r.name, old, trig: '', body: N.foodNew(r), kind: 'เปลี่ยน', why: FWHY[r.eff] || 'เอาเครื่องหมาย : ออก ต่อเป็นประโยค' }; };
const GR = [
  ['money', 'อาหาร: ทองกับร้าน', new Set(['gold', 'interest', 'shopSlots', 'freeRoll', 'heartTrade', 'lure', 'fastMerge', 'shadow', 'scout'])],
  ['tribe', 'อาหาร: เผ่า', null], ['stat', 'อาหาร: เพิ่มค่าพลัง', null], ['special', 'อาหาร: ผลพิเศษ', null],
];
const fb = { money: [], tribe: [], stat: [], special: [] };
const all = RR.rnAll();
for (const r of all) {
  const g = GR[0][2].has(r.eff) ? 'money' : r.eff === 'addTribe' || r.eff === 'flag' || r.scope === 'tribe' ? 'tribe' : N.STAT[r.eff] && r.eff !== 'lifesteal' ? 'stat' : 'special';
  fb[g].push(foodRow(r, 'food/' + r.id, lab.runeDesc[r.id]));
}
for (const rows of Object.values(fb)) for (const r of rows) {
  const tw = rows.find(x => x !== r && x.body === r.body && x.trig === r.trig);
  if (tw) r.why += ` ผลเหมือน ${tw.id} ${tw.name} ทุกอย่าง`;
}
const used = new Set(all.map(r => r.eff)), spare = [];
for (const eff of [...Object.keys(N.SPECIAL), ...Object.keys(N.STAT)]) if (!used.has(eff)) {
  const r = S.customDefault('C0', eff);
  spare.push({ ...foodRow(r, 'fx/' + eff, S.runeText(r)), id: '', name: '' });
}
const sections = [
  ...menuSections,
  ...fightSections,
  ...shopSections,
  { id: 'words', title: 'คำที่ใช้ทั้งเกม', intro: 'ดูกลุ่มนี้ก่อน ถ้าแก้คำตรงนี้ ข้อความอื่นที่ใช้คำเดียวกันจะเปลี่ยนตาม', rows: [...words, fieldWord] },
  ...[...byTribe].map(([t, rows], i) => ({ id: 'skill' + i, title: `สกิล: เผ่า${t}`, intro: '', rows })),
  ...GR.map(([id, title]) => ({ id: 'food-' + id, title, intro: '', rows: fb[id] })),
  { id: 'spare', title: 'อาหาร: ผลที่ยังไม่มีใครใช้', intro: 'ตอนนี้ยังไม่มีอาหารอย่างไหนใช้ผลเหล่านี้ จะเห็นก็ต่อเมื่อคุณเลือกในห้องบาลานซ์ ตัวเลขเป็นค่าเริ่มต้น', rows: spare },
];
fs.writeFileSync(OUT + 'rows.json', JSON.stringify({ group: 4, title: 'ข้อความในเกม', sections }, null, 1));
const flat = sections.flatMap(s => s.rows), dup = flat.length - new Set(flat.map(r => r.key)).size;
console.log(sections.map(s => `${s.title} ${s.rows.length}`).join(' | '), '| total', flat.length, 'dup keys', dup);
console.log('symbols left in new text:', flat.filter(r => /[→·:!]|บอร์ด|สวม|\/ฮิต|แมตช์|รูน|เงิน|ฮีล|Lv/.test(r.trig + r.body)).map(r => r.key));
console.log('avg length', Math.round(flat.filter(r => !r.key.startsWith('word')).reduce((a, r) => a + r.old.length, 0) / flat.length), '>', Math.round(flat.filter(r => !r.key.startsWith('word')).reduce((a, r) => a + (r.trig + ' ' + r.body).trim().length, 0) / flat.length));
for (const r of spare) console.log(r.key, '|', r.old, '|', (r.trig + ' ' + r.body).trim());

// every key of ui_th.json stands in a row (or in the lists of keys built from parts / switched off)
const TH_ALL = Object.keys(JSON.parse(fs.readFileSync(G + 'ui_th.json', 'utf8'))), inRow = new Set([...DYN, ...OFF4]);
for (const r of flat) { if (r.key.startsWith('ui/')) inRow.add(r.key.slice(3)); for (const k of (r.src || '').replace('ui_th.json', '').split(/[\s,]+/)) inRow.add(k); }
console.log('ui keys without a row:', TH_ALL.filter(k => !inRow.has(k)), 'of', TH_ALL.length);
