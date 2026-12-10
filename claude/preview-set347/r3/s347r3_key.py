# set 347 r3: key the GPT icon sheets (cloche family, owner B1 C1 D1 E2a) (magenta) → 4 parts each + HUD textures (T2: 1 screen-px dark outline, owner E1).
# Key = distance to #FF00FF + un-mix the edge colour (chatgpt.md step 3/7). Split by empty columns (chatgpt.md "Icon sets").
# Run: python s347r2_key.py <out dir> <raw1.png> [raw2.png]
import sys, os, numpy as np
from PIL import Image, ImageFilter
out, *raws = sys.argv[1:]
NAMES = ["cloche", "skull", "notepad", "gear"]; HUD = {"cloche": "rune", "skull": "enemy", "notepad": "legend"}
H_SCREEN = 38; K = 1.875                                       # on-screen height at 1600x900 · UI unit → screen px
def key(im):
    a = np.asarray(im.convert("RGB")).astype(float); M = np.array([255.0, 0.0, 255.0])
    d = np.abs(a[..., 0] - 255) + a[..., 1] + np.abs(a[..., 2] - 255)
    al = np.clip((d - 30) / 230, 0, 1); al[al < 0.12] = 0      # background noise → 0 (keeps the bbox tight) · icon greys sit at d 270–310 → full alpha; edge mixes in between
    c = np.clip((a - (1 - al[..., None]) * M) / np.maximum(al[..., None], 0.05), 0, 255)
    c[..., 2] = np.minimum(c[..., 2], c[..., 1]); c[..., 0] = np.minimum(c[..., 0], c[..., 1] + 12)   # despill: warm grey only, no pink
    return Image.fromarray(np.dstack([np.clip(c, 0, 255), al * 255]).astype(np.uint8), "RGBA")
def split(k):
    cols = (np.asarray(k)[..., 3] > 40).any(0); parts = []; x = 0
    while x < len(cols):
        if cols[x]:
            s = x
            while x < len(cols) and cols[x]: x += 1
            if x - s > 20: parts.append(k.crop((s, 0, x, k.height)))
        x += 1
    return [p.crop(p.getbbox()) for p in parts]
def outline(ic, px):
    pad = Image.new("RGBA", (ic.width + 2 * px, ic.height + 2 * px)); pad.alpha_composite(ic, (px, px))
    a = pad.split()[3].filter(ImageFilter.MaxFilter(2 * px + 1))
    o = Image.new("RGBA", pad.size, (8, 10, 14, 255)); o.putalpha(a); o.alpha_composite(pad); return o
for i, r in enumerate(raws, 1):
    ps = split(key(Image.open(r))); print(r, "parts", len(ps), [p.size for p in ps])
    d = os.path.join(out, "gpt%d" % i); os.makedirs(d, exist_ok=True)
    fam = 2 * H_SCREEN / ps[1].height                             # r3: one scale for the family (skull = 76 px); the flat cloche stays as GPT sized it next to its friends
    for n, p in zip(NAMES, ps):
        p.save(os.path.join(out, "S347r3-gpt%d-%s.png" % (i, n)))
        if n in HUD:                                            # 2x texture: 76 px tall + 2 px outline = 1 screen px
            t = p.resize((round(p.width * fam), round(p.height * fam)), Image.LANCZOS); t = outline(t, 2)
            t.save(os.path.join(d, HUD[n] + ".png")); print(" ", HUD[n], t.size, "icon_max_width UI", round(t.width / 2 / K))
        else:
            h = 64; p.resize((round(p.width * h / p.height), h), Image.LANCZOS).save(os.path.join(d, "gear.png"))
