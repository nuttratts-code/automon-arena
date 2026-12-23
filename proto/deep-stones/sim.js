'use strict';
// The run: player, swarm, skills, bosses. No drawing and no DOM here; view.js draws `S`, ui.js owns the panels.
// All numbers are first proposals (ค่าเสนอ) for the prototype.

const TAU = Math.PI * 2, rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const pick = a => a[Math.random() * a.length | 0];
const END_AT = 480, MAX_EN = 300, MAX_GEMS = 260;
const view = { w: 980, h: 620 };           // world units on screen, set by view.js
const input = { x: 0, y: 0 };              // move direction, length 0–1, set by ui.js
const hooks = { level() {}, end() {}, sound() {}, say() {} };

// name, radius, hp, speed, contact damage, xp
const FOES = {
  fry: { name: 'ฝูงลูกปลา', r: 12, hp: 9, sp: 84, dmg: 6, xp: 1 },
  crab: { name: 'ปูหิน', r: 17, hp: 30, sp: 50, dmg: 10, xp: 2 },
  jelly: { name: 'แมงกะพรุน', r: 16, hp: 20, sp: 66, dmg: 9, xp: 2 },
  needle: { name: 'ปลาเข็ม', r: 13, hp: 22, sp: 70, dmg: 13, xp: 3 },
  squid: { name: 'หมึกพ่น', r: 16, hp: 26, sp: 62, dmg: 8, xp: 3 },
  urchin: { name: 'เม่นดำ', r: 23, hp: 92, sp: 36, dmg: 18, xp: 6 },
  king: { name: 'ปูยักษ์กระดองหิน', r: 52, hp: 900, sp: 58, dmg: 18, xp: 90, boss: true },
  queen: { name: 'ราชินีแมงกะพรุน', r: 54, hp: 1300, sp: 54, dmg: 18, xp: 150, boss: true },
  angler: { name: 'ปลาโคมแห่งก้นเหว', r: 62, hp: 1150, sp: 62, dmg: 22, xp: 0, boss: true },
};
const WAVES = [[0, 'fry', 10], [35, 'crab', 4], [75, 'jelly', 6], [125, 'needle', 3], [185, 'squid', 3], [235, 'urchin', 3], [300, 'crab', 6], [360, 'needle', 3]];
const BOSSES = [[160, 'king'], [320, 'queen'], [END_AT, 'angler']];
const hpMul = t => { const m = t / 60; return 1 + .3 * m + .12 * m * m; };
const needXp = lv => Math.round(5 + lv * 6 + lv * lv * .75);

let S = null, casters = [];

function newRun(skill) {
  S = { t: 0, lv: 1, xp: 0, hp: 100, maxHp: 100, x: 0, y: 0, face: 1, dir: 0, kills: 0, pending: 0, rerolls: 3, over: false, won: false,
    levels: { [skill]: 1 }, strings: [[skill, null, null], [], []], bag: [],
    en: [], pr: [], eb: [], gems: [], mines: [], towers: [], zones: [], queue: [], fx: [], txt: [],
    spawnAcc: 0, ringAt: 45, eliteAt: 95, boss: null, bossNo: 0, hurtT: 0, safeT: 0, spin: 0, leeched: 0, dmgBy: {} };
  rebuild();
  for (let i = 0; i < 6; i++) spawn('fry');
}
function rebuild() { // after any change of the strings
  const n = sockets(S.lv);
  S.strings.forEach((r, i) => { while (r.length < n[i]) r.push(null); });
  const old = new Map(casters.map(c => [c.id, c.timer]));
  casters = compile(S.strings, S.levels);
  for (const c of casters) { c.timer = Math.min(old.get(c.id) ?? .3, c.st.cd / c.st.rateMul); c.hitAt = new WeakMap(); }
}

