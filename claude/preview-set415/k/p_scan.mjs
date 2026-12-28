// 415p: every creature's skill at form 1 to 3, every boss, every food (rune): which events a skill causes in the real battle core.
// usage: node p_scan.mjs <fights per creature and form> <out.json>
// The core only LOGS more with detail; the results are the same. "who caused it" = d.si / r / from of the detail log.
import { writeFileSync } from 'node:fs';
const C = 'file:///D:/GitHub/automon-arena/src/core/';
const { buildCharacterList } = await import(C + 'characters.js');
const { buildTeam, makeCharMap } = await import(C + 'team.js');
const { simulate } = await import(C + 'battle.js');
const { makeRng } = await import(C + 'rng.js');
const { RUN_STAGE, runBossTeam, runBossOpts } = await import(C + 'runboss.js');
const { equipRunes } = await import(C + 'runes.js');
const { rnAll } = await import(C + 'runrunes.js');
const N = +process.argv[2] || 6;
const chars = buildCharacterList(), cm = makeCharMap(chars), ids = chars.map(c => c.id);
const rng = makeRng(415);
const R = n => Math.floor((typeof rng === 'function' ? rng() : rng.next()) * n);
const slots = [[0, 0], [0, 1], [1, 0], [1, 1], [2, 0], [2, 1]];
function team(must, lv, tribe) { // the creature in question + 5 others, half of them of its tribe
  const ok = c => c.tribe === tribe && c.id !== must;
  const mates = chars.filter(ok).map(c => c.id), out = must ? [must] : [];
  while (out.length < 6) out.push(R(2) && mates.length ? mates[R(mates.length)] : ids[R(ids.length)]);
  const s = slots.slice().sort(() => R(3) - 1);
  return out.map((id, i) => ({ id, level: i === 0 && must ? lv : 1 + R(3), row: s[i][0], lane: s[i][1] }));
}
const T = {}; // source -> kind -> [count, example]
const add = (src, kind, ex) => { const o = (T[src] ??= {}); (o[kind] ??= [0, ex])[0]++; };
function read(res, tag, want) { // want = only this creature's skills (id, level) on side 0
  const u = {}; for (const e of res.events) { if (e.k === 'start') for (const x of e.units) u[x.uid] = x; if (e.k === 'summon') u[e.unit.uid ?? e.who] = e.unit; }
  for (let i = 0; i < res.events.length; i++) {
    const e = res.events[i];
    if (['start', 'end', 'stat', 'cdl', 'set', 'burnLeft', 'proc'].includes(e.k)) continue;
    const by = e.from ?? null, who = by !== null ? u[by] : null;
    const kind = e.k + (e.k === 'dmg' ? ':' + e.why : e.k === 'buff' || e.k === 'cleanse' ? ':' + e.what : '') + (by === null ? ' (from nobody)' : '');
    const src = e.r ? 'rule ' + e.r : !who ? '-' : who.boss ? 'boss ' + who.id : e.d?.src === 'tribe' ? 'tribe' : `${who.id} L${who.level}`;
    if (want && who && !who.boss && !(who.id === want[0] && who.level === want[1])) continue;
    // where it lands: on one its own attack hit in this beat / on another / without an attack of its own
    let where = '';
    if (['burn', 'shock', 'dmg'].includes(e.k) && !['hit', 'burn'].includes(e.why) && by !== null) {
      const same = []; for (let j = i; j >= 0 && res.events[j].t === e.t; j--) same.push(res.events[j]); for (let j = i + 1; j < res.events.length && res.events[j].t === e.t; j++) same.push(res.events[j]);
      const set = same.some(x => x.k === 'set' && x.who === by && x.target != null), hit = same.some(x => x.k === 'dmg' && x.why === 'hit' && x.from === by && x.to === e.to);
      const dead = same.some(x => x.k === 'down' && x.who === by);
      where = hit ? ' @hit' : set ? ' @not hit' : dead ? ' @falls' : ' @reaction';
    }
    add(`${tag}${src}`, kind + where, { t: e.t });
  }
}
let fights = 0;
const opt = { detail: true, live: true };
for (const id of ids) for (const lv of [1, 2, 3]) for (let k = 0; k < N; k++) {
  const a = buildTeam(team(id, lv, cm[id].tribe), cm), b = buildTeam(team(null, 0, null), cm);
  read(simulate(a, b, { ...opt, seed: 1000 + fights++ }), '', [id, lv]);
}
for (const b of RUN_STAGE.bosses) for (let k = 0; k < N * 4; k++) {
  const a = buildTeam(team(ids[R(ids.length)], 3, 'x').map(x => ({ ...x, level: 3 })), cm);
  for (const x of a) { x.maxHp *= 3; x.atk = Math.ceil(x.atk * (k % 2 ? 6 : 2)); } // so that every phase is seen
  read(simulate(a, runBossTeam(b, 1 + (k % 3)), { ...opt, seed: 9000 + fights++, ...runBossOpts(b) }), b.id + ' | ', null);
}
for (const r of rnAll()) for (let k = 0; k < N; k++) {
  const base = buildTeam(team(null, 0, null), cm), s = base[R(6)];
  const partner = base.find(x => x !== s && x.row !== s.row) || base[1];
  const e = equipRunes(base, [{ r, n: 1, slot: [s.row, s.lane], slot2: [partner.row, partner.lane], partner: [partner.row, partner.lane] }], { winStreak: 2 });
  read(simulate(e.units, buildTeam(team(null, 0, null), cm), { ...opt, seed: 20000 + fights++, tribeExtra: e.tribeExtra }), 'food ' + r.id + ' ' + r.eff + ' | ', null);
}
writeFileSync(process.argv[3], JSON.stringify(T, null, 1));
console.log(fights, 'fights', Object.keys(T).length, 'sources');
