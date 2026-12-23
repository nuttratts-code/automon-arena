'use strict';
// node --test proto/deep-stones/stones.test.js
const test = require('node:test'), assert = require('node:assert/strict');
const { STONES, GLYPH, MAX_LV, isSkill, sockets, resolve, compile, worksOn, suggest, describe } = require('./stones.js');
const lv = new Proxy({}, { get: () => 1 });
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} vs ${b}`);

test('every stone has an icon, a text and finite numbers at every level', () => {
  for (const [id, s] of Object.entries(STONES)) {
    assert.ok(GLYPH[id], id);
    for (let l = 1; l <= MAX_LV; l++) {
      if (isSkill(id)) for (const v of Object.values(resolve(id, l, []))) assert.ok(typeof v !== 'number' || Number.isFinite(v), id);
      else assert.doesNotMatch(s.text(l - 1), /NaN|undefined/);
    }
  }
});
test('supports change the skill on the same string only', () => {
  const out = compile([['bolt', 'split', null], ['spear', null], []], lv);
  assert.equal(out[0].st.count, 3); near(out[0].st.dmg, 13 * .62);
  assert.equal(out[1].st.count, 1);
});
test('one support works on two skills of one string', () => {
  const out = compile([['bolt', 'spear', 'pierce']], lv);
  assert.deepEqual(out.map(c => c.st.pierce), [2, 4]);
});
test('a support that does not fit changes nothing and is not listed as used', () => {
  assert.equal(worksOn('pierce', ['nova', 'pierce'], lv), false);
  assert.deepEqual({ ...resolve('nova', 1, [['pierce', 1]]) }, { ...resolve('nova', 1, []) });
});
test('burst makes a skill an area skill, so wide works in either order', () => {
  assert.equal(worksOn('wide', ['spear', 'wide'], lv), false);
  for (const row of [['spear', 'wide', 'burst'], ['spear', 'burst', 'wide']]) {
    assert.ok(worksOn('wide', row, lv)); near(compile([row], lv)[0].st.burstR, 50 * 1.3);
  }
});
test('socket order never changes the numbers', () => {
  const n = r => { const { used, tags, ...s } = compile([r], lv)[0].st; return s; };
  const a = n(['bolt', 'heavy', 'rapid', 'split', 'echo']), b = n(['echo', 'split', 'rapid', 'heavy', 'bolt']);
  for (const k of Object.keys(a)) typeof a[k] === 'number' ? near(a[k], b[k]) : assert.equal(a[k], b[k]);
});
test('fuse: the leftmost skill triggers the others, which stop casting', () => {
  const [a, b] = compile([['spear', 'fuse', 'nova']], lv);
  assert.equal(a.fuse.targets[0].c, b); assert.equal(b.triggered, true); assert.equal(a.triggered, false);
});
test('fuse alone, or with blades only, does nothing', () => {
  assert.equal(worksOn('fuse', ['spear', 'fuse'], lv), false);
  const out = compile([['spear', 'fuse', 'blades']], lv);
  assert.ok(out.every(c => !c.triggered && !c.fuse));
});
test('sockets: 3 at the start, 15 at the end', () => {
  assert.deepEqual(sockets(1), [3, 0, 0]); assert.deepEqual(sockets(9), [4, 3, 2]); assert.deepEqual(sockets(30), [6, 5, 4]);
});
test('suggest: a new skill goes to an empty string, a support to a string it works on', () => {
  assert.deepEqual(suggest('spear', [['bolt', null, null], [null, null], []], lv), [1, 0]);
  assert.deepEqual(suggest('pierce', [['nova', null, null], ['spear', null], []], lv), [1, 1]);
  assert.equal(suggest('pierce', [['nova', null, null], [], []], lv), null);
});
test('describe has no broken values', () => {
  for (const id of Object.keys(STONES).filter(isSkill))
    for (const [k, v] of describe(compile([[id, 'split', 'burst', 'echo', 'keen']], lv)[0])) assert.ok(k && !/NaN|undefined/.test(String(v)), id + k);
});
