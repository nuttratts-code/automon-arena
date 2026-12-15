# set 364d r4 (sample only): cut-out mode right panel tighter (owner A1)
# parts rows lower (one line, small arrows) · "+ ชิ้นใหม่" moves up beside the "ชิ้นส่วน" label
# เติมรู switches + the เพิ่มเติม buttons become one box "เติมรู · อื่นๆ" (no fold-out)
# usage: python -I r4-patch-side.py <asset-hub copy folder>   (run AFTER r3-patch-tabs.py)
import sys, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364d r3' in s and 's364d r4' not in s, 'run on an r3 copy, once'
i = s.index("  const cutSide = h('div', { class: 'pxed-cutside' },")
j = s.index("'กลับไปค่าที่เดา')));\n", i) + len("'กลับไปค่าที่เดา')));\n")
new = """  // s364d r4: tighter right panel in cut-out mode
  const cutSide = h('div', { class: 'pxed-cutside' },
    h('div', { class: 'row nowrap pxed-cuthead' }, h('span', { class: 'lbl' }, 'ชิ้นส่วน'), h('span', { class: 'sp' }), h('button', { class: 'pxed-mini' }, '+ ชิ้นใหม่')),
    h('p', { class: 'small dim', style: 'margin:0' }, 'บนสุด = อยู่หน้าสุด · Claude เดาไว้ แก้ได้'),
    h('div', { class: 'pxed-parts' }, ...PARTS.map(([n, c, px], k) => h('div', { class: 'pxed-part' + (k === 1 ? ' on' : '') }, h('i', { style: `background:${c}` }), h('span', {}, n), h('span', { class: 'small dim sp' }, px + ' px'), h('button', { 'aria-label': 'เลื่อนขึ้น' }, '▲'), h('button', { 'aria-label': 'เลื่อนลง' }, '▼')))),
    h('div', { class: 'pxed-cutopts' }, h('div', { class: 'lbl' }, 'เติมรู · อื่นๆ'),
      h('button', { class: 'switch is-on', role: 'switch' }, h('span', { class: 'knob' }), 'เติมรูอัตโนมัติ'), h('button', { class: 'switch is-on', role: 'switch' }, h('span', { class: 'knob' }), 'โชว์จุดที่เติม'),
      h('div', { class: 'row nowrap' }, h('button', { class: 'pxed-mini' }, 'ดาวน์โหลด rig.json'), h('button', { class: 'pxed-mini' }, 'กลับไปค่าที่เดา'))));
"""
s = s[:i] + new + s[j:]
app.write_text(s, encoding='utf-8')
css.write_text(css.read_text(encoding='utf-8') + r"""
/* ---- s364d r4: tighter cut-out right panel */
.pxed-cuthead { align-items: center; }
.pxed-mini { padding: 3px 10px; font-size: 13px; }
.pxed-parts { gap: 2px; }
.pxed-part { padding: 2px 6px; min-height: 28px; font-size: 14px; }
.pxed-part button { padding: 0 6px; min-width: 24px; height: 22px; font-size: 11px; line-height: 1; }
.pxed-cutopts { display: flex; flex-direction: column; gap: 6px; padding: 8px; border: 1px solid var(--line); border-radius: 8px; margin-top: 4px; }
.pxed-cutopts .switch { padding: 4px 8px; }
.pxed-cutopts .row { gap: 6px; flex-wrap: wrap; }
""", encoding='utf-8')
print('patched r4')