// ---------- neighbours (64-unit grid, rebuilt every step) ----------
let grid = new Map();
const key = (cx, cy) => cx * 73856 + cy;
function buildGrid() {
  grid.clear();
  for (const e of S.en) { const k = key(Math.floor(e.x / 64), Math.floor(e.y / 64)), g = grid.get(k); if (g) g.push(e); else grid.set(k, [e]); }
}
function near(x, y, r, fn) { // fn(enemy) for every living enemy whose body touches the circle
  const m = r + 64;
  for (let cx = Math.floor((x - m) / 64); cx <= Math.floor((x + m) / 64); cx++)
    for (let cy = Math.floor((y - m) / 64); cy <= Math.floor((y + m) / 64); cy++) {
      const g = grid.get(key(cx, cy)); if (!g) continue;
      for (const e of g) { if (e.dead) continue; const dx = e.x - x, dy = e.y - y, q = r + e.r; if (dx * dx + dy * dy < q * q && fn(e) === false) return; }
    }
}
function closest(x, y, r, skip) {
  let b = null, bd = r * r;
  for (const e of S.en) { if (e.dead || (skip && skip.includes(e))) continue; const d = (e.x - x) ** 2 + (e.y - y) ** 2 - e.r * e.r; if (d < bd) { bd = d; b = e; } }
  return b;
}

// What a skill aims at: the nearest enemy, but about half the time the boss when it is in reach.
// Without this only 2-10% of the late damage reached the boss (bot runs, 23 Dec): small fish soaked up the rest.
function aim(x, y, r, skip) {
  const b = S.boss;
  if (b && !b.dead && !skip?.includes(b) && Math.random() < .5 && Math.hypot(b.x - x, b.y - y) - b.r < Math.min(r, 380)) return b;
  return closest(x, y, r, skip);
}

// ---------- spawning ----------
function edge(far = 50) {
  const w = view.w / 2 + far, h = view.h / 2 + far;
  let side = Math.random() * 4 | 0;
  if ((input.x || input.y) && Math.random() < .35) side = Math.abs(input.x) > Math.abs(input.y) ? (input.x > 0 ? 0 : 1) : (input.y > 0 ? 2 : 3); // ahead of the player
  return side < 2 ? [S.x + (side ? -w : w), S.y + rnd(-h, h)] : [S.x + rnd(-w, w), S.y + (side === 3 ? -h : h)];
}
function spawn(kind, o = {}) {
  const f = FOES[kind], [x, y] = o.at || edge(f.boss ? 90 : 50), k = o.elite ? 1.7 : 1;
  const hp = f.hp * hpMul(S.t) * (o.elite ? 9 : 1);
  const e = { kind, x, y, r: f.r * k, k, hp, maxHp: hp, sp: f.sp * rnd(.9, 1.1) * (o.elite ? .85 : 1), dmg: f.dmg * (1 + S.t / 700) * (o.elite ? 1.4 : 1),
    xp: f.xp * (o.elite ? 12 : 1), boss: !!f.boss, elite: !!o.elite, t: rnd(0, 9), next: 0, act: rnd(1, 3), mode: 0, vx: 0, vy: 0, kx: 0, ky: 0,
    flash: 0, burnT: 0, burnD: 0, burnBy: null, slowT: 0, slow: 0, shockT: 0, shock: 0, dead: false, dir: 1 };
  S.en.push(e); return e;
}
function director(dt) {
  if (S.bossNo < BOSSES.length && S.t >= BOSSES[S.bossNo][0]) {
    S.boss = spawn(BOSSES[S.bossNo++][1]); S.boss.act = 2.5; hooks.say(`${FOES[S.boss.kind].name} มาแล้ว`); hooks.sound('boss');
  }
  const m = S.t / 60, cap = Math.min(MAX_EN, 26 + S.t * .62) * (S.boss ? .6 : 1);
  S.spawnAcc += dt * (1.7 + m * 1.25) * (S.boss ? .55 : 1);
  while (S.spawnAcc >= 1) {
    S.spawnAcc--; if (S.en.length >= cap) continue;
    const pool = WAVES.filter(w => S.t >= w[0]); let q = Math.random() * pool.reduce((a, w) => a + w[2], 0), k = 'fry';
    for (const w of pool) if ((q -= w[2]) < 0) { k = w[1]; break; }
    const at = edge(), n = k === 'fry' ? 2 + (m > 3) : 1;
    for (let i = 0; i < n; i++) spawn(k, { at: [at[0] + rnd(-26, 26), at[1] + rnd(-26, 26)] });
  }
  if (S.t > S.ringAt && !S.boss) { // a closing circle of small fish
    S.ringAt += 55; const n = Math.min(34, 14 + m * 4), R = Math.hypot(view.w, view.h) / 2 + 20;
    for (let i = 0; i < n; i++) spawn('fry', { at: [S.x + Math.cos(i / n * TAU) * R, S.y + Math.sin(i / n * TAU) * R] });
    hooks.say('ฝูงปลาล้อมเข้ามา');
  }
  if (S.t > S.eliteAt) { S.eliteAt += 50; spawn(pick(WAVES.filter(w => S.t >= w[0] && w[1] !== 'fry'))[1], { elite: true }); }
}

