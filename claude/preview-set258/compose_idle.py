import sys, json, shutil
from pathlib import Path
import numpy as np
from PIL import Image
src = Path(sys.argv[1]); dst = Path(sys.argv[2])
dst.mkdir(exist_ok=True)
for f in ("request.json", "description.txt", "raw_0.png"): shutil.copy(src / f, dst / f)
still = np.array(Image.open(src / "raw_0.png").convert("RGBA"))
sh = np.array(Image.open(src / "sheet_8x1_72x62.png").convert("RGBA"))
W, H = 72, 62
fr = [sh[:, i*W:(i+1)*W] for i in range(8)]
# regions (x0, x1, y0, y1) inclusive-exclusive, on the padded 72x62 frame
REG = {"tail": (10, 24, 33, 45), "eye": (42, 46, 35, 39), "horn": (49, 60, 24, 37)}
def shift(a, dy):
    o = np.zeros_like(a)
    if dy > 0: o[dy:] = a[:-dy]
    elif dy < 0: o[:dy] = a[-dy:]
    else: o[:] = a
    return o
out, log = [], []
for i, f in enumerate(fr):
    best = min(range(-2, 3), key=lambda dy: np.any(shift(f, dy)[27:47, 26:48] != still[27:47, 26:48], axis=2).sum())
    g = shift(f, best); c = still.copy()
    for (x0, x1, y0, y1) in REG.values(): c[y0:y1, x0:x1] = g[y0:y1, x0:x1]
    out.append(c); log.append({"frame": i+1, "dy": best, "diff_vs_still": int(np.any(c != still, axis=2).sum())})
sheet = np.concatenate(out, axis=1)
Image.fromarray(sheet).save(dst / "sheet_8x1_72x62.png")
big = Image.fromarray(sheet); big.resize((big.width*2, big.height*2), Image.NEAREST).save(dst / "sheet_x2.png")
ims = []
for c in out:
    f = Image.fromarray(c); b = Image.new("RGBA", f.size, (40, 44, 52, 255)); b.alpha_composite(f)
    ims.append(b.convert("RGB").resize((W*3, H*3), Image.NEAREST))
ims[0].save(dst / "preview.gif", save_all=True, append_images=ims[1:], duration=150, loop=0)
(dst / "measure.json").write_text(json.dumps({"composite_of": src.name, "regions": REG, "frames": log}, indent=1) + "\n", encoding="utf8")
print(log)
