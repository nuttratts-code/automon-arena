'use strict';
// node --test proto/deep-stones/ — runs the game rules without a page
const test = require('node:test'), assert = require('node:assert/strict'), fs = require('fs'), vm = require('vm'), path = require('path');
const load = () => { const c = vm.createContext({}); vm.runInContext(['stones.js', 'sim.js'].map(f => fs.readFileSync(path.join(__dirname, f), 'utf8')).join('\n') +
  '\n;globalThis.api = { step, newRun, saveRun, loadRun, gain, move, offers, spawn, rebuild, hooks, SKILLS, SUPPORTS, FOES, get S() { return S; }, get casters() { return casters; } };', c); return c.api; };
const run = (g, sec) => { for (let i = 0; i < sec * 60 && !g.S.over; i++) { g.S.hp = g.S.maxHp; g.step(1 / 60); } };
const plain = v => JSON.parse(JSON.stringify(v));

test('every skill deals damage by itself', () => {
  for (const id of ['bolt', 'spear', 'arc', 'nova', 'blades', 'mine', 'tower', 'whirl']) { const g = load(); g.newRun(id); run(g, 25); assert.ok(g.S.dmgBy[id] > 0, id); assert.ok(g.S.kills > 0, id + ' kills'); }
});
test('every support runs with every skill for 6 s without a broken number', () => {
  const g = load();
  for (const k of Object.keys(g.SKILLS)) for (const s of Object.keys(g.SUPPORTS)) {
    g.newRun(k); g.S.lv = 9; g.S.levels = { [k]: 2, [s]: 5, nova: k === 'nova' ? 2 : 1 }; g.S.strings = [[k, s, k === 'nova' ? null : 'nova'], [], []]; g.rebuild();
    for (let i = 0; i < 12; i++) g.spawn(i % 2 ? 'crab' : 'urchin', { at: [40 + i * 14, i * 9 - 50] });
    run(g, 6); assert.ok([g.S.x, g.S.hp, g.S.xp, ...Object.values(g.S.dmgBy), ...g.S.en.map(e => e.x + e.hp)].every(Number.isFinite), `${k}+${s}`);
  }
});
test('fuse casts the second skill only through the first', () => {
  const g = load(); g.newRun('spear'); g.S.levels = { spear: 1, fuse: 5, mine: 1 }; g.S.strings = [['spear', 'fuse', 'mine'], [], []]; g.rebuild();
  assert.equal(g.casters[1].triggered, true); for (let i = 0; i < 30; i++) g.spawn('urchin', { at: [60 + i * 10, 0] }); run(g, 8); assert.ok(g.S.dmgBy.mine > 0);
});
test('moving stones never loses or doubles one', () => {
  const g = load(); g.newRun('bolt'); for (const id of ['split', 'pierce', 'keen', 'nova']) g.gain(id);
  g.move('split', null, { s: 0, i: 1 }); g.move('pierce', null, { s: 0, i: 1 }); g.move('bolt', { s: 0, i: 0 }, { s: 0, i: 1 }); g.move('pierce', { s: 0, i: 0 }, null);
  assert.deepEqual([...g.S.strings.flat().filter(Boolean), ...g.S.bag].sort(), ['bolt', 'keen', 'nova', 'pierce', 'split']);
});
test('offers: 3 different stones, never one at the top level', () => {
  const g = load(); g.newRun('bolt'); g.S.levels.bolt = 5;
  for (let i = 0; i < 300; i++) { const o = plain(g.offers()); assert.equal(new Set(o).size, 3); assert.ok(!o.includes('bolt')); }
});
test('a saved run comes back the same; damaged saves are refused', () => {
  const g = load(); g.newRun('arc'); g.hooks.level = () => {}; run(g, 40); g.gain('chain'); g.move('chain', null, { s: 0, i: 1 });
  const d = plain(g.saveRun()), h = load(); assert.equal(h.loadRun(d), true); assert.deepEqual(plain(h.S.strings), d.strings); assert.equal(h.S.lv, d.lv); assert.ok(Math.abs(h.S.t - d.t) < 1e-9);
  for (const bad of [null, {}, { ...d, levels: { hack: 1 } }, { ...d, lv: 'x' }, { ...d, levels: { arc: 99 } }, { ...d, strings: [['arc', 'arc', null], [], []] }, { ...d, bag: 'x', t: NaN }]) assert.equal(load().loadRun(bad), false);
});
test('killing the last boss wins the run', () => {
  const g = load(); let ended = 0; g.hooks.end = () => ended++; g.newRun('nova'); g.S.bossNo = 3; const b = g.spawn('angler', { at: [60, 0] }); b.hp = 1; run(g, 5);
  assert.equal(g.S.won, true); assert.equal(ended, 1);
});
