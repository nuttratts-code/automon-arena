"""Still-body composite (set 358; boxes as arguments set 357f+358d).
Every frame = the ★ still (raw_0.png); only the --reg boxes come from the gen frame,
shifted by the best dy (-2..2) so lifted frames line up on the --body window.
Usage: python -I compose_idle.py <run_dir> <out_dir> --reg tail=14,27,27,43 --reg eye=43,49,32,36 [--body 26,48,27,47]
Boxes = x0,x1,y0,y1 (end exclusive) on the padded frame; frame size comes from sheet_8x1_<W>x<H>.png.
HL-1 boxes (set 358): tail=10,24,33,45 eye=42,46,35,39 horn=49,60,24,37 · HL-2 (set 357e): tail=14,27,27,43 eye=43,49,32,36 star=54,66,10,28
"""
import argparse, json, shutil
from pathlib import Path
import numpy as np
from PIL import Image


def box(s):
    v = tuple(int(x) for x in s.split(","))
    if len(v) != 4 or v[0] >= v[1] or v[2] >= v[3] or min(v) < 0:
        raise argparse.ArgumentTypeError(f"box must be x0,x1,y0,y1 with x0<x1, y0<y1: {s}")
    return v


def named_box(s):
    name, _, rest = s.partition("=")
    if not name or not rest:
        raise argparse.ArgumentTypeError(f"--reg must be name=x0,x1,y0,y1: {s}")
    return name, box(rest)


ap = argparse.ArgumentParser()
ap.add_argument("src")
ap.add_argument("dst")
ap.add_argument("--reg", type=named_box, action="append", required=True, help="name=x0,x1,y0,y1 taken from the gen frame (repeat)")
ap.add_argument("--body", type=box, default=(26, 48, 27, 47), help="x0,x1,y0,y1 window used to line frames up (default = HL-1's)")
a = ap.parse_args()
src = Path(a.src); dst = Path(a.dst)
sheets = list(src.glob("sheet_8x1_*x*.png"))
if len(sheets) != 1:
    raise SystemExit("need exactly one sheet_8x1_<W>x<H>.png in the run dir")
W, H = (int(x) for x in sheets[0].stem.split("_")[-1].split("x"))
REG = dict(a.reg)
for n, (x0, x1, y0, y1) in list(REG.items()) + [("body", a.body)]:
    if x1 > W or y1 > H:
        raise SystemExit(f"box {n} goes outside the {W}x{H} frame")
dst.mkdir(exist_ok=True)
for f in ("request.json", "description.txt", "raw_0.png"): shutil.copy(src / f, dst / f)
still = np.array(Image.open(src / "raw_0.png").convert("RGBA"))
sh = np.array(Image.open(sheets[0]).convert("RGBA"))
if still.shape[:2] != (H, W) or sh.shape[:2] != (H, 8 * W):
    raise SystemExit(f"raw_0.png {still.shape[1]}x{still.shape[0]} / sheet {sh.shape[1]}x{sh.shape[0]} do not fit {W}x{H} x8")
fr = [sh[:, i*W:(i+1)*W] for i in range(8)]
bx0, bx1, by0, by1 = a.body


def shift(a, dy):
    o = np.zeros_like(a)
    if dy > 0: o[dy:] = a[:-dy]
    elif dy < 0: o[:dy] = a[-dy:]
    else: o[:] = a
    return o


out, log = [], []
for i, f in enumerate(fr):
    best = min(range(-2, 3), key=lambda dy: np.any(shift(f, dy)[by0:by1, bx0:bx1] != still[by0:by1, bx0:bx1], axis=2).sum())
    g = shift(f, best); c = still.copy()
    for (x0, x1, y0, y1) in REG.values(): c[y0:y1, x0:x1] = g[y0:y1, x0:x1]
    out.append(c); log.append({"frame": i+1, "dy": best, "diff_vs_still": int(np.any(c != still, axis=2).sum())})
sheet = np.concatenate(out, axis=1)
Image.fromarray(sheet).save(dst / sheets[0].name)
big = Image.fromarray(sheet); big.resize((big.width*2, big.height*2), Image.NEAREST).save(dst / "sheet_x2.png")
ims = []
for c in out:
    f = Image.fromarray(c); b = Image.new("RGBA", f.size, (40, 44, 52, 255)); b.alpha_composite(f)
    ims.append(b.convert("RGB").resize((W*3, H*3), Image.NEAREST))
ims[0].save(dst / "preview.gif", save_all=True, append_images=ims[1:], duration=150, loop=0)
(dst / "measure.json").write_text(json.dumps({"composite_of": src.name, "regions": REG, "body": a.body, "frames": log}, indent=1) + "\n", encoding="utf8")
print(log)
