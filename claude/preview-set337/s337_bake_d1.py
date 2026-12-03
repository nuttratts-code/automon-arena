# set 337 r5: bake D1 textures for the gui327 p1_shop ShopPlate + OddsTag and point the scene at them.
# Texture = 9-slice of plate_fill90_s336z.png at 2x the DRAWN size (rect + grow) on 1920x1080, mipmaps on.
# Scene: margin_px = corner px in the new texture, corner_scale keeps the same on-screen corner (80 x old cs).
# Usage: python s337_bake_d1.py <gui327 folder>
import re
import shutil
import sys

sys.argv = [sys.argv[0], sys.argv[1] + "/data/ui_shop/plate_fill90_s336z.png", "unused.png", sys.argv[1]]
G = sys.argv[3]
code = open(__file__.replace("s337_bake_d1.py", "s337_d1.py"), encoding="utf-8").read().split("def font(")[0]
exec(code)  # src, nine(), premul/unpremul, UI2PX

TSCN = G + "/scenes/s333_parts/p1_shop.tscn"
t = open(TSCN, encoding="utf-8").read()
shutil.copy(TSCN, TSCN + ".bak-s337")

IMPORT = open(G + "/data/ui_shop/plate_fill90_s336z.png.import", encoding="utf-8").read()
IMPORT = re.sub(r'uid="[^"]+"\n', "", IMPORT)
IMPORT = re.sub(r'\npath="[^"]+"', "", IMPORT)
IMPORT = re.sub(r'\ndest_files=\[[^\]]*\]', "", IMPORT)
IMPORT = IMPORT.replace("mipmaps/generate=false", "mipmaps/generate=true")


def blk(name):
    m = re.search(r'\[node name="%s"[^\n]*\n(.*?)(?=\n\[)' % name, t, re.S)
    assert m, name
    return m


def num(b, k, d=0.0):
    m = re.search(r"\n%s = ([-\d.e]+)" % k, "\n" + b)
    return float(m.group(1)) if m else d


for node, old_id, new_id, fname in (("ShopPlate", "3_s336z90", "3_s337d1p", "plate_d1_shop.png"),
                                    ("OddsTag", "3_s336z97", "3_s337d1o", "plate_d1_odds.png")):
    m = blk(node)
    b = m.group(1)
    w = num(b, "offset_right") - num(b, "offset_left") + num(b, "grow_left") + num(b, "grow_right")
    h = num(b, "offset_bottom") - num(b, "offset_top") + num(b, "grow_top") + num(b, "grow_bottom")
    cs = num(b, "corner_scale")
    k2 = cs * UI2PX * 2
    W2, H2 = round(w * UI2PX * 2), round(h * UI2PX * 2)
    tex = nine(W2, H2, k2, Image.LANCZOS)
    tex.save(G + "/data/ui_shop/" + fname)
    open(G + "/data/ui_shop/" + fname + ".import", "w", encoding="utf-8").write(
        IMPORT.replace("plate_fill90_s336z.png", fname))
    mpx = max(1, round(80 * k2))
    new_cs = 80 * cs / mpx
    nb = b.replace('texture = ExtResource("%s")' % old_id, 'texture = ExtResource("%s")' % new_id)
    assert nb != b, node
    nb = re.sub(r"margin_px = [\d.]+", "margin_px = %d.0" % mpx, nb)
    nb = re.sub(r"corner_scale = [\d.]+", "corner_scale = %.5f" % new_cs, nb)
    t = t[:m.start(1)] + nb + t[m.end(1):]
    line = '[ext_resource type="Texture2D" path="res://data/ui_shop/%s" id="%s"]\n' % (fname, new_id)
    anchor = '[ext_resource type="Texture2D" path="res://data/ui_shop/plate_fill97_s336z.png" id="3_s336z97"]\n'
    assert anchor in t
    t = t.replace(anchor, anchor + line, 1)
    print(node, "drawn %.2f x %.2f UI" % (w, h), "tex", W2, H2, "margin_px", mpx, "corner_scale %.5f" % new_cs)
# load_steps in the header counts resources; bump it if present
t = re.sub(r"load_steps=(\d+)", lambda m: "load_steps=%d" % (int(m.group(1)) + 2), t, count=1)
open(TSCN, "w", encoding="utf-8", newline="\n").write(t)
print("scene patched, backup", TSCN + ".bak-s337")
