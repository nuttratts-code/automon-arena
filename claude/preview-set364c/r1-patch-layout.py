# set 364c r1 (sample only): pixel editor layout redo on a COPY of tools/asset-hub
# usage: python -I r1-patch-layout.py <asset-hub copy folder>
import sys, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')

def rep(old, new, n=1):
    global s
    c = s.count(old)
    assert c == n, (c, old[:80])
    s = s.replace(old, new)

# 1) cut-out mode button sits right after "ย้ายส่วน" in the tool list (owner C1)
rep("""['move', 'ย้ายส่วน']].map(([k, l]) => h('button', { 'data-k': k, onclick: () => setTool(k) }, l)));""",
    """['move', 'ย้ายส่วน']].map(([k, l]) => h('button', { 'data-k': k, onclick: () => setTool(k) }, l)));
  // s364c sample: cut-out mode = same canvas, other panels (placeholders until the real build)
  let cutOn = false;
  const cutB = h('button', { class: 'pxed-cutb', 'aria-pressed': 'false', title: 'แยกภาพเป็นชิ้น (หัว ตัว ขา หาง) แล้วขยับทีละเฟรม', onclick: () => { cutOn = !cutOn; cutB.setAttribute('aria-pressed', String(cutOn)); pxRoot.classList.toggle('cut', cutOn); cutB.textContent = cutOn ? '← กลับไปวาด' : 'ตัดชิ้น · ขยับ'; requestAnimationFrame(fitNow); } }, 'ตัดชิ้น · ขยับ');""")

