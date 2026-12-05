# Set 339v: baked stills → un-premultiply (viewport over a clear background) + clear rows >= 344 (D1 bottom strip off)
# + a compare sheet vs the old card_body_*.png. Args: bake dir, old ui_shop dir.
import sys, numpy as np
from PIL import Image
bd, old = sys.argv[1], sys.argv[2]
row = []
for k in ["fire", "steel", "bolt", "wind", "spirit", "fiend"]:
    a = np.array(Image.open(f"{bd}/still_{k}.png").convert("RGBA")).astype(np.float32)
    al = a[..., 3:4] / 255.0
    rgb = np.where(al > 0, a[..., :3] / np.maximum(al, 1e-6), 0)
    a[..., :3] = np.clip(rgb, 0, 255)
    a[344:, :, :] = 0
    out = Image.fromarray(a.round().astype(np.uint8), "RGBA")
    out.save(f"{bd}/card_body_{k}.png")
    o = Image.open(f"{old}/card_body_{k}.png").convert("RGBA")
    d = np.abs(np.array(o).astype(int)[:344] - np.array(out).astype(int)[:344])[..., :3].mean()
    print(k, "mean diff vs old (rows<344)", round(float(d), 2))
    pair = Image.new("RGBA", (920, 364), (40, 40, 48, 255))
    pair.alpha_composite(o, (0, 0)); pair.alpha_composite(out, (460, 0))
    row.append(pair)
sheet = Image.new("RGBA", (920, 364 * 6), (40, 40, 48, 255))
for i, p in enumerate(row):
    sheet.paste(p, (0, 364 * i))
sheet.convert("RGB").resize((460, 182 * 6)).save(f"{bd}/compare_old_new.png")