// ---------- damage ----------
function hurt(e, c, mul = 1, o = {}) {
  if (e.dead) return;
  const s = c.st, crit = Math.random() < s.crit;
  let d = s.dmg * mul * (crit ? s.critMul : 1) * (e.shockT > 0 ? 1 + e.shock : 1);
  if (o.flat) d = o.flat;
  e.hp -= d; e.flash = .09; S.dmgBy[c.id] = (S.dmgBy[c.id] || 0) + Math.min(d, d + e.hp);
  if (!o.flat) {
    if (s.burn && s.dmg * mul * s.burn >= e.burnD * (e.burnT > 0)) { e.burnT = 3; e.burnD = s.dmg * mul * s.burn; e.burnBy = c; }
    if (s.chill) { e.slowT = 1.6; e.slow = Math.max(e.slowT > 0 ? e.slow : 0, s.chill) * (e.boss ? .5 : 1); }
    if (s.shock) { e.shockT = 3; e.shock = Math.max(e.shock, s.shock); }
    if (s.leech && S.leeched < 5) { const h = Math.min(d * s.leech, 5 - S.leeched); S.leeched += h; S.hp = Math.min(S.maxHp, S.hp + h); }
  }
  float(e.x + rnd(-8, 8), e.y - e.r, Math.round(d), crit ? 2 : 0);
  hooks.sound('hit');
  if (e.hp <= 0) kill(e, c);
  if (c.fuse && !o.noFuse) for (const f of c.fuse.targets) if (S.t >= f.ready && Math.random() < c.fuse.chance) { f.ready = S.t + f.gap; cast(f.c, e.x, e.y, true); }
}
function kill(e, c) {
  e.dead = true; S.kills++;
  S.fx.push({ k: 'pop', x: e.x, y: e.y, r: e.r, t: 0, d: .28 });
  if (c && c.st.corpse) S.queue.push({ at: S.t + .07, run: () => blast(e.x, e.y, 46 + e.r * .8, c, 0, null, e.maxHp * c.st.corpse * (e.boss ? .3 : 1)) });
  if (e.boss) {
    S.boss = null; hooks.sound('level');
    if (e.kind === 'angler') { S.won = true; finish(); return; }
    for (let i = 0; i < 18; i++) gem(e.x + rnd(-70, 70), e.y + rnd(-70, 70), e.xp / 18);
    drop(e.x, e.y, 'air');
  } else {
    gem(e.x, e.y, e.xp);
    if (e.elite) drop(e.x + 20, e.y, 'pull'); else if (Math.random() < .007) drop(e.x, e.y, Math.random() < .8 ? 'air' : 'pull');
  }
}
function gem(x, y, v) {
  if (S.gems.length >= MAX_GEMS) { const g = S.gems[Math.random() * S.gems.length | 0]; if (g.kind === 'xp') { g.v += v; return; } }
  S.gems.push({ kind: 'xp', x, y, v, sp: 0 });
}
const drop = (x, y, kind) => S.gems.push({ kind, x, y, v: 0, sp: 0 });
function float(x, y, text, k) { if (S.txt.length > 70) S.txt.shift(); S.txt.push({ x, y, text, k, t: 0 }); }
function blast(x, y, r, c, mul, skip, flat) {
  S.fx.push({ k: 'boom', x, y, r, t: 0, d: .3, el: flat ? 'phys' : STONES[c.id].el });
  const list = []; near(x, y, r, e => { if (e !== skip) list.push(e); });
  for (const e of list) hurt(e, c, mul, { flat, noFuse: true });
}
function harm(d) {
  if (S.safeT > 0 || S.over) return;
  S.hp -= d; S.hurtT = .25; S.safeT = .18; hooks.sound('ouch'); float(S.x, S.y - 26, Math.round(d), 1);
  if (S.hp <= 0) { S.hp = 0; finish(); }
}
function finish() { S.over = true; hooks.end(); }

