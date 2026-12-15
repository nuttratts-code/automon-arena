# set 364f r6 (sample only): cut-out mode gets ✕ delete part + its own undo / redo (owner A1 B1 C1 D1)
# B1 ✕ at the end of each parts-list row ('ตัว' has none) · C1 the deleted part's pixels go back to 'ตัว'
# D1 undo covers everything in cut mode (paint, pivot, table values, row order, add / delete part, fill switch, ping-pong, swing helper, reset);
#    while cut mode is on the header ย้อน / ทำซ้ำ + Ctrl+Z / Ctrl+Y work on the cut history; back in paint mode they work on the drawing again
# usage: python -I r6-patch-undo.py <asset-hub copy folder>   (run AFTER r5-patch-real.py)
import sys, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364e r5' in s and 's364f r6' not in s, 'run on an r5 copy, once'

def rep(old, new):
    global s
    assert s.count(old) == 1, (s.count(old), old[:80])
    s = s.replace(old, new)

# 1) cut history: one snapshot per finished change (a paint stroke = one step); view-only state (tint switch, value tab) is not in it
rep("    const save = () => { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch { /* storage off */ } };\n",
    "    const save = () => { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch { /* storage off */ } };\n"
    "    // s364f r6: cut-mode undo / redo (D1) — in memory, starts again when the editor opens\n"
    "    const UK = ['labels', 'parts', 'table', 'N', 'ms', 'pp', 'hold', 'fill', 'sel'];\n"
    "    const snap = () => JSON.stringify(UK.map((k) => S[k]));\n"
    "    let hist = [snap()], hpos = 0;\n"
    "    function commit() { const c = snap(); if (c === hist[hpos]) return; hist = hist.slice(0, hpos + 1); hist.push(c); if (hist.length > 200) hist.shift(); hpos = hist.length - 1; }\n"
    "    function goHist(d) {\n"
    "      const n = hpos + d; if (n < 0 || n >= hist.length) return;\n"
    "      stop(); hpos = n; const a = JSON.parse(hist[n]); UK.forEach((k, i) => { S[k] = a[i]; });\n"
    "      if (fcur >= S.N) fcur = 0; ppIn.checked = !!S.pp; swSync(); save(); rebuild(); drawParts(); drawTable(); draw(); syncUi();\n"
    "    }\n")
# 2) every finished change = one history step; header buttons refresh
rep("    function changed() { save(); rebuild(); drawParts(); drawTable(); draw(); }\n",
    "    function changed() { save(); commit(); rebuild(); drawParts(); drawTable(); draw(); syncUi(); }\n")
rep("    ppIn.onchange = () => { S.pp = ppIn.checked; save(); };\n",
    "    ppIn.onchange = () => { S.pp = ppIn.checked; save(); commit(); syncUi(); };\n")
# 3) B1 ✕ at the row end (not on 'ตัว' = id 1) · C1 pixels go back to 'ตัว'
rep("        h('span', { class: 'small dim sp' }, (n[p.id] || 0) + ' px' + (p.pivot ? ' · หมุนตั้งเอง' : '')))));\n",
    "        h('span', { class: 'small dim sp' }, (n[p.id] || 0) + ' px' + (p.pivot ? ' · หมุนตั้งเอง' : '')),\n"
    "        p.id === 1 ? h('span', { class: 'pxed-delgap' }) : h('button', { class: 'ghost pxed-del', title: 'ลบชิ้นนี้ · พิกเซลกลับไปเป็นของ \"ตัว\" (ย้อนได้ Ctrl+Z)', 'aria-label': 'ลบชิ้น ' + p.name, onclick: (e) => { e.stopPropagation(); delPart(p.id); } }, '✕'))));\n"
    "    }\n"
    "    function delPart(id) {\n"
    "      stop(); for (let i = 0; i < S.labels.length; i++) if (S.labels[i] === id) S.labels[i] = 1;\n"
    "      S.parts = S.parts.filter((p) => p.id !== id); delete S.table[id]; if (S.sel === id) S.sel = 1; changed();\n")
# 4) expose history to the editor
rep("    return { W: CW, H: CH, draw, stop };\n",
    "    return { W: CW, H: CH, draw, stop, undo: () => goHist(-1), redo: () => goHist(1), canU: () => hpos > 0, canR: () => hpos < hist.length - 1 };\n")
# 5) the editor's undo / redo (header buttons + Ctrl+Z / Y) go to the cut history while cut mode is on
rep("  function undo() { if (float) { cancelFloat(); return; }", "  function undo() { if (cutOn) { CUT.undo(); return; } if (float) { cancelFloat(); return; }")
rep("  function redo() { if (float) commitFloat();", "  function redo() { if (cutOn) { CUT.redo(); return; } if (float) commitFloat();")
rep("undoB.disabled = !undoS.length; redoB.disabled = !redoS.length;",
    "undoB.disabled = cutOn ? !CUT.canU() : !undoS.length; redoB.disabled = cutOn ? !CUT.canR() : !redoS.length;")
rep("if (!cutOn) CUT.stop(); requestAnimationFrame(fitNow);", "if (!cutOn) CUT.stop(); syncUi(); requestAnimationFrame(fitNow);")
app.write_text(s, encoding='utf-8')

css.write_text(css.read_text(encoding='utf-8') + r"""
/* ---- s364f r6: ✕ delete part at the row end */
.pxed-part .pxed-del { min-width: 22px; width: 22px; height: 22px; padding: 0; font-size: 12px; line-height: 1; color: var(--dim, #9aa); border-color: transparent; background: transparent; }
.pxed-part .pxed-del:hover, .pxed-part .pxed-del:focus-visible { color: #ff8a80; border-color: #ff8a8066; background: #ff8a801a; }
.pxed-part .pxed-delgap { display: inline-block; width: 22px; }
""", encoding='utf-8')
print('patched r6')
