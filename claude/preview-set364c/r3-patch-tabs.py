# set 364d r3 (sample only): the lone "ภาพจริง" tab hides; the tab row shows only while a copied piece is open (owner A1)
# usage: python -I r3-patch-tabs.py <asset-hub copy folder>   (run AFTER r2-patch-fold.py)
import sys, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364d sample' in s and 's364d r3' not in s, 'run on an r2 copy, once'
old = "    pieceTab.hidden = !docs.piece;"
assert s.count(old) == 1
s = s.replace(old, "    pieceTab.hidden = !docs.piece; tabSeg.hidden = !docs.piece; // s364d r3: one tab = no tab row")
app.write_text(s, encoding='utf-8')
css.write_text(css.read_text(encoding='utf-8') + "\n/* ---- s364d r3: tab row only with 2 tabs */\n.pxed-tabs[hidden] { display: none; }\n", encoding='utf-8')
print('patched r3')
