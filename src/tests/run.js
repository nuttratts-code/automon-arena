// รันเทสต์: node tests/run.js            = ครบชุด (+ สถิติความยาวแมตช์ 3 เลเวล)
//          node tests/run.js คำ1 คำ2   = เฉพาะเทสต์ที่ชื่อมีคำใดคำหนึ่ง (ใช้ระหว่างแก้ · workflow V1.11) · ไม่รันสถิติ
import { readdirSync, readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { spawnSync } from 'child_process';
import { TESTS, runTests, matchStats } from './mechanics.js';
import { FINDINGS_SKILL_CALC } from './t-skill-calc.js'; // set 42: rule-vs-battle findings waiting for the user (not failures)
import { checkBuildList } from './t-build.js';
import { checkGameData, checkExtra, checkUiText } from '../tools/exportdata.mjs'; // set 190: Godot plan P0 step 1
import { buildGolden, SMALL, exactNums, fromExact, nodeProblem } from '../lab/golden.mjs'; // set 191: Godot plan P0 step 2 · set 194: exact floats (A1)
const words = process.argv.slice(2);
const pick = words.length ? TESTS.filter(([name]) => words.some(w => name.includes(w))) : null;
if (pick && !pick.length) { console.log(`ไม่พบเทสต์ที่ชื่อมี: ${words.join(' / ')}`); process.exit(1); }
const res = pick
  ? pick.map(([name, fn]) => { try { fn(); return { name, ok: true }; } catch (e) { return { name, ok: false, msg: e.message }; } })
  : runTests();
if (!pick) { const bp = checkBuildList(); res.push({ name: 'build: ทุกไฟล์ใน core/ อยู่ใน CORE ของ build.mjs (ชุด 62)', ok: !bp.length, msg: bp.join(' · ') });
  const gd = [...await checkGameData(), ...await checkExtra()]; res.push({ name: 'godot: godot/data/game.json + labels.json + art.json + colours.json ตรงต้นทาง (ชุด 190/196 · node tools/exportdata.mjs)', ok: !gd.length, msg: gd.join(' · ') }); }
  { const ut = checkUiText(); res.push({ name: 'godot: ทุกข้อความใน godot/data/ui_th.json ยังมีอยู่ในหน้าเกมเว็บ (ชุด 196 D1 · แก้ทั้งสองที่)', ok: !ut.length, msg: ut.join(' · ') }); }
  const g1 = JSON.stringify(await buildGolden(SMALL)), g2 = JSON.stringify(await buildGolden(SMALL)); res.push({ name: 'godot: golden fixtures สร้าง 2 รอบได้ผลตรงกันทุกไบต์ (ชุด 191 · node lab/golden.mjs)', ok: g1 === g2, msg: 'golden ไม่คงที่ (ผลต่างกันระหว่าง 2 รอบ)' });
  { const ok = ['22.0.0', '22.24.0'].every(v => nodeProblem(v) === '') && ['20.19.0', '24.20.0', '2.2.0', '220.0.0'].every(v => nodeProblem(v).includes('Node ' + v));
    res.push({ name: 'godot: golden เขียนไฟล์ได้เฉพาะ Node 22 (ชุด 398b · ในหน่วยความจำรันได้ทุกรุ่น)', ok, msg: 'nodeProblem ใน lab/golden.mjs ตอบผิด' }); }
  { const bad = []; let nf = 0; const rawF = (v, p) => { if (typeof v === 'number' && !Number.isInteger(v)) bad.push(p); else if (v && typeof v === 'object') { if (typeof v.$f === 'string') nf++; for (const k in v) rawF(v[k], p + '.' + k); } };
    await buildGolden(SMALL, (name, line) => { if (name === 'rng.json' || bad.length > 5) return; const j = JSON.parse(line); rawF(j, name); if (JSON.stringify(exactNums(fromExact(j))) !== line) bad.push(name + ' round trip'); });
    res.push({ name: 'godot: golden ทศนิยมเขียนเป็นบิตตรงเป๊ะ อ่านกลับได้ค่าเดิม (ชุด 194 A1)', ok: !bad.length && nf > 0, msg: bad.length ? bad.slice(0, 5).join(' · ') : 'ไม่พบค่าทศนิยม {$f} เลย' }); }
  { // set 401: a CLI tool whose "run as main" check fails on Windows does nothing and exits 0 (golden-save check, cfgdiff …)
    const src = fileURLToPath(new URL('..', import.meta.url)), bad = [];
    for (const d of ['lab', 'tools']) for (const f of readdirSync(src + d).filter(x => x.endsWith('.mjs')))
      for (const l of readFileSync(`${src}${d}/${f}`, 'utf8').split('\n')) if (/^if \(.*process\.argv\[1\]/.test(l) && !l.includes('resolve(process.argv[1]) === fileURLToPath(import.meta.url)')) bad.push(`${d}/${f}: ${l.slice(0, 90)}`);
    for (const a of [['lab/golden-save.mjs', 'check', 'no-such-file.txt'], ['tools/cfgdiff.mjs'], ['tools/cfgcode.mjs'], ['tools/apply-stage.mjs']]) {
      const r = spawnSync(process.execPath, a, { cwd: src, encoding: 'utf8' }); if (!r.status || !r.stderr) bad.push(`${a.join(' ')}: exit ${r.status}, stderr ${r.stderr ? 'ok' : 'empty'}`); }
    res.push({ name: 'tools: คำสั่งใน lab/ + tools/ ทำงานจริงบน Windows ไม่เงียบ (ชุด 401)', ok: !bad.length, msg: bad.join('\n      ') }); }
for (const r of res) console.log((r.ok ? 'PASS ' : 'FAIL ') + r.name + (r.ok ? '' : '\n      ' + r.msg));
console.log(`\n${res.filter(r => r.ok).length}/${res.length} ผ่าน${pick ? ` (เฉพาะที่เลือก จากทั้งหมด ${TESTS.length})` : ''}`);
const wait = FINDINGS_SKILL_CALC.filter(([name]) => !words.length || words.some(w => name.includes(w))).map(([name, fn]) => { try { fn(); return [name, null]; } catch (e) { return [name, e.message]; } });
for (const [name, msg] of wait) console.log((msg ? 'WAIT ' : 'OK?  ') + name + (msg ? '\n      ' + msg : '  (now passes: move it into TESTS)'));
if (wait.length) console.log(`รอผู้ใช้ตัดสิน ${wait.filter(w => w[1]).length} ข้อ (ไม่นับเป็นเทสต์ตก)`);
if (!pick) for (const lv of [1, 2, 3]) console.log(JSON.stringify(matchStats(1000, 1, lv)));