// ---------- casting ----------
// Returns false when there is nothing to aim at, so the skill waits instead of wasting a cast.
function cast(c, x, y, trig, again) {
  const s = c.st;
  if (!trig && !again && s.id !== 'mine' && s.id !== 'tower' && !closest(x, y, s.id === 'nova' ? s.radius : 540)) return false;
  switch (s.id) {
    case 'bolt': case 'spear': shoot(c, x, y, trig); break;
    case 'nova': S.fx.push({ k: 'ring', x, y, r: s.radius, t: 0, d: .35 });
      { const l = []; near(x, y, s.radius, e => { l.push(e); });
        for (const e of l) { const a = Math.atan2(e.y - y, e.x - x), p = e.boss ? 30 : 230; e.kx += Math.cos(a) * p; e.ky += Math.sin(a) * p; hurt(e, c); } } break;
    case 'arc': { const first = []; for (let i = 0; i < s.count; i++) { const e = aim(x, y, trig ? 260 : 330, first); if (!e) break; first.push(e); zap(c, x, y, e); } } break;
    case 'mine': for (let i = 0; i < s.count; i++) { const a = rnd(0, TAU), d = trig ? rnd(0, 40) : rnd(30, 95); S.mines.push({ x: x + Math.cos(a) * d, y: y + Math.sin(a) * d, arm: .35, life: s.dur, c }); }
      while (S.mines.length > 60) S.mines.shift(); break;
    case 'tower': { const a = rnd(0, TAU), d = trig ? 10 : 60; S.towers.push({ x: x + Math.cos(a) * d, y: y + Math.sin(a) * d, life: s.dur, timer: .3, c, t: 0 }); while (S.towers.length > 8) S.towers.shift(); } break;
    case 'whirl': { let e = null; if (!trig) { const l = []; near(x, y, 330, q => { l.push(q); }); e = S.boss && l.includes(S.boss) && Math.random() < .5 ? S.boss : pick(l) || closest(x, y, 540); } S.zones.push({ x: e ? e.x : x, y: e ? e.y : y, life: s.dur, tick: 0, c, t: 0 }); while (S.zones.length > 8) S.zones.shift(); }
  }
  if (!trig) hooks.sound(STONES[s.id].el);
  if (s.echo && !again) S.queue.push({ at: S.t + .2, run: () => cast(c, trig ? x : S.x, trig ? y : S.y, trig, true) });
  return true;
}
function shoot(c, x, y, trig, skip) {
  const s = c.st, e = aim(x, y, 560, trig ? [closest(x, y, 40)].filter(Boolean) : skip), a0 = e ? Math.atan2(e.y - y, e.x - x) : rnd(0, TAU);
  for (let i = 0; i < s.count; i++) {
    const a = a0 + (i - (s.count - 1) / 2) * .19;
    S.pr.push({ x, y, vx: Math.cos(a) * s.speed, vy: Math.sin(a) * s.speed, a, r: s.id === 'spear' ? 9 : 8, life: 1.5, pierce: s.pierce, chain: s.chain, c, hit: [] });
  }
  while (S.pr.length > 320) S.pr.shift();
}
function zap(c, x, y, e) {
  const pts = [[x, y]], hit = []; let mul = 1;
  for (let i = 0; i <= c.st.chain && e; i++) {
    pts.push([e.x, e.y]); hit.push(e); hurt(e, c, mul);
    if (c.st.burst) blast(e.x, e.y, c.st.burstR, c, c.st.burst * mul, e);
    mul *= .93; e = closest(e.x, e.y, 180, hit);
  }
  S.fx.push({ k: 'zap', pts, t: 0, d: .2, seed: Math.random() * 99 });
}

