# set 364d r2 (sample only): cut-out mode — the parts x frames table folds away (owner A1 B1)
# usage: python -I r2-patch-fold.py <asset-hub copy folder>   (run AFTER r1-patch-layout.py)
# A1: a "ตาราง" switch in the player row; closed = only the player row stays, the canvas refits bigger
# B1: closed the first time, then remembered (localStorage pxedCutTab, same as pxedSteps)
import sys, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364c sample' in s and 's364d' not in s, 'run on an r1 copy, once'

def rep(old, new):
    global s
    assert s.count(old) == 1, (s.count(old), old[:80])
    s = s.replace(old, new)

# 1) the switch, built before the timeline
rep("  const cutTime = h('div', { class: 'pxed-cuttime', 'aria-label': 'ท่าแต่ละเฟรม' },",
    """  // s364d sample: the table folds (owner A1), closed at first + remembered (B1)
  let tabOn = false; try { tabOn = localStorage.getItem('pxedCutTab') === '1'; } catch { /* storage off */ }
  const tabSw = h('button', { class: 'switch pxed-tabsw', role: 'switch', title: 'ตารางค่าของแต่ละชิ้นในแต่ละเฟรม (จำไว้ทุกครั้งที่เปิด)', onclick: () => { tabOn = !tabOn; try { localStorage.setItem('pxedCutTab', tabOn ? '1' : '0'); } catch { /* storage off */ } tabShow(); requestAnimationFrame(fitNow); } }, h('span', { class: 'knob' }), 'ตาราง ชิ้น × เฟรม');
  const cutFold = h('div', { class: 'pxed-cutfold' });
  function tabShow() { tabSw.classList.toggle('is-on', tabOn); tabSw.setAttribute('aria-checked', String(tabOn)); cutFold.hidden = !tabOn; }
  const cutTime = h('div', { class: 'pxed-cuttime', 'aria-label': 'ท่าแต่ละเฟรม' },""")
# 2) player row gets the switch at its right end (after ไป-กลับ / speed)
rep("h('span', { class: 'small dim' }, '150 ms · 8 เฟรม')),",
    "h('span', { class: 'small dim' }, '150 ms · 8 เฟรม'), h('span', { class: 'pxed-vsep' }), tabSw),")
# 3) table + swing helper go inside the fold
rep("    h('table', { class: 'pxed-cuttab' },", "    cutFold);\n  cutFold.append(\n    h('table', { class: 'pxed-cuttab' },")
rep("h('button', { class: 'ghost' }, 'ค่าเริ่มตามโน้ต HL-1')));",
    "h('button', { class: 'ghost' }, 'ค่าเริ่มตามโน้ต HL-1')));\n  tabShow();")
app.write_text(s, encoding='utf-8')

css.write_text(css.read_text(encoding='utf-8') + r"""
/* ---- s364d sample: the cut-out table folds away (owner A1 B1) */
.pxed-cutfold { display: flex; flex-direction: column; gap: 6px; }
.pxed-cutfold[hidden] { display: none; }
.pxed-tabsw { white-space: nowrap; }
""", encoding='utf-8')
print('patched r2')
