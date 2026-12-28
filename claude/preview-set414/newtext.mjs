// Set 414b prototype: the NEW wording rules for skill sentences + food texts (owner pick D1 = the game keeps building them).
// Later port: src/game/labels.js (skills) + src/core/stage.js (foods) + detail_panel.gd _skill_bb. Nothing here touches the game.
// A sentence = { trig, body } so the panel can colour the trigger without looking for an arrow.

const ROW = { front: 'แถวหน้า', mid: 'แถวกลาง', back: 'แถวหลัง', any: 'ทุกแถว' };
const LANE = { same: 'ในเลนเดียวกัน', other: 'ในอีกเลน', both: 'ทั้ง 2 เลน' };

export const TRIG = {
  passive: '', matchStart: 'เมื่อเริ่มสู้', set: 'เมื่อโจมตี', hit: 'เมื่อตีโดน', hitTaken: 'เมื่อโดนตี', selfDown: 'เมื่อล้ม',
  allyDown: 'เมื่อเพื่อนล้ม', kill: 'เมื่อทำศัตรูล้ม', merge: 'เมื่อรวมร่าง', matchWin: 'เมื่อชนะ',
  shopStart: 'เมื่อเริ่มรอบใหม่ ถ้าอยู่บนบอร์ด',
};
const FOE = {
  target: 'เป้าหมาย', attacker: 'ผู้ตี', enemyFront: 'ศัตรูตัวหน้าสุดในเลนเดียวกัน', enemyMidRow: 'ศัตรูแถวกลางในเลนเดียวกัน',
  enemyBackRow: 'ศัตรูแถวหลังในเลนเดียวกัน', enemyLane: 'ศัตรูทุกตัวในเลนเดียวกัน', enemyFrontRow: 'ศัตรูแถวหน้าทั้ง 2 เลน',
  allEnemies: 'ศัตรูทุกตัว',
};
// who gets it: '' = the unit itself (never named)
function who(s, name) {
  const T = s.sameTribe ? 'เผ่าเดียวกัน' : '', ex = s.skipSameId ? ` ยกเว้น${name} ` : '';
  if (s.to === 'self') return '';
  if (FOE[s.to]) return FOE[s.to];
  const t = {
    frontAlly: `เพื่อน${T}ข้างหน้า`, backAlly: `เพื่อน${T}ข้างหลัง`, frontBackAlly: `เพื่อน${T}ข้างหน้าและข้างหลัง`,
    allyRandom: `เพื่อน${T}สุ่ม 1 ตัว`, allyRandom2: `เพื่อน${T}สุ่ม 2 ตัว`, tribeAllies: 'เพื่อนเผ่าเดียวกันทุกตัว',
    allAllies: s.sameTribe ? (s.skipSameId ? 'เพื่อนเผ่าเดียวกันทุกตัว' : 'ทุกตัวเผ่าเดียวกันในทีม') : 'ทั้งทีม',
    nextTribeBuy: 'ตัวเผ่าเดียวกันตัวถัดไปที่ซื้อ จะ',
    allyAt: s.at ? `เพื่อน${T}${ROW[s.at.row]}${LANE[s.at.lane]}` : '',
  }[s.to];
  if (!t) throw new Error('no words for target ' + s.to);
  return t + ex;
}
function ofText(s) {
  const k = `${s.of.stat}/${s.of.who}`;
  const t = {
    'armor/self': 'เกราะที่มี', 'healHit/self': 'ฟื้น HP ต่อฮิตที่มี', 'shock/each': 'ช็อตที่ติดอยู่', 'shock/ctx': 'ช็อตที่ติดผู้ตี',
    'burn/laneEnemies': 'ไฟทั้งหมดบนศัตรูในเลนเดียวกัน', 'maxHp/each': s.to === 'self' ? 'HP สูงสุด' : 'HP สูงสุดของแต่ละตัว',
  }[k];
  if (!t) throw new Error('no words for source ' + k);
  return t;
}
// V = the value as written ("1/2/4" or "3")
function effect(s, V, w, names, name) {
  const get = `${w}ได้`;
  switch (s.do) {
    case 'armorHitUp': return `${get}เกราะต่อฮิต +${V}`;
    case 'burnHitUp': return `${get}ไฟต่อฮิต +${V}`;
    case 'permBurn': return `${get}ไฟต่อฮิต +${V} ถาวร`;
    case 'shockHitUp': return `${get}ช็อตต่อฮิต +${V}`;
    case 'permShock': return `${get}ช็อตต่อฮิต +${V} ถาวร`;
    case 'multiUp': return `${get}มัลติฮิต +${V}`;
    case 'permMulti': return `${get}มัลติฮิต +${V} ถาวร`;
    case 'healHitUp': return `${w} ฟื้น HP ต่อฮิต +${V}`;
    case 'permArmor': return `${get}เกราะตอนเริ่มสู้ +${V} ถาวร`;
    case 'atkUp': return `${get}พลังโจมตี +${V}`;
    case 'atkPct': return `${get}พลังโจมตี +${V}%`;
    case 'hpPct': return `${get} HP สูงสุด +${V}%`;
    case 'perm_hpPct': return `${get} HP สูงสุด +${V}% ถาวร`;
    case 'atkOf': return `${get}พลังโจมตีเพิ่ม ${V}% ของ${ofText(s)}`;
    case 'armorOf': return `${get}เกราะ ${V}% ของ${ofText(s)}`;
    case 'burn': return `ทำให้${w}ติดไฟ ${V}`;
    case 'shock': return `ทำให้${w}ติดช็อต ${V}`;
    case 'burnOf': return `ทำให้${w}ติดไฟ ${V}% ของ${ofText(s)}`;
    case 'dmg': return `ทำดาเมจ${s.when === 'hit' || s.when === 'set' ? 'เพิ่ม' : ''} ${V} ใส่${w}`;
    case 'heal': return `${w}ฟื้น HP ${V}`;
    case 'healOf': return `${w}ฟื้น HP ${V}% ของ ${ofText(s)}`;
    case 'lifesteal': return `ฟื้น HP ${V}% ของดาเมจที่ทำ รวมดาเมจจากช็อต`;
    case 'cdPct': return `${w} คูลดาวน์ลดลง ${V}%`;
    case 'cdSlowPct': return `คูลดาวน์ของตัวเองช้าลง ${V}%`;
    case 'cleansePct': return `ล้างไฟและช็อตของ${w}ออก ${V}%`;
    case 'maxHpCut': return `ลด HP สูงสุดของ${w}ลง ${V}%`;
    case 'reflectOf': return `สะท้อนดาเมจใส่${w} ${V}% ของ${ofText(s)}`;
    case 'stealShock': return `ดูดช็อต ${V}% จาก${w} มาเพิ่มช็อตต่อฮิตของตัวเอง`;
    case 'shareArmor': return `ทุกครั้งที่ได้เกราะ ${w}ได้เกราะด้วย ${V}% ของที่ได้`;
    case 'selfKo': return 'ล้มทันที';
    case 'splitAll': return 'ตีศัตรูทุกตัวพร้อมกัน โดยแบ่งดาเมจเท่ากัน';
    case 'summon': return `เรียก${names[s.summon]}เลเวลเดียวกันมาแทนในช่องเดิม`;
    case 'reviveDowned': return `สุ่มชุบเพื่อน${s.sameTribe ? 'เผ่าเดียวกัน' : ''}ที่ล้ม ${V} ตัว ให้กลับมาด้วย HP 20%`;
    case 'allyStrike': return `สุ่มเพื่อน${s.sameTribe ? 'เผ่าเดียวกัน' : ''} ${s.to === 'allyRandom2' ? 2 : 1} ตัว${s.skipSameId ? ` ยกเว้น${name}` : ''} ให้ตีเป้าหมายเดียวกันอีก ${V} ฮิต`;
  }
  throw new Error('no words for effect ' + s.do);
}
const clean = t => t.replace(/ {2,}/g, ' ').trim();
// values of the levels this skill works at, folded: [1,2,4] → "1/2/4", all the same → "3"
export function foldV(s, lvs) {
  const v = (lvs || [1, 2, 3]).map(l => s.v[l - 1]);
  return new Set(v).size === 1 ? String(v[0]) : v.join('/');
}
export function skillNew(s, name, names) {
  const perm = s.perm ? ' ถาวร' : '';
  return { trig: TRIG[s.when], body: clean(effect(s, foldV(s, s.lv), who(s, name), names, name) + perm) };
}
// several skills with the same trigger on one card (labels.js skillGroups)
export function groupNew(g, name, names) {
  const p = g.map(s => skillNew(s, name, names));
  if (g.length === 1) return p[0];
  const heal = g.filter(s => s.do === 'healHitUp');
  if (heal.length === 2 && heal[0].to === 'self' && heal[0].v.join() === heal[1].v.join()) { // the unit + a friend get the same thing
    const rest = g.filter(s => s.do !== 'healHitUp').map(s => skillNew(s, name, names).body);
    return { trig: p[0].trig, body: clean(`ตัวเองและเพื่อนเผ่าเดียวกัน 1 ตัวแบบสุ่ม ฟื้น HP ต่อฮิต +${foldV(heal[1])} แล้วตัวเอง${rest.join(' และ')}`) };
  }
  const bad = g.findIndex(s => s.do === 'cdSlowPct');
  return { trig: p[0].trig, body: clean(p.map((x, i) => (i && i === bad ? 'แต่' : i ? 'และ' : '') + x.body).join(' ')) };
}