# 2) the new assembly
old_start = "  $('dlgBody').replaceChildren(\n    h('div', { class: 'row' }, titleEl,"
i = s.index(old_start); j = s.index("      dsBox), skBig);\n", i) + len("      dsBox), skBig);\n")
new = r"""  // ---- s364c sample layout: header · tool rail | option bar / canvas / view bar | colours + layers | (ทำตามขั้น, hidden by default, remembered)
  let dsOn = false; try { dsOn = localStorage.getItem('pxedSteps') === '1'; } catch { /* storage off */ }
  const dsSw = h('button', { class: 'switch', role: 'switch', title: 'แผงทำตามขั้น (จำไว้ทุกครั้งที่เปิด)', onclick: () => { dsOn = !dsOn; try { localStorage.setItem('pxedSteps', dsOn ? '1' : '0'); } catch { /* storage off */ } dsShow(); } }, h('span', { class: 'knob' }), 'ทำตามขั้น');
  function dsShow() { dsBox.hidden = !dsOn; pxRoot.classList.toggle('ds-on', dsOn); dsSw.classList.toggle('is-on', dsOn); dsSw.setAttribute('aria-checked', String(dsOn)); }
  titleEl.title = 'หันตามที่เห็นในขั้นภาพนิ่ง · บันทึกเป็นรอบใหม่ ภาพเดิมยังอยู่';
  const cutTools = h('span', { class: 'row nowrap pxed-cuttools' }, h('span', { class: 'seg' }, h('button', { class: 'on' }, 'ดู'), h('button', {}, 'ระบายใส่ชิ้น'), h('button', {}, 'ตั้งจุดหมุน')), h('span', { class: 'lbl' }, 'หัวแปรง'), h('span', { class: 'seg' }, h('button', { class: 'on' }, '1'), h('button', {}, '2'), h('button', {}, '3')), h('span', { class: 'small dim' }, 'ระบาย = เลือกชิ้นทางขวาก่อน แล้วลากบนภาพ (ทำบนเฟรม 1)'));
  function fitNow() { const st = stageEl, cs = getComputedStyle(st), padX = parseFloat(cs.paddingLeft) + parseFloat(cs.paddingRight) + 4, padY = parseFloat(cs.paddingTop) + parseFloat(cs.paddingBottom) + 4; const nz = Math.min(16, Math.floor(Math.min((st.clientWidth - padX) / W, (st.clientHeight - padY) / H))); if (dlg.open && nz >= 2 && nz !== z) { z = nz; syncUi(); paint(); } }
  const PARTS = [['หัว', '#e8843c', 304], ['ตัว', '#d05a78', 633], ['ขา 3', '#e0574f', 63], ['ขา 2', '#8cb4f0', 119], ['ขา 1', '#e9b949', 54], ['หาง', '#6cc79a', 50]];
  const cutSide = h('div', { class: 'pxed-cutside' },
    h('div', { class: 'lbl' }, 'ชิ้นส่วน'), h('p', { class: 'small dim', style: 'margin:0' }, 'บนสุด = อยู่หน้าสุด · Claude เดาไว้ แก้ได้'),
    h('div', { class: 'pxed-parts' }, ...PARTS.map(([n, c, px], k) => h('div', { class: 'pxed-part' + (k === 1 ? ' on' : '') }, h('i', { style: `background:${c}` }), h('span', {}, n), h('span', { class: 'small dim sp' }, px + ' px'), h('button', { 'aria-label': 'เลื่อนขึ้น' }, '▲'), h('button', { 'aria-label': 'เลื่อนลง' }, '▼')))),
    h('button', {}, '+ ชิ้นใหม่'),
    h('div', { class: 'lbl' }, 'เติมรู'), h('button', { class: 'switch is-on', role: 'switch' }, h('span', { class: 'knob' }), 'เติมรูอัตโนมัติ'), h('button', { class: 'switch is-on', role: 'switch' }, h('span', { class: 'knob' }), 'โชว์จุดที่เติม'),
    h('details', {}, h('summary', {}, 'เพิ่มเติม'), h('button', {}, 'ดาวน์โหลด rig.json'), h('button', {}, 'กลับไปค่าที่เดา')));
  const FR = 8, vals = [[0, 0, 0, 0, -1, -1, -1, -1], [0, 0, 0, 0, -1, -1, -1, -1], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, -1, -1, -1, -1]];
  const cutTime = h('div', { class: 'pxed-cuttime', 'aria-label': 'ท่าแต่ละเฟรม' },
    h('div', { class: 'row nowrap' }, h('button', { class: 'primary' }, '▶ เล่น'), h('span', { class: 'small dim' }, 'เฟรม 1/8'), h('span', { class: 'sp' }),
      h('span', { class: 'seg' }, h('button', { class: 'on' }, 'ขึ้น-ลง'), h('button', {}, 'ซ้าย-ขวา'), h('button', {}, 'หมุน °')), h('span', { class: 'sp' }),
      h('label', { class: 'small' }, h('input', { type: 'checkbox', checked: true }), ' ไป-กลับ'), h('span', { class: 'small dim' }, '150 ms · 8 เฟรม')),
    h('table', { class: 'pxed-cuttab' }, h('tr', {}, h('th', {}, 'ชิ้น \\ เฟรม'), ...Array.from({ length: FR }, (_, k) => h('th', {}, k ? String(k + 1) : '1 ★'))),
      ...PARTS.map(([n, c], r) => h('tr', {}, h('th', {}, h('i', { style: `background:${c}` }), n), ...vals[r].map((v, k) => h('td', { class: k ? '' : 'lock' }, String(v)))))),
    h('div', { class: 'row nowrap small' }, h('b', {}, 'ตัวช่วยแกว่ง'), h('span', { class: 'dim' }, 'แถว ตัว · ระยะ −1 · ช้ากว่า 0 เฟรม'), h('button', {}, 'ใส่ในแถวนี้'), h('button', { class: 'ghost' }, 'ค่าเริ่มตามโน้ต HL-1')));
  const viewBar = h('div', { class: 'row pxed-viewbar' }, h('span', { class: 'lbl' }, 'ซูม'), zEl, zoomBtns, gridSw, greySw, h('span', { class: 'pxed-vsep' }), h('span', { class: 'lbl' }, 'พื้นหลัง'), bgSeg, h('span', { class: 'sp' }), posEl, swapSw);
  const optBar = h('div', { class: 'pxed-optbar' }, modeEl, moveRow, h('div', { class: 'row nowrap pxed-selrow' }, h('span', { class: 'lbl' }, 'ส่วนที่เลือก'), copyB, cutB2(copyB), pasteB, delB, noneB), floatRow, cutTools);
  function cutB2() { return cutB_; }
  const pxRoot = h('div', { class: 'pxed pxed-v2' + (dsOn ? ' ds-on' : '') },
    h('nav', { class: 'pxed-rail', 'aria-label': 'เครื่องมือ' }, toolSeg, h('span', { class: 'pxed-railsep' }), cutB),
    h('div', { class: 'pxed-main' }, frBar, tabSeg, pieceBar, optBar, pullBox, h('div', { class: 'pxed-stagerow' }, stageEl, skBox), viewBar, cutTime),
    h('div', { class: 'pxed-side' },
      h('div', { class: 'pxed-paintside' }, playBox,
        h('div', { class: 'row nowrap' }, curSw, curTxt, colIn),
        h('div', { class: 'lbl' }, 'สีในภาพ'), pal, spotBox,
        h('div', { class: 'row nowrap' }, h('span', { class: 'lbl' }, 'สีที่เพิ่มเอง'), h('span', { class: 'sp' }), addBtn), addBox, myPal,
        lyrBox, editSw, editBox),
      cutSide),
    dsBox);
  $('dlgBody').replaceChildren(
    h('div', { class: 'row nowrap pxed-head' }, titleEl, undoB, redoB, h('span', { class: 'sp' }), h('span', { class: 'small dim' }, 'แผงข้าง'), skSw, dsSw, h('span', { class: 'pxed-vsep' }), saveB, closeB),
    pxRoot, skBig);
  dsShow();
"""
s = s[:i] + new + s[j:]
# the selection "cut" button is named cutB in the original code; keep its own name, give ours another
s = s.replace("copyB, cutB2(copyB), pasteB", "copyB, cutB_, pasteB")
s = s.replace("  function cutB2() { return cutB_; }\n", "")
assert s.count("const cutB = h('button', { class: 'pxed-cutb'") == 1
s = s.replace("const cutB = h('button', { class: 'pxed-cutb'", "const cutModeB = h('button', { class: 'pxed-cutb'")
s = s.replace("cutB.setAttribute('aria-pressed', String(cutOn)); pxRoot.classList.toggle('cut', cutOn); cutB.textContent", "cutModeB.setAttribute('aria-pressed', String(cutOn)); pxRoot.classList.toggle('cut', cutOn); cutModeB.textContent")
s = s.replace("h('span', { class: 'pxed-railsep' }), cutB)", "h('span', { class: 'pxed-railsep' }), cutModeB)")
s = s.replace("copyB, cutB_, pasteB", "copyB, cutB, pasteB")
# step-mode panel: the sketch switch moved to the header
rep("dsTabs, h('div', { class: 'ds-body' }, dsTitle, dsHint, dsMsg, dsAct, dsProp, dsExtra), ghostSw, skSw, dsNav);",
    "dsTabs, h('div', { class: 'ds-body' }, dsTitle, dsHint, dsMsg, dsAct, dsProp, dsExtra), ghostSw, dsNav);")
