# set 347 r4b (10 Dec 2026, chat 5) — the gear's own plate (ui-preview 5c ⑩: a new plate size gets its own baked texture).
# r4 zoom: the m338_lock pieces (908×131 = Lock at 4.5 px per UI unit) squeezed into the 29.1×29.1 UI gear → middle 828 px → 51 px,
# mipmaps blurred the thin gold edge (top/bottom line broken in the middle, dark band in the fill). Bake = the r1 mock's 9-slice
# (corners 1:1, edges resized along their length only, LANCZOS) at the drawn size × 4.5 → 131×131, drawn WHOLE (NineFrame mode 2).
# Run after r4-patch.py: python -I r4b-gear.py
import os, sys
from PIL import Image

G = os.environ.get("S347_G", "D:/GitHub/automon-scratch/s342h/g")
SH = G + "/data/ui_shop/"
M = 40                      # m338_lock corner in the source (margin_px)
PX = 4.5                    # source density: 908 px = Lock 201.81 UI

def bake(src, w_ui, h_ui, m_dst=M):
    S = Image.open(src).convert("RGBA")
    sw, sh = S.size
    tw, th = round(w_ui * PX), round(h_ui * PX)
    T = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    xs = [(0, M, 0, m_dst), (M, sw - M, m_dst, tw - 2 * m_dst), (sw - M, sw, tw - m_dst, m_dst)]
    ys = [(0, M, 0, m_dst), (M, sh - M, m_dst, th - 2 * m_dst), (sh - M, sh, th - m_dst, m_dst)]
    for sx0, sx1, dx, dw in xs:
        for sy0, sy1, dy, dh in ys:
            if dw > 0 and dh > 0:
                T.alpha_composite(S.crop((sx0, sy0, sx1, sy1)).resize((dw, dh), Image.LANCZOS), (dx, dy))
    return T

for part in ("fill", "border"):
    out = SH + "s347/gear_plate_%s.png" % part
    bake(SH + "m338_lock_%s.png" % part, 29.1, 29.1).save(out)
    print("baked", out)

p = G + "/scenes/prep_layout.tscn"
s = open(p, encoding="utf-8", newline="").read()
if "347_gpf" in s:
    sys.exit("scene already uses the baked gear plate")
last = s.rfind("\n[ext_resource ")
end = s.index("\n", last + 1)
s = s[:end + 1] + '[ext_resource type="Texture2D" path="res://data/ui_shop/s347/gear_plate_fill.png" id="347_gpf"]\n' \
    '[ext_resource type="Texture2D" path="res://data/ui_shop/s347/gear_plate_border.png" id="347_gpb"]\n' + s[end + 1:]
for node, old, new in (("FrameFill", "26_lkf", "347_gpf"), ("Frame", "27_lkb", "347_gpb")):
    a = s.index('[node name="%s" type="Control" parent="Top/GearBtn"]' % node)
    b = s.index("\n\n", a)
    blk = s[a:b]
    t = 'texture = ExtResource("%s")' % old
    assert blk.count(t) == 1, node
    blk = blk.replace(t, 'texture = ExtResource("%s")\nmode = 2' % new)
    s = s[:a] + blk + s[b:]
open(p, "w", encoding="utf-8", newline="").write(s)
print("scene: GearBtn frames → baked plate, mode WHOLE")
