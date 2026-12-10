# set 337 r8: put the 2-layer plates (r7) into gui327 p1_shop.
# ShopPlate / OddsTag keep their node (now the BORDER picture); a new NineFrame sibling <name>Fill is inserted right
# before each (= drawn behind) with the same rect / grow / margins and the FILL picture.
# Usage: python s337_put_split.py <gui327> <r7 folder>
import re
import shutil
import sys

G, R7 = sys.argv[1], sys.argv[2]
UI = G + "/data/ui_shop/"
TSCN = G + "/scenes/s333_parts/p1_shop.tscn"
shutil.copy(TSCN, TSCN + ".bak-s337b")
t = open(TSCN, encoding="utf-8").read()

imp = open(UI + "plate_d1_shop.png.import", encoding="utf-8").read()
imp = re.sub(r'uid="[^"]+"\n', "", imp)
imp = re.sub(r'\npath="[^"]+"', "", imp)
imp = re.sub(r'\ndest_files=\[[^\]]*\]', "", imp)
assert "mipmaps/generate=true" in imp

for node, key, old_id in (("ShopPlate", "shop", "3_s337d1p"), ("OddsTag", "odds", "3_s337d1o")):
    ids = {}
    for part in ("border", "fill"):
        fn = "plate_d1_%s_%s.png" % (key, part)
        shutil.copy("%s/%s_%s.png" % (R7, key, part), UI + fn)
        open(UI + fn + ".import", "w", encoding="utf-8").write(imp.replace("plate_d1_shop.png", fn))
        ids[part] = "3_s337%s%s" % (key[0], part[0])
        line = '[ext_resource type="Texture2D" path="res://data/ui_shop/%s" id="%s"]\n' % (fn, ids[part])
        anchor = re.search(r'\[ext_resource [^\n]*id="%s"\]\n' % old_id, t)
        assert anchor, old_id
        t = t[:anchor.end()] + line + t[anchor.end():]
    m = re.search(r'\[node name="%s"[^\n]*\n.*?(?=\n\[)' % node, t, re.S)
    assert m, node
    blk = m.group(0)
    border = blk.replace('ExtResource("%s")' % old_id, 'ExtResource("%s")' % ids["border"])
    assert border != blk
    fill = border.replace('ExtResource("%s")' % ids["border"], 'ExtResource("%s")' % ids["fill"])
    fill = fill.replace('[node name="%s"' % node, '[node name="%sFill"' % node, 1)
    fill = re.sub(r" unique_id=\d+", "", fill, count=1)
    t = t[:m.start()] + fill + "\n\n" + border + t[m.end():]
    print(node, "-> border", ids["border"], "+ new", node + "Fill", ids["fill"])
t = re.sub(r"load_steps=(\d+)", lambda m: "load_steps=%d" % (int(m.group(1)) + 4), t, count=1)
open(TSCN, "w", encoding="utf-8", newline="\n").write(t)
print("backup", TSCN + ".bak-s337b")
