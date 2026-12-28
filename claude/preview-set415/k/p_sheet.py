# 415p: one sheet per case: rows = ours / foe, columns = moments. usage: python p_sheet.py <shots dir(s) ;> <speed> <out dir>
import glob, os, sys
from PIL import Image, ImageDraw
dirs, sp, out = sys.argv[1].split(";"), sys.argv[2], sys.argv[3]
AT = [-120, 0, 60, 130, 200, 280, 380, 520]
f = {}
for d in dirs:
    for p in glob.glob(d + "/*_x%s_*.png" % sp): f[os.path.basename(p)] = p
for c in sorted({n.split("_")[0] for n in f}):
    cols = [1, 2, 3, 4, 5, 6]
    W, H = 860, 484  # the field, 0.45 of the window: big enough to see, small enough for one sheet
    s = Image.new("RGB", (W * 3 + 20, (H + 26) * 4 + 6), (24, 24, 28))
    d = ImageDraw.Draw(s)
    for side in (0, 1):
        for j, i in enumerate(cols):
            p = f.get("%s_%d_x%s_%d.png" % (c, side, sp, i))
            if not p: continue
            im = Image.open(p).convert("RGB")
            w, h = im.size
            im = im.crop((int(w * .12), int(h * .28), int(w * .88), int(h * .88))).resize((W, H), Image.LANCZOS)
            x, y = (j % 3) * (W + 10), (side * 2 + j // 3) * (H + 26) + 24
            s.paste(im, (x, y))
            d.text((x + 6, y - 17), "%s  %s  x%s  %+d ms" % (c, "ours" if side == 0 else "foe", sp, AT[i]), fill=(230, 230, 230))
    s.save(os.path.join(out, "p-%s-x%s.jpg" % (c, sp)), quality=88)
print("ok", len(f))