// ---------- one step ----------
function step(dt) {
  if (S.over) return;
  S.t += dt; S.hurtT -= dt; S.safeT -= dt; S.leeched = Math.max(0, S.leeched - 5 * dt);
  S.hp = Math.min(S.maxHp, S.hp + .8 * dt);
  S.x += input.x * 172 * dt; S.y += input.y * 172 * dt;
  if (input.x || input.y) { S.dir = Math.atan2(input.y, input.x); if (Math.abs(input.x) > .1) S.face = Math.sign(input.x); }
  director(dt); buildGrid();
  stepFoes(dt); if (S.over) return;
  for (let i = S.queue.length; i--;) if (S.t >= S.queue[i].at) S.queue.splice(i, 1)[0].run();
  stepSkills(dt); if (S.over) return;
  stepGems(dt);
  for (const l of [S.fx, S.txt]) for (const f of l) f.t += dt;
  S.fx = S.fx.filter(f => f.t < f.d); S.txt = S.txt.filter(f => f.t < .7);
  if (S.en.some(e => e.dead)) S.en = S.en.filter(e => !e.dead);
}

function stepFoes(dt) {
  const far = Math.hypot(view.w, view.h) * .5 + 260;
  for (const e of S.en) {
    if (e.dead) continue;
    e.t += dt; e.flash -= dt; e.slowT -= dt; e.shockT -= dt; if (e.shockT <= 0) e.shock = 0; if (e.slowT <= 0) e.slow = 0;
    if (e.burnT > 0) {
      e.burnT -= dt; const d = e.burnD * dt; e.hp -= d; S.dmgBy[e.burnBy.id] = (S.dmgBy[e.burnBy.id] || 0) + d;
      if (e.hp <= 0) { kill(e, e.burnBy); if (S.over) return; continue; }
    }
    let dx = S.x - e.x, dy = S.y - e.y; const D = Math.hypot(dx, dy) || 1; dx /= D; dy /= D;
    if (D > far) { const p = edge(e.boss ? 90 : 50); e.x = p[0]; e.y = p[1]; continue; }
    let sp = e.sp * (1 - e.slow), vx = dx * sp, vy = dy * sp;
    e.act -= dt;
    if (e.kind === 'jelly') { const k = .35 + 1.3 * Math.max(0, Math.sin(e.t * 3)); vx *= k; vy *= k; }
    else if (e.kind === 'needle' || e.kind === 'king' || e.kind === 'angler') { // stop, aim, rush
      const rush = e.kind === 'needle' ? 330 : 350;
      if (e.mode === 0 && e.act <= 0 && D < 330) { e.mode = 1; e.act = e.boss ? .8 : .5; }
      else if (e.mode === 1) { vx = vy = 0; e.vx = dx; e.vy = dy; if (e.act <= 0) { e.mode = 2; e.act = e.boss ? .85 : .5; } }
      else if (e.mode === 2) { vx = e.vx * rush * (1 - e.slow); vy = e.vy * rush * (1 - e.slow); if (e.act <= 0) { e.mode = 0; e.act = rnd(1.6, 3); if (e.boss) spray(e, e.kind === 'king' ? 10 : 16); } }
    } else if (e.kind === 'squid') {
      if (D < 230) { vx *= -.7; vy *= -.7; } else if (D < 300) { const q = vx; vx = -vy * .6; vy = q * .6; }
      if (e.act <= 0 && D < 420) { e.act = rnd(2.4, 3.4); ink(e, Math.atan2(dy, dx), 170); }
    } else if (e.kind === 'queen' && e.act <= 0) { e.mode++; e.act = 2.1; if (e.mode % 3 === 0) for (let i = 0; i < 5; i++) spawn('jelly', { at: [e.x + rnd(-60, 60), e.y + rnd(-60, 60)] }); else spray(e, 14); }
    if (e.kind === 'angler' && e.t > 6) { e.t = 0; for (let i = 0; i < 6; i++) spawn('needle', { at: [e.x + rnd(-70, 70), e.y + rnd(-70, 70)] }); }
    if (!e.boss) near(e.x, e.y, e.r * .6, o => { // keep bodies apart
      if (o === e) return; const ax = e.x - o.x, ay = e.y - o.y, q = Math.hypot(ax, ay) || 1, over = (e.r + o.r) * .82 - q;
      if (over > 0) { const k = over * (o.boss ? 4 : 2.4); vx += ax / q * k; vy += ay / q * k; }
    });
    e.x += (vx + e.kx) * dt; e.y += (vy + e.ky) * dt; const f = Math.exp(-6 * dt); e.kx *= f; e.ky *= f;
    if (Math.abs(dx) > .15) e.dir = Math.sign(dx);
    if (D < e.r + 13 && S.t > e.next) { e.next = S.t + .65; harm(e.dmg); if (S.over) return; }
  }
  for (const b of S.eb) {
    b.x += b.vx * dt; b.y += b.vy * dt; b.life -= dt;
    if ((b.x - S.x) ** 2 + (b.y - S.y) ** 2 < 19 ** 2) { b.life = 0; harm(b.dmg); if (S.over) return; }
  }
  S.eb = S.eb.filter(b => b.life > 0);
}
const ink = (e, a, sp) => S.eb.push({ x: e.x, y: e.y, vx: Math.cos(a) * sp, vy: Math.sin(a) * sp, life: 4, dmg: e.dmg * .8 });
function spray(e, n) { const o = rnd(0, TAU); for (let i = 0; i < n; i++) ink(e, o + i / n * TAU, 150); hooks.sound('boss'); }

