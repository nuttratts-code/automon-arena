"""Freeze one part on the ★ still (set 361, owner HL-1: head stays on frame 1 = ★ still, A1 B1 C1).
Every frame = the palette-mapped gen frame (sheet_8x1 of the run), except inside --freeze boxes, where every
pixel (transparency too) = raw_0.png (the ★ still). --glint boxes inside a frozen box keep gen pixels that are PURE WHITE where the
still is not white, only in --glint-frames (e.g. 6,7) (the horn-tip flash). Boxes x0,x1,y0,y1 end exclusive on the padded frame.
Usage: python -I head_freeze361.py <run_dir> <out_dir> --freeze 46,69,26,51 [--glint 56,68,31,43]
Writes sheet_8x1_<W>x<H>.png, preview.gif, sheet_x2.png + request.json/description.txt/raw_0.png (for pixellab_idle.py hub).
"""
import argparse, json, shutil
from pathlib import Path
import numpy as np
from PIL import Image


def box(s):
    v = tuple(int(x) for x in s.split(","))
    assert len(v) == 4 and v[0] < v[1] and v[2] < v[3], s
    return v


ap = argparse.ArgumentParser()
ap.add_argument("src"); ap.add_argument("dst")
ap.add_argument("--freeze", type=box, action="append", required=True)
ap.add_argument("--glint", type=box, action="append", default=[])
ap.add_argument("--glint-frames", default="")
a = ap.parse_args()
src, dst = Path(a.src), Path(a.dst)
dst.mkdir(parents=True, exist_ok=True)
S = np.asarray(Image.open(src / "raw_0.png").convert("RGBA")).astype(np.int32)
sheet = np.asarray(Image.open(next(src.glob("sheet_8x1_*.png"))).convert("RGBA")).astype(np.int32)
H, W = S.shape[:2]
fz = np.zeros((H, W), bool); gl = np.zeros((H, W), bool)
for x0, x1, y0, y1 in a.freeze: fz[y0:y1, x0:x1] = True
for x0, x1, y0, y1 in a.glint: gl[y0:y1, x0:x1] = True
sw = np.pad((S[..., :3] == 255).all(-1) & (S[..., 3] > 0), 2)
near_white = np.zeros((H, W), bool)  # still has white within 2 px = shifted highlight, not a flash
for dy in range(5):
    for dx in range(5): near_white |= sw[dy:dy + H, dx:dx + W]
gf = {int(v) for v in a.glint_frames.split(",") if v}
lum = lambda c: c[..., 0] * .299 + c[..., 1] * .587 + c[..., 2] * .114
frames, stats = [], []
for k in range(8):
    G = sheet[:, k * W:(k + 1) * W]
    out = G.copy()
    keep = gl & fz & (k + 1 in gf) & (G[..., :3] == 255).all(-1) & (G[..., 3] > 0) & ~(S[..., :3] == 255).all(-1)  # flash = new pure white, flash frames only
    m = fz & ~keep
    out[m] = S[m]
    stats.append({"frame": k + 1, "frozen_changed": int((m & (G != S).any(-1)).sum()), "glint_kept": int(keep.sum())})
    frames.append(Image.fromarray(out.astype(np.uint8), "RGBA"))
    print(stats[-1])
sh = Image.new("RGBA", (W * 8, H))
for i, f in enumerate(frames): sh.paste(f, (i * W, 0))
sh.save(dst / f"sheet_8x1_{W}x{H}.png")
frames[0].save(dst / "preview.gif", save_all=True, append_images=frames[1:], duration=150, loop=0, disposal=2)
big = Image.new("RGBA", sh.size, (40, 44, 52, 255)); big.alpha_composite(sh)
big.resize((sh.width * 2, sh.height * 2), Image.NEAREST).save(dst / "sheet_x2.png")
for n in ("request.json", "description.txt", "raw_0.png"): shutil.copy(src / n, dst / n)
(dst / "freeze.json").write_text(json.dumps({"src": src.name, "freeze": a.freeze, "glint": a.glint, "frames": stats}, indent=1) + "\n", encoding="utf8")
print("OUT:", dst)
