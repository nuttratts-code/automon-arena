# set 418f: cord + bead off the three pixel charms, dot by dot; every other dot stays. python nocord.py (run in this folder)
from PIL import Image
import numpy as np
W = "D:/GitHub/automon-scratch/s418-food/f1/"
FIX = {  # first row of the object, then {row: {x: colour}}; None = empty
 "pouch": (15, {15: {12: None, 13: None, 14: None}, 16: {13: "8f3c25"}}),
 "lantern": (14, {14: {12: "361c27"}, 15: {x: "bb7948" for x in range(10, 15)}, 16: {11: "915034", 12: "915034", 13: "915034"}}),
 "shield": (14, {14: {13: "272436", 14: "272436", 15: "272436"}, 15: {13: "fff5da", 14: "fff5da", 15: "efdaaf"},
                 16: {13: "efdaaf", 14: "efdaaf", 15: "efdaaf"}, 17: {13: "c8a881", 14: "c8a881", 15: "c8a881"}}),
}
for n, (top, rows) in FIX.items():
    a = np.asarray(Image.open("r5-px-%s.png" % n).convert("RGBA")); v = a.copy(); v[:top] = 0
    for y, r in rows.items():
        for x, c in r.items(): v[y, x] = (0, 0, 0, 0) if c is None else (*bytes.fromhex(c), 255)
    print(n, "dots changed in the object:", int((v[top:] != a[top:]).any(2).sum()), end=" ")
    im = Image.fromarray(v); im = im.crop(im.getbbox()); im.save("r6-px-%s.png" % n); print(im.size)
    for tag, H in (("x4", 48), ("x5", 38)):            # 48 rows x 4 = the 192 px place of 418e, so the card does not move; 38 x 5 = 190
        b = Image.new("RGBA", (im.width, H)); b.paste(im, (0, (H - 34) // 2 + 34 - im.height)); b.save(W + "nc-%s-%s.png" % (tag, n))
    b = Image.new("RGBA", (36, 36)); b.paste(im, ((36 - im.width) // 2, 35 - im.height)); b.save(W + "nc-36-%s.png" % n)