function stepSkills(dt) {
  for (const c of casters) {
    if (S.over) return;
    const s = c.st;
    if (s.id === 'blades') { blades(c, dt); continue; }
    if (c.triggered) continue;
    c.timer -= dt;
    if (c.timer <= 0) c.timer = cast(c, S.x, S.y) ? s.cd / s.rateMul : .1;
  }
  for (const p of S.pr) {
    p.x += p.vx * dt; p.y += p.vy * dt; p.life -= dt;
    near(p.x, p.y, p.r, e => {
      if (p.hit.includes(e)) return;
      const s = p.c.st; p.hit.push(e); hurt(e, p.c);
      if (s.burst) blast(e.x, e.y, s.burstR, p.c, s.burst, e);
      if (p.pierce > 0) { p.pierce--; return; }
      if (p.chain > 0) {
        p.chain--; const n = closest(p.x, p.y, 270, p.hit);
        if (n) { p.a = Math.atan2(n.y - p.y, n.x - p.x); p.vx = Math.cos(p.a) * s.speed; p.vy = Math.sin(p.a) * s.speed; p.life = .9; return false; }
      }
      p.life = 0; return false;
    });
    if (S.over) return;
  }
  S.pr = S.pr.filter(p => p.life > 0);
  for (const m of S.mines) {
    m.arm -= dt; m.life -= dt; if (m.arm > 0) continue;
    let go = m.life <= 0; if (!go) near(m.x, m.y, 16, () => { go = true; return false; });
    if (go) { m.gone = true; mineBoom(m); if (S.over) return; }
  }
  S.mines = S.mines.filter(m => !m.gone);
  for (const w of S.towers) {
    w.life -= dt; w.timer -= dt; w.t += dt;
    if (w.timer <= 0) { if (closest(w.x, w.y, 420)) { shoot(w.c, w.x, w.y - 16); w.timer = .75 / w.c.st.rateMul; } else w.timer = .15; }
  }
  S.towers = S.towers.filter(w => w.life > 0);
  for (const z of S.zones) {
    z.life -= dt; z.t += dt; z.tick -= dt; const s = z.c.st, now = z.tick <= 0, l = []; if (now) z.tick = .3 / s.rateMul;
    near(z.x, z.y, s.radius, e => { l.push(e); });
    for (const e of l) { if (!e.boss) { const a = Math.atan2(z.y - e.y, z.x - e.x); e.x += Math.cos(a) * 46 * dt; e.y += Math.sin(a) * 46 * dt; } if (now) hurt(e, z.c); }
    if (S.over) return;
  }
  S.zones = S.zones.filter(z => z.life > 0);
}
function mineBoom(m) {
  const s = m.c.st; S.fx.push({ k: 'boom', x: m.x, y: m.y, r: s.radius, t: 0, d: .36, el: 'heat' });
  const l = []; near(m.x, m.y, s.radius, e => { l.push(e); }); for (const e of l) hurt(e, m.c);
}
function bladeAt(c, i) { const s = c.st, a = S.spin + i / s.count * TAU; return [S.x + Math.cos(a) * s.radius, S.y + Math.sin(a) * s.radius, a]; }
function blades(c, dt) {
  const s = c.st, gap = s.cd / s.rateMul; S.spin += dt * 2.9 * Math.sqrt(s.rateMul);
  for (let i = 0; i < s.count; i++) {
    const [x, y] = bladeAt(c, i), l = []; near(x, y, 15 * Math.sqrt(s.areaMul), e => { if ((c.hitAt.get(e) || 0) <= S.t) l.push(e); });
    for (const e of l) { c.hitAt.set(e, S.t + gap); hurt(e, c); }
  }
}
function stepGems(dt) {
  for (const g of S.gems) {
    const dx = S.x - g.x, dy = S.y - g.y, d = Math.hypot(dx, dy) || 1;
    if (d < 92 || g.sp) { g.sp = Math.min(760, (g.sp || 120) + 900 * dt); g.x += dx / d * g.sp * dt; g.y += dy / d * g.sp * dt; }
    if (d < 20) {
      g.got = true;
      if (g.kind === 'xp') { S.xp += g.v; hooks.sound('pick'); }
      else if (g.kind === 'air') { S.hp = Math.min(S.maxHp, S.hp + 30); float(S.x, S.y - 30, '+30', 3); hooks.sound('level'); }
      else { for (const o of S.gems) if (o.kind === 'xp') o.sp = Math.max(o.sp, 300); hooks.sound('level'); }
    }
  }
  S.gems = S.gems.filter(g => !g.got);
  while (S.xp >= needXp(S.lv)) { S.xp -= needXp(S.lv); S.lv++; S.pending++; S.maxHp += 4; S.hp = Math.min(S.maxHp, S.hp + 12); rebuild(); }
  if (S.pending) hooks.level();
}

