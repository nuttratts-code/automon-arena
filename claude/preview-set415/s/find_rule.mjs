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
for (const [id, what] of [['B2','silence'],['B4','stun']]) { const b = RUN_STAGE.bosses.find(x=>x.id===id); let n=0;
 for (const k of [1,2,3,5]) for (const lv of [1,2]) for (const m of [0.3,0.6,1,2,4]) { const tm = team(["HL-1","WY-1","PL-1","PT-1","SF-1","WN-1"],lv); for (const u of tm){u.maxHp*=60;u.atk*=m;}
  const r = simulate(tm, runBossTeam(b,k), {detail:true, live:true, seed:700});
  const a = r.events.filter(e=>e.k==='buff'&&e.what===what&&e.r).map(e=>e.t);
  if (a.length>2 && n++<6) console.log(id,'k',k,'lv',lv,'atk',m,'end',r.timeMs,'win',r.winner,'phases',r.events.filter(e=>e.k==='phase').map(e=>e.t).join(),'rule',a.slice(0,5).join()); } }
