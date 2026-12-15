# set 364e r5 (sample only): the cut-out mode becomes real (owner A3 B1 C1)
# parts move on ▶ from the table values · table rows follow the parts-list order · ระบายใส่ชิ้น / ตั้งจุดหมุน work
# picture = HL-1 form 3 ★ + the parts guessed in set 364b (embedded) · first values = the HL-1 idle note
# usage: python -I r5-patch-real.py <asset-hub copy folder> <HL-1 f3 star.png> <guess-hl1.json>   (run AFTER r4b-patch-drag.py)
import sys, json, pathlib
from PIL import Image
root = pathlib.Path(sys.argv[1]); star, guess = sys.argv[2], sys.argv[3]
here = pathlib.Path(__file__).resolve().parent
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364d r4b' in s and 's364e r5' not in s, 'run on an r4b copy, once'

def rep(old, new):
    global s
    assert s.count(old) == 1, (s.count(old), old[:80])
    s = s.replace(old, new)

im = Image.open(star).convert('RGBA'); w, hh = im.size
g = json.load(open(guess, encoding='utf-8'))
assert g['w'] == w and g['h'] == hh, 'guess does not match the star size'
data = {'w': w, 'h': hh, 'px': [(r << 24 | gg << 16 | b << 8 | a) if a else 0 for (r, gg, b, a) in im.getdata()], 'labels': g['labels'], 'names': g['names']}
eng = (here / 'r5-cut.js').read_text(encoding='utf-8')
assert '/*DATA*/null' in eng
eng = eng.replace('/*DATA*/null', json.dumps(data, ensure_ascii=False, separators=(',', ':')))

# 1) the engine runs right after the layout is assembled (every placeholder exists by then)
rep("    pxRoot, skBig);\n  dsShow();\n", "    pxRoot, skBig);\n  dsShow();\n" + eng)
# 2) zoom fits the cut picture while cut mode is on; the cut canvas redraws on every fit / zoom
rep("Math.floor(Math.min((st.clientWidth - padX) / W, (st.clientHeight - padY) / H))); if (dlg.open && nz >= 2 && nz !== z) { z = nz; syncUi(); paint(); } }",
    "Math.floor(Math.min((st.clientWidth - padX) / (cutOn ? CUT.W : W), (st.clientHeight - padY) / (cutOn ? CUT.H : H)))); if (dlg.open && nz >= 2 && nz !== z) { z = nz; syncUi(); paint(); } if (cutOn) CUT.draw(); }")
rep("  function paint() {\n    cv.width = ov.width", "  function paint() {\n    if (cutOn) CUT.draw(); // s364e r5\n    cv.width = ov.width")
# 3) leaving cut mode stops the player
rep("cutModeB.textContent = cutOn ? '← กลับไปวาด' : 'ตัดชิ้น · ขยับ'; requestAnimationFrame(fitNow);",
    "cutModeB.textContent = cutOn ? '← กลับไปวาด' : 'ตัดชิ้น · ขยับ'; if (!cutOn) CUT.stop(); requestAnimationFrame(fitNow);")
app.write_text(s, encoding='utf-8')

css.write_text(css.read_text(encoding='utf-8') + r"""
/* ---- s364e r5: real cut-out mode (own canvas, live table, swing helper boxes) */
.pxed-cut-cv { display: none; image-rendering: pixelated; touch-action: none; cursor: crosshair; }
.pxed-v2.cut .pxed-cut-cv { display: block; }
.pxed-v2.cut .pxed-cv, .pxed-v2.cut .pxed-ov { display: none; }
.pxed-cuttab td { padding: 0; }
.pxed-cuttab td input { width: 44px; padding: 3px 0; background: transparent; border: 0; color: inherit; text-align: center; font: inherit; }
.pxed-cuttab td.lock input { opacity: .7; }
.pxed-cuttab td.cur, .pxed-cuttab th.cur { box-shadow: inset 0 0 0 1px #ffd34d; }
.pxed-cuttab th.cur { color: #ffd34d; }
.pxed-cuttab th.pxed-fh, .pxed-cuttab th.pxed-rowh { cursor: pointer; }
.pxed-cuttab tr.sel th.pxed-rowh { color: #8cc8ff; }
.pxed-cuttab tr.sel td { border-color: #8cc8ff66; }
.pxed-wv { gap: 6px; align-items: center; }
.pxed-wvin { width: 56px; padding: 2px 4px; }
""", encoding='utf-8')
print('patched r5')