// ---------- choices ----------
function offers() { // 3 different stones, leaning to what fits the current strings
  const own = Object.keys(S.levels), skills = own.filter(isSkill), open = sockets(S.lv).filter(Boolean).length;
  const spare = S.strings.flat().filter(x => !x).length - S.bag.length;
  const weight = id => {
    const l = S.levels[id] || 0;
    if (l >= MAX_LV) return 0;
    if (l) return S.bag.includes(id) ? .35 : spare > 0 ? .8 : 1.5;
    if (isSkill(id)) return skills.length < open ? 1.6 : .45;
    if (id === 'fuse') return skills.length > 1 ? .7 : 0;
    return skills.some(k => resolve(k, 1, [[id, 1]]).used.length) ? 1.1 : .12;
  };
  const pool = Object.keys(STONES).map(id => [id, weight(id)]).filter(p => p[1] > 0), out = [];
  const take = list => { let q = Math.random() * list.reduce((a, p) => a + p[1], 0); for (const p of list) if ((q -= p[1]) < 0) { out.push(p[0]); pool.splice(pool.indexOf(p), 1); return; } };
  if (skills.length < open) take(pool.filter(p => isSkill(p[0]) && !S.levels[p[0]]));
  while (out.length < 3 && pool.length) take(pool);
  return out.sort(() => Math.random() - .5);
}
function gain(id) { // true = a new stone that still needs a socket
  const isNew = !S.levels[id];
  S.levels[id] = (S.levels[id] || 0) + 1;
  if (isNew) S.bag.push(id);
  rebuild(); return isNew;
}
// Move a stone. from/to = {s, i} (socket) or null (bag). A filled socket swaps.
function move(id, from, to) {
  const there = to ? S.strings[to.s][to.i] : null;
  if (from) S.strings[from.s][from.i] = there; else S.bag.splice(S.bag.indexOf(id), 1);
  if (to) S.strings[to.s][to.i] = id; else S.bag.push(id);
  if (!from && there) S.bag.push(there);
  rebuild();
}

