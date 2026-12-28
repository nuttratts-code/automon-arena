// Set 414d (plan-set414 steps 1.2, 1.3, 1.5): the OK'd rows → the main sample's data files. Every text is compared with its row; any difference stops the script
// before anything is written. Run: node build_text.mjs [--write]. Can run again: a text that is already new is left alone.
import fs from 'node:fs';
import * as L from 'file:///D:/GitHub/automon-arena/src/game/labels.js';
import * as S from 'file:///D:/GitHub/automon-arena/src/core/stage.js';
import * as RR from 'file:///D:/GitHub/automon-arena/src/core/runrunes.js';
import * as N from './newtext.mjs';
const G = 'D:/GitHub/automon-scratch/s339zzf/g/data/', write = process.argv.includes('--write');
const read = f => fs.readFileSync(f, 'utf8'), die = m => { throw new Error(m); };
const rows = JSON.parse(read(new URL('./rows.json', import.meta.url))).sections.flatMap(s => s.rows);
const row = Object.fromEntries(rows.map(r => [r.key, r])), of = p => rows.filter(r => r.key.startsWith(p));
const same = (key, body, trig = '') => { const r = row[key] || die('no row ' + key); if (r.body !== body || r.trig !== trig) die(`${key}\n row ${r.trig}|${r.body}\n new ${trig}|${body}`); };
const fold = t => { const p = t.map(x => x.split(/(\d+(?:\.\d+)?)/)); return p[0].map((x, i) => new Set(p.map(a => a[i])).size === 1 ? x : p.map(a => a[i]).join('/')).join(''); };
const out = { v: 1, skills: {}, foods: {}, foodFx: {}, rules: {}, glossary: [] }, n = {};

// skills: one text per level, trigger and sentence apart
const lab = JSON.parse(read(G + 'labels.json')), chars = JSON.parse(read(G + 'game.json')).derived.characters;
const names = Object.fromEntries(chars.map(c => [c.id, c.name]));
n.skills = 0;
for (const c of chars) {
  const gs = L.skillGroups(c.skills || []);
  if (gs.length) out.skills[c.id] = gs.map((g, i) => {
    const lv = lab.skills[c.id][i].lv, at = [1, 2, 3].map(l => N.groupNew(g.map(s => ({ ...s, lv: null, v: s.v ? [0, 1, 2].map(() => s.v[l - 1]) : s.v })), c.name, names));
    same(`skill/${c.id}/${i}`, fold((lv || [1, 2, 3]).map(l => at[l - 1].body)), at[0].trig);
    n.skills++;
    return { lv, trig: at[0].trig, body: at.map(x => x.body) };
  });
}
// foods + effects no food uses now
const all = RR.rnAll(), used = new Set(all.map(r => r.eff));
for (const r of all) { out.foods[r.id] = N.foodNew(r); same('food/' + r.id, out.foods[r.id]); }
for (const eff of [...Object.keys(N.SPECIAL), ...Object.keys(N.STAT)]) if (!used.has(eff)) { out.foodFx[eff] = N.foodNew(S.customDefault('C0', eff)); same('fx/' + eff, out.foodFx[eff]); }
// boss rules (with places) and glossary
for (const r of of('boss/')) out.rules[r.key.slice(5)] = r.tpl;
for (const r of of('gloss/')) if (r.kind !== 'ตัด') out.glossary.push([r.trig || die('no term ' + r.key), r.body]);
for (const [k, want, got] of [['skills', of('skill/').length, n.skills], ['foods', 53, Object.keys(out.foods).length], ['foodFx', of('fx/').length, Object.keys(out.foodFx).length],
  ['rules', 26, Object.keys(out.rules).length], ['glossary', 15, out.glossary.length]]) if (want !== got) die(`${k}: ${got}, want ${want}`);