app.write_text(s, encoding='utf-8')

css.write_text(css.read_text(encoding='utf-8') + r"""
/* ---- s364c sample: pixel editor layout v2 (Aseprite / Pixaki order: tools left, canvas centre, colours + layers right, timeline under the canvas) */
.pxed-head { gap: 8px; align-items: center; }
.pxed-head h3 { margin-right: 6px; }
.pxed-vsep { width: 1px; align-self: stretch; background: var(--line); margin: 0 4px; }
.pxed.pxed-v2 { grid-template-columns: 112px minmax(0, 1fr) 280px; gap: 12px; }
.pxed.pxed-v2.ds-on { grid-template-columns: 112px minmax(0, 1fr) 280px 320px; }
.pxed-v2 .pxed-ds[hidden] { display: none; }
.pxed-rail { display: flex; flex-direction: column; gap: 6px; min-height: 0; overflow-y: auto; }
.pxed-rail > .seg { display: flex; flex-direction: column; gap: 4px; background: none; border: 0; padding: 0; }
.pxed-rail > .seg button { width: 100%; text-align: left; border-radius: 6px; padding: 8px 10px; font-size: 14px; }
.pxed-railsep { height: 1px; background: var(--line); margin: 4px 0; }
.pxed-cutb { width: 100%; text-align: left; padding: 8px 10px; border-radius: 6px; border: 1px dashed #ffd34d99; color: #ffd34d; background: none; }
.pxed-cutb[aria-pressed=true] { border-style: solid; background: #ffd34d1f; }
.pxed-optbar { display: flex; flex-wrap: wrap; gap: 6px 12px; align-items: center; min-height: 38px; padding: 4px 8px; border: 1px solid var(--line); border-radius: 8px; background: #ffffff08; }
.pxed-optbar .pxed-mode { padding: 4px 8px; }
.pxed-optbar .pxed-mode:empty { display: none; }
.pxed-optbar .pxed-selrow { gap: 6px; align-items: center; }
.pxed-optbar .pxed-selrow button { padding: 4px 10px; }
.pxed-viewbar { gap: 8px; align-items: center; flex-wrap: wrap; }
.pxed-viewbar > * { flex: none; white-space: nowrap; }
.pxed-v2.cut .pxed-mode { display: none; }
.pxed-cuttools { gap: 8px; align-items: center; }
.pxed-viewbar .seg button { padding-left: 8px; padding-right: 8px; font-size: 13px; }
.pxed-v2 .pxed-side { gap: 8px; }
.pxed-paintside, .pxed-cutside { display: flex; flex-direction: column; gap: 8px; }
.pxed-v2 .pxed-lyrbox { margin-top: 4px; }
/* cut-out mode: same canvas; paint tools fold away, parts list + timeline come in */
.pxed-cuttools, .pxed-cutside, .pxed-cuttime { display: none; }
.pxed-v2.cut .pxed-cuttools { display: flex; }
.pxed-v2.cut .pxed-cutside { display: flex; }
.pxed-v2.cut .pxed-cuttime { display: flex; }
.pxed-v2.cut .pxed-paintside, .pxed-v2.cut .pxed-selrow, .pxed-v2.cut .pxed-moverow, .pxed-v2.cut .pxed-float, .pxed-v2.cut .pxed-sk { display: none; }
.pxed-v2.cut .pxed-rail > .seg { opacity: .35; pointer-events: none; }
.pxed-cuttime { flex-direction: column; gap: 6px; padding: 8px; border: 1px solid #ffd34d66; border-radius: 8px; background: #ffd34d0a; }
.pxed-cuttime .row { gap: 8px; align-items: center; }
.pxed-cuttab { border-collapse: separate; border-spacing: 4px 3px; font-size: 13px; }
.pxed-cuttab th { font-weight: 500; text-align: left; white-space: nowrap; color: var(--dim, #9aa3ad); }
.pxed-cuttab th i, .pxed-part i { display: inline-block; width: 10px; height: 10px; border-radius: 2px; margin-right: 6px; }
.pxed-cuttab td { min-width: 38px; text-align: center; padding: 3px 0; border: 1px solid var(--line); border-radius: 5px; }
.pxed-cuttab td.lock { opacity: .45; }
.pxed-parts { display: flex; flex-direction: column; gap: 4px; }
.pxed-part { display: flex; align-items: center; gap: 6px; padding: 4px 6px; border: 1px solid var(--line); border-radius: 6px; }
.pxed-part.on { border-color: #8cc8ff; background: rgba(140,200,255,.12); }
.pxed-part button { padding: 2px 6px; min-width: 28px; }
.pxed-cutside details { display: flex; flex-direction: column; gap: 6px; }
@media (max-width: 1100px) { .pxed.pxed-v2, .pxed.pxed-v2.ds-on { grid-template-columns: 100px minmax(0, 1fr) 260px; } .pxed-v2 .pxed-ds { grid-column: 1 / -1; } }
@media (max-width: 900px) { .pxed.pxed-v2, .pxed.pxed-v2.ds-on { grid-template-columns: 1fr; } .pxed-rail > .seg { flex-direction: row; flex-wrap: wrap; } .pxed-rail > .seg button, .pxed-cutb { width: auto; } }
""", encoding='utf-8')
print('patched')
