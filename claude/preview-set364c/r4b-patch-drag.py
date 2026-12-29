# set 364d r4b (sample only): parts list = drag a row up/down by its ⋮⋮ grip; the ▲▼ buttons go (owner A2)
# usage: python -I r4b-patch-drag.py <asset-hub copy folder>   (run AFTER r4-patch-side.py)
import sys, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364d r4:' in s and 's364d r4b' not in s, 'run on an r4 copy, once'
old = """    h('div', { class: 'pxed-parts' }, ...PARTS.map(([n, c, px], k) => h('div', { class: 'pxed-part' + (k === 1 ? ' on' : '') }, h('i', { style: `background:${c}` }), h('span', {}, n), h('span', { class: 'small dim sp' }, px + ' px'), h('button', { 'aria-label': 'เลื่อนขึ้น' }, '▲'), h('button', { 'aria-label': 'เลื่อนลง' }, '▼')))),
    h('div', { class: 'pxed-cutopts' },"""
assert s.count(old) == 1
new = """    partsBox,
    h('div', { class: 'pxed-cutopts' },"""
s = s.replace(old, new)
pre = "  // s364d r4: tighter right panel in cut-out mode\n"
assert s.count(pre) == 1
s = s.replace(pre, pre + """  // s364d r4b: rows reorder by dragging the ⋮⋮ grip (pointer events: mouse, pen and touch alike)
  const partsBox = h('div', { class: 'pxed-parts' }, ...PARTS.map(([n, c, px], k) => h('div', { class: 'pxed-part' + (k === 1 ? ' on' : '') },
    h('span', { class: 'pxed-grip', title: 'ลากขึ้นลงเพื่อสลับลำดับ (บนสุด = อยู่หน้าสุด)', 'aria-label': 'ลากเพื่อสลับลำดับ' }, '⋮⋮'), h('i', { style: `background:${c}` }), h('span', {}, n), h('span', { class: 'small dim sp' }, px + ' px'))));
  partsBox.addEventListener('pointerdown', (e) => {
    const grip = e.target.closest('.pxed-grip'); if (!grip) return;
    const row = grip.parentElement; e.preventDefault(); row.classList.add('drag');
    const mv = (ev) => { const others = [...partsBox.children].filter((r) => r !== row); const after = others.find((r) => { const b = r.getBoundingClientRect(); return ev.clientY < b.top + b.height / 2; }); partsBox.insertBefore(row, after || null); };
    const up = () => { row.classList.remove('drag'); window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); window.removeEventListener('pointercancel', up); };
    window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up); window.addEventListener('pointercancel', up);
  });
""")
app.write_text(s, encoding='utf-8')
css.write_text(css.read_text(encoding='utf-8') + r"""
/* ---- s364d r4b: drag grip instead of ▲▼ */
.pxed-grip { cursor: grab; touch-action: none; user-select: none; color: var(--dim); padding: 0 4px; letter-spacing: -3px; font-size: 14px; }
.pxed-part { min-height: 30px; }
.pxed-part.drag { border-color: #ffd34d; background: #ffd34d1f; cursor: grabbing; }
""", encoding='utf-8')
print('patched r4b')
