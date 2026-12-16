# set 364i: the real hub port of the cut-out mode = rounds r1-r8 (owner OK) minus the r7 auto-guess (owner B2)
# C1 "กลับไปค่าที่เดา" -> "ล้างทั้งหมด" (every pixel back to ตัว, pivots + table 0, undoable) · D1 HL-1 note preset + its button gone
# E1 new parts keep the names "ชิ้น N" · "หัวอยู่อีกด้าน" gone (guess only) · state key 'pxedCut:<item>:<round>:<frame|s>'
# usage (on a copy of tools/asset-hub that already had r1..r8 applied): python -I r9-port.py <asset-hub folder>
import sys, re, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364g r8' in s and 'pxedCut:' not in s, 'run on an r8 copy, once'

def rep(old, new, n=1):
    global s
    assert s.count(old) == n, (s.count(old), old[:90])
    s = s.replace(old, new)

# 1) no guess: a new picture starts as one part "ตัว" (B2)
i = s.index("    // s364g r7: JS port of preview-set364b/guess.py")
j = s.index("    const COLS = [", i)
s = s[:i] + (
    "    // every pixel of a new picture starts as one part \"ตัว\" (id 1); the owner paints the other parts (owner B2, set 364i: no auto-guess)\n"
    "    function allBody(side) { return { labels: Array.from(PX, (v) => (v ? 1 : 0)), names: { 1: 'ตัว' }, side }; }\n"
) + s[j:]
rep("guessParts(", "allBody(", 3)  # open() + reset + the side button (removed below)
# 2) HL-1 note preset + its button gone (D1)
i = s.index("    function preset(S) {"); j = s.index("    function fresh() {", i); s = s[:i] + s[j:]
rep("      if (PIC && PIC.hl1) preset(S); // C1: only HL-1 starts from its idle note, the rest from 0\n", "")
rep(", h('button', {}, 'ใส่ในแถวนี้'), h('button', { class: 'ghost' }, 'ค่าเริ่มตามโน้ต HL-1')));", ", h('button', {}, 'ใส่ในแถวนี้')));")
rep("[wvGo, wvPre] = wvRow.querySelectorAll('button');", "[wvGo] = wvRow.querySelectorAll('button');")
rep("    wvPre.onclick = () => { preset(S); changed(); };\n", "")
# 3) reset = ล้างทั้งหมด (C1); "หัวอยู่อีกด้าน" gone
rep("h('button', { class: 'pxed-mini' }, 'กลับไปค่าที่เดา')", "h('button', { class: 'pxed-mini', title: 'ทุกพิกเซลกลับเป็น \"ตัว\" จุดหมุนและตารางกลับเป็น 0 (ย้อนได้ Ctrl+Z)' }, 'ล้างทั้งหมด')")
rep("if (!confirm('ล้างทุกอย่างกลับเป็นค่าที่ Claude เดา? (ชิ้น จุดหมุน ตาราง)')) return;", "if (!confirm('ล้างทั้งหมด? ทุกพิกเซลกลับเป็น \"ตัว\" จุดหมุนและตารางกลับเป็น 0 (ย้อนได้ Ctrl+Z)')) return;")
i = s.index("    const sideB = h('button', { class: 'pxed-mini'"); j = s.index("\n", s.index("    sideB.onclick = ", i)) + 1; s = s[:i] + s[j:]
# 4) texts + state key; the sample-only carry-over of the r5/r6 HL-1 state goes
rep("'บนสุด = อยู่หน้าสุด · Claude เดาไว้ แก้ได้'", "'บนสุด = อยู่หน้าสุด · เริ่มทั้งภาพเป็น \"ตัว\" · กด + ชิ้นใหม่ แล้วระบาย'")
rep("      if (!S && pic.oldKey) { const k = KEY; KEY = pic.oldKey; S = load(); KEY = k; if (S) S.side = 0; } // r5/r6 HL-1 work in this browser carries over\n", "")
rep("key: 's364g:' + it.id", "key: 'pxedCut:' + it.id")
rep(", oldKey: it.id === 'HL-1' && r.form === 3 && !fr ? 's364e-hl1' : '', ", ", ")
rep(", hl1: it.id === 'HL-1' }", " }")
# 5) layout placeholders of r1 (the engine fills the list + table) -> empty
s = re.sub(r"  const PARTS = \[\['หัว'[^\n]*\n", "  const PARTS = []; // filled by the cut engine (drawParts)\n", s, count=1)
s = re.sub(r"  const FR = 8, vals = \[\[[^\n]*\n", "  const FR = 8, vals = []; // filled by the cut engine (drawTable)\n", s, count=1)
assert "['หัว', '#e8843c'" not in s
# 6) comments: sample markers -> set 364
rep("  // s364c sample: cut-out mode = same canvas, other panels (placeholders until the real build)\n", "  // set 364 cut-out mode (ตัดชิ้น · ขยับ) = same dialog, own canvas + panels; engine = CUT below\n")
rep("  // ---- s364e r5 (sample only): the real cut-out engine of set 364b inside the new layout (owner A3 B1 C1)\n"
    "  // own canvas over the stage (the editor's canvas hides in cut mode) · HL-1 form 3 ★ + guessed parts embedded · state in localStorage 's364e-hl1'\n",
    "  // ---- set 364 cut-out engine (samples 364b-364g r1-r8, port 364i): own canvas over the stage (the editor's canvas hides in cut mode)\n"
    "  // picture = the one open in the editor (CUT.open) · state per picture in localStorage 'pxedCut:<item>:<round>:<frame|s>'\n")
rep("    // s364g r7: the picture open in the editor (CUT.open) — parts guessed per picture, state per picture\n", "    // the picture open in the editor (CUT.open), its state per picture\n")
s = re.sub(r"// -*\s*s364[a-z](?: sample)?(?: r\d+b?)?(?: \(sample only\))?:? ?", "// set 364: ", s)
s = re.sub(r"// s364[a-z] r\d+b?", "// set 364", s)
assert 's364' not in s, [m.start() for m in re.finditer('s364', s)][:5]
assert 'guessParts' not in s and 'preset(' not in s and 'sideB' not in s and 'HL-1 idle note' not in s
app.write_text(s, encoding='utf-8')

c = css.read_text(encoding='utf-8')
c = re.sub(r"/\* ---- s364[a-z](?: sample)?(?: r\d+b?)?:? ", "/* ---- set 364 ", c)
assert 's364' not in c
css.write_text(c, encoding='utf-8')
print('ported r9')
