// which events happen at t=0, by source (tribe / food / skill / boss), and in which order
const C = 'file:///D:/GitHub/automon-arena/src/core/';
const { buildCharacterList } = await import(C + 'characters.js');
const { buildTeam, makeCharMap } = await import(C + 'team.js');
const { simulate } = await import(C + 'battle.js');
const { RUN_STAGE, runBossTeam, runBossOpts } = await import(C + 'runboss.js');
const { equipRunes } = await import(C + 'runes.js');
const { rnAll } = await import(C + 'runrunes.js');
const chars = buildCharacterList(), cm = makeCharMap(chars), ids = chars.map(c => c.id);
const S = [[0, 0], [0, 1], [1, 0], [1, 1], [2, 0], [2, 1]];
const team = (l, lv = 3) => buildTeam(l.map((id, i) => ({ id, level: lv, row: S[i][0], lane: S[i][1] })), cm);
const plain = ['PT-1', 'WY-1', 'SF-1', 'PL-1', 'WN-1', 'HL-1'];
const src = e => e.r ? 'boss ' + e.r : e.d?.src === 'rune' ? 'FOOD' : e.d?.src === 'tribe' || e.why === 'tribe' ? 'TRIBE' : e.d ? 'SKILL' : (e.from == null ? 'none' : 'from');
const skip = ['start', 'stat', 'cdl', 'proc', 'end', 'set'];
const show = (tag, res) => {
  const o = [];
  for (const e of res.events) if (e.t === 0 && !skip.includes(e.k)) { const s = `${src(e)} ${e.k}${e.what ? ':' + e.what : ''}${e.why ? '/' + e.why : ''}`; if (o.at(-1)?.[0] === s) o.at(-1)[1]++; else o.push([s, 1]); }
  if (o.length) console.log(tag.padEnd(26), o.map(x => x[0] + ' x' + x[1]).join(' > '));
};
for (const r of rnAll()) {
  const e = equipRunes(team(plain), [{ r, n: 1, slot: [0, 0], slot2: [1, 0], partner: [1, 0] }], { winStreak: 2 });
  show(`food ${r.id} ${r.eff}`, simulate(e.units, team(plain), { detail: true, live: true, seed: 5, tribeExtra: e.tribeExtra }));
}
for (const id of ids) show('char ' + id, simulate(team([id, ...plain.filter(x => x !== id)].slice(0, 6)), team(plain), { detail: true, live: true, seed: 5 }));
for (const tr of [...new Set(chars.map(c => c.tribe))]) { const l = chars.filter(c => c.tribe === tr).map(c => c.id).slice(0, 6); show('tribe6 ' + l[0], simulate(team(l), team(plain), { detail: true, live: true, seed: 5 })); }
for (const b of RUN_STAGE.bosses) show('boss ' + b.id, simulate(team(plain), runBossTeam(b, 1), { detail: true, live: true, seed: 5, ...runBossOpts(b) }));
const foods = ['C8', 'X10', 'X11', 'T6'].map(i => rnAll().find(r => r.id === i)).filter(Boolean);
const e = equipRunes(team(['WN-7', 'HL-1', 'HL-2', 'HL-3', 'HL-4', 'WY-7']), foods.map(r => ({ r, n: 1, slot: [0, 0], slot2: [1, 0], partner: [1, 0] })), {});
show('MIX', simulate(e.units, team(['WN-7', 'HL-1', 'HL-2', 'HL-3', 'HL-4', 'WY-7']), { detail: true, live: true, seed: 5, tribeExtra: e.tribeExtra }));