// ---------- keep a run over a page update ----------
const saveRun = () => S && !S.over ? { t: S.t, lv: S.lv, xp: S.xp, hp: S.hp, kills: S.kills, rerolls: S.rerolls, bossNo: S.bossNo - (S.boss ? 1 : 0), pending: S.pending, levels: S.levels, strings: S.strings, bag: S.bag, dmgBy: S.dmgBy } : null;
function loadRun(d) { // every field is checked: the data comes from outside the code
  try {
    const num = (v, a, b) => { if (typeof v !== 'number' || !(v >= a && v <= b)) throw 0; return v; };
    const levels = {}; for (const [id, l] of Object.entries(d.levels)) { if (!Object.hasOwn(STONES, id)) throw 0; levels[id] = num(l, 1, MAX_LV) | 0; }
    const n = sockets(num(d.lv, 1, 200) | 0), seen = new Set(), ok = id => { if (!Object.hasOwn(levels, id) || seen.has(id)) throw 0; seen.add(id); return id; };
    const strings = n.map((k, s) => Array.from({ length: k }, (_, i) => { const id = d.strings[s][i]; return id == null ? null : ok(id); }));
    const bag = d.bag.map(ok); for (const id of Object.keys(levels)) if (!seen.has(id)) bag.push(id);
    newRun('bolt');
    Object.assign(S, { levels, strings, bag, lv: d.lv | 0, t: num(d.t, 0, 3600), xp: num(d.xp, 0, 1e6), kills: num(d.kills, 0, 1e6) | 0, rerolls: num(d.rerolls, 0, 3) | 0, pending: num(d.pending, 0, 50) | 0, bossNo: num(d.bossNo, 0, 3) | 0 });
    for (const id of Object.keys(levels)) if (isSkill(id) && d.dmgBy[id]) S.dmgBy[id] = num(d.dmgBy[id], 0, 1e12);
    S.maxHp = 100 + 4 * (S.lv - 1); S.hp = num(d.hp, 0, S.maxHp) || 1; S.ringAt = S.t + 40; S.eliteAt = S.t + 30;
    rebuild(); return true;
  } catch { S = null; casters = []; return false; }
}