// ---- foods ----
const WHO = { one: 'จัดให้ 1 ตัว ', team: 'ทั้งทีม', enemy: 'ศัตรูทุกตัว', front: 'แถวหน้า', mid: 'แถวกลาง', back: 'แถวหลัง', laneTop: 'เลนบน', laneBottom: 'เลนล่าง' };
export const STAT = {
  atk: '{w}ได้พลังโจมตี +{v}', hp: '{w}ได้ HP สูงสุด +{v}', armor: '{w}เริ่มสู้พร้อมเกราะ {v}', armorHit: '{w}ได้เกราะต่อฮิต +{v}', cd: '{w} คูลดาวน์ลดลง {v}',
  burn: '{w}ได้ไฟต่อฮิต +{v}', shock: '{w}ได้ช็อตต่อฮิต +{v}', multi: '{w}ได้มัลติฮิต +{v}', healHit: '{w} ฟื้น HP ต่อฮิต +{v}', hitDmg: '{w}ตีแรงขึ้น {v}',
  burnAmp: '{w}ทำให้ติดไฟมากขึ้น {v}', shockAmp: '{w}ทำดาเมจช็อตแรงขึ้น {v}', armorAmp: '{w}ได้เกราะมากขึ้น {v}', healAmp: '{w}ฟื้น HP ได้มากขึ้น {v}',
  eCd: '{w} คูลดาวน์ช้าลง {v}', eMaxHp: 'ลด HP สูงสุดของ{w}ลง {v}', eBurn: '{w}เริ่มสู้โดยติดไฟ {v}', eShock: '{w}เริ่มสู้โดยติดช็อต {v}', eDmgTaken: '{w}โดนตีแรงขึ้น {v}',
  eHealCut: '{w}ฟื้น HP ได้น้อยลง {v}', eArmorCut: '{w}ได้เกราะน้อยลง {v}', lifesteal: '{w}เมื่อตีโดน ฟื้น HP {v} ของดาเมจที่ทำ รวมดาเมจจากช็อต',
};
export const SPECIAL = {
  gold: 'ได้ {gold} ทองหลังจบแต่ละรอบ',
  interest: 'หลังจบแต่ละรอบ ทองที่เหลือทุก {per} ทองได้เพิ่มอีก {gold} ทอง สูงสุด {cap} ทอง',
  shopSlots: 'ร้านมีตัวให้เลือกเพิ่ม {slots} ช่อง',
  freeRoll: 'สุ่มร้านใหม่ฟรีรอบละ {free} ครั้ง',
  heartTrade: 'แลกหัวใจ 1 ดวงเป็น {gold} ทอง แต่ละอันใช้ได้ครั้งเดียว รอบละไม่เกิน 1 ครั้ง ต้องมีหัวใจอย่างน้อย {minHearts} ดวง',
  lure: '{w}ตัวนั้นออกในร้านบ่อยขึ้น {mult} เท่า',
  fastMerge: '{w}ตัวนั้นใช้แค่ {need} ตัวก็รวมร่างได้',
  shadow: '{w}เมื่อขาย ได้ตัวเดิมเลเวล 1 คืนที่ม้านั่ง เกมละ {times} ครั้ง',
  addTribe: '{w}นับเป็นเผ่า{gain}ด้วย',
  flag: 'เผ่าที่เลือกนับเพิ่ม {count} ตัว',
  allyDownDmg: 'เมื่อเพื่อนล้ม {w}ตีแรงขึ้น {pct}%',
  bossDmg: '{w}ทำดาเมจใส่บอสแรงขึ้น {dmgPct}%',
  lastStand: '{w}เมื่อเหลือรอดตัวเดียว ตีแรงขึ้น {dmgPct}% และคูลดาวน์ลดลง {cdPct}%',
  growth: '{w}ตีแรงขึ้น {stepPct}% ทุกครั้งที่ชนะติดกัน สูงสุด {maxPct}%',
  glass: '{w}ตีแรงขึ้น {dmgPct}% แต่ HP สูงสุดลดลง {hpPct}%',
  buddy: '{w}เมื่อตีโดน คู่ที่เลือกตีเป้าหมายเดียวกันอีก 1 ฮิต แรง {pct}%',
  fortress: '{w}ได้ HP สูงสุด +{hpPct}% แต่พลังโจมตีลดลง {atkPct}%',
  taunt: '{w}เริ่มสู้พร้อมเกราะ {armorPct}% ของ HP สูงสุด และศัตรูต้องตีตัวนี้ก่อน',
  revive: '{w}เมื่อล้ม ลุกกลับมาด้วย HP {hpPct}% รอบละ {times} ครั้ง',
  avoidDeath: '{w}ไม่โดนฮิตที่จะทำให้ล้ม รอบละ {times} ครั้ง',
  freeze: 'เมื่อเริ่มสู้ ศัตรูทุกตัวมึนงง {sec} วินาที บอสมึนงง {bossSec} วินาที',
  regenLow: 'ทุก {sec} วินาที เพื่อนที่ HP น้อยสุดฟื้น HP {pct}% ของ HP สูงสุด',
  regen: 'ทุก {sec} วินาที {w}ฟื้น HP {pct}% ของ HP สูงสุดของแต่ละตัว',
  armorShare: '{w} เมื่อได้เกราะ สุ่มเพื่อนเผ่าเดียวกัน {count} ตัวให้ได้เกราะด้วย {pct}% ของที่ได้',
  hpToArmorHit: '{w} HP สูงสุดลดลง {hpPct}% แล้วได้เกราะต่อฮิตเพิ่มเท่ากับ {rate}% ของ HP ที่ลด',
  link: '{w}เมื่อโดนดาเมจ คู่ที่เลือกช่วยรับแทน {pct}%',
  permUp: '{w}ค่าถาวรที่ได้รับเพิ่มขึ้น {permPct}%',
  scout: 'ก่อนสู้ กดอาหารนี้เพื่อดูทีมศัตรู ทั้งตำแหน่ง เลเวล และอาหาร',
};
export function foodWho(r) { return r.scope === 'tribe' ? `เผ่า${r.tribe}` : WHO[r.scope]; }
export { clean };
export function foodNew(r) {
  const w = foodWho(r);
  if (STAT[r.eff]) {
    let v = r.mode === 'flat' && r.eff === 'cd' ? `${r.v / 1000} วินาที` : `${r.v}${r.mode === 'pct' ? '%' : ''}`;
    if (r.eff === 'armor' && r.mode === 'pct') v += ' ของ HP สูงสุด';
    return clean(STAT[r.eff].replace('{w}', w).replace('{v}', v));
  }
  const t = SPECIAL[r.eff];
  if (!t) throw new Error('no words for food effect ' + r.eff);
  return clean(t.replace(/\{(\w+)\}/g, (_, q) => (q === 'w' ? w : q === 'bossSec' ? String(r.sec * r.bossPct / 100) : String(r[q]))));
}