// ui_th.json: line by line, so the file keeps its shape. EXTRA (414e) = keys without a row of their own whose words an OK'd row fixes: gd/mx/fin (values at the end) and
// ui/rs_info_open (menu_rows port note: closed = open). CUT = the rows the owner OK'd as "ตัด"; the scripts no longer name them.
const EXTRA = { sec: 'วินาที', ls_burn_hit: 'ไฟต่อฮิต', ls_shock_hit: 'ช็อตต่อฮิต', ls_armor_hit: 'เกราะต่อฮิต', ls_heal_hit: 'ฟื้น HP ต่อฮิต', rs_info_closed: row['ui/rs_info_open'].tpl };
if (row['gd/mx/fin'].body !== `พลังโจมตี 24, คูลดาวน์ 2.50 ${EXTRA.sec}, มัลติฮิต 2, ${EXTRA.ls_burn_hit} 3`) die('gd/mx/fin');
const CUT = of('ui/').filter(r => r.kind === 'ตัด').map(r => r.key.slice(3));
const drop = raw => CUT.reduce((s, k) => s.replace(new RegExp(`^"${k}": "(?:[^"\\\\]|\\\\.)*",?\\r?\\n`, 'm'), ''), raw);
const ph = t => (t.match(/\{\w*\}/g) || []).sort().join();
let ui = read(G + 'ui_th.json'), en = read(G + 'ui_en.json'), changed = 0;
const cur = JSON.parse(ui);
const put = (raw, key, text) => { const re = new RegExp(`^("${key}": )"(?:[^"\\\\]|\\\\.)*"`, 'm'); if (!re.test(raw)) die('no line ' + key); return raw.replace(re, (_, a) => a + JSON.stringify(text)); };
const uiRows = of('ui/').filter(r => r.kind === 'เปลี่ยน');
for (const r of uiRows) { const k = r.key.slice(3); if (ph(cur[k]) !== ph(r.tpl)) die('places ' + k); if (cur[k] !== r.tpl) { ui = put(ui, k, r.tpl); changed++; } }
for (const [k, t] of Object.entries(EXTRA)) if (cur[k] !== t) { ui = put(ui, k, t); changed++; }
ui = drop(ui); en = drop(en);
const add = (raw, o) => { const d = JSON.parse(raw), more = Object.entries(o).filter(([k]) => !(k in d)); return more.length ? raw.replace(/\s*\}\s*$/, () => ',\n' + more.map(([k, v]) => `${JSON.stringify(k)}: ${JSON.stringify(v)}`).join(',\n') + '\n}\n') : raw; };
ui = add(ui, { t_cd: '{t}', g_foe_boss_cards: row['gd/foe/boss_cards'].tpl, m_start_error: row['gd/start_error'].tpl, g_slot_unit: '{n} เลเวล {l} {s}', lv_full: 'เลเวล {n}', fm_given: '{f} จัดให้ {u}' });
if (row['gd/popups/slot'].tpl !== '{0} เลเวล {1} {2}') die('gd/popups/slot');
en = add(en, { t_cd: '{t}', g_foe_boss_cards: 'Food choices', m_start_error: 'Cannot start the fight: the team data is wrong', g_slot_unit: '{n} Lv{l} {s}', lv_full: 'Lv{n}', fm_given: '{f} given to {u}' });
const now = JSON.parse(ui); JSON.parse(en);
for (const r of uiRows) if (now[r.key.slice(3)] !== r.tpl) die('ui_th ' + r.key);
for (const k in EXTRA) if (now[k] !== EXTRA[k]) die('extra ' + k);
for (const k of CUT) if (k in now || k in JSON.parse(en)) die('not cut ' + k);
for (const k in cur) if (!uiRows.some(r => r.key === 'ui/' + k) && !(k in EXTRA) && !CUT.includes(k) && now[k] !== cur[k]) die('touched ' + k);

// credits.json
const cr = JSON.parse(read(G + 'credits.json')), id = { third: 'godot_thirdparty', ai: 'ai_art' }, crRows = of('credits/').filter(r => r.kind === 'เปลี่ยน');
for (const r of crRows) {
  const k = r.key.slice(8), m = k.match(/^(\w+?)_(t|\d)$/);
  if (!m) { if (![r.old, r.tpl].includes(cr[k])) die('credits ' + k); cr[k] = r.tpl; continue; }
  const s = cr.sections.find(x => x.id === (id[m[1]] || m[1])) || die('credits ' + k), box = m[2] === 't' ? s : s.lines, q = m[2] === 't' ? 'title' : +m[2];
  if (![r.old, r.tpl].includes(box[q])) die('credits ' + k); box[q] = r.tpl;
}
console.log(`ui_th ${uiRows.length} rows, ${changed} to change · credits ${crRows.length} · skills ${n.skills} · foods ${Object.keys(out.foods).length} · spare ${Object.keys(out.foodFx).length} · rules ${Object.keys(out.rules).length} · glossary ${out.glossary.length} · all equal to their rows`);
if (write) {
  fs.writeFileSync(G + 'text_th.json', JSON.stringify(out, null, 1) + '\n'); fs.writeFileSync(G + 'ui_th.json', ui); fs.writeFileSync(G + 'ui_en.json', en);
  fs.writeFileSync(G + 'credits.json', JSON.stringify(cr, null, 1) + (read(G + 'credits.json').endsWith('\n') ? '\n' : '')); console.log('written');
}
