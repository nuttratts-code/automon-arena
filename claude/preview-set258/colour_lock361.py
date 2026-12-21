"""Colour lock for PixelLab idles (set 361, owner rule A1 B1 C1).
Each gen frame is read as moving chunks: per pixel the best shift (dx,dy within +-R) of the ★ still
(raw_0.png) is found by 5x5 block matching; the pixel takes the still's colour at the spot it moved from.
Only the black outline (0,0,0) follows the gen frame; transparency follows the gen frame; pixels that
did not move = the ★ colour exactly. Glints: only inside --glint boxes, a gen colour LIGHTER than the
locked colour is kept (optionally only where the locked colour is one of --glint-only colours);
--cap 3,6:1 = in frames 3 and 6 a glint may be at most 1 palette step lighter (ramp = still colours in the box).
Usage: python -I colour_lock361.py <run_dir> <out_dir> [--glint x0,x1,y0,y1 ...] [--glint-only r,g,b ...] [--cap 3,6:1]
Boxes = x0,x1,y0,y1 end exclusive on the padded frame. Writes sheet_8x1_<W>x<H>.png, preview.gif, sheet_x2.png,
request.json + description.txt (copied, for pixellab_idle.py hub), lock.json (per-frame counts).
"""
import argparse, json, shutil
from pathlib import Path
import numpy as np
from PIL import Image

R, WIN, LAM = 3, 2, 0.25  # search radius, window half size (5x5), shift penalty per px


def box(s):
    v = tuple(int(x) for x in s.split(","))
    assert len(v) == 4 and v[0] < v[1] and v[2] < v[3], s
    return v


ap = argparse.ArgumentParser()
ap.add_argument("src"); ap.add_argument("dst")
ap.add_argument("--glint", type=box, action="append", default=[])
ap.add_argument("--glint-only", action="append", default=[])
ap.add_argument("--cap", default="")
a = ap.parse_args()
src, dst = Path(a.src), Path(a.dst)
dst.mkdir(parents=True, exist_ok=True)


def load(p):
    x = np.asarray(Image.open(p).convert("RGBA")).astype(np.int32)
    op = x[..., 3] >= 128
    x = x.copy(); x[..., 3] = np.where(op, 255, 0); x[~op, :3] = 0
    return x


S = load(src / "raw_0.png")
H, W = S.shape[:2]
sop = S[..., 3] > 0
pal = np.unique(S[sop][:, :3], axis=0)
lum = lambda c: c[..., 0] * .299 + c[..., 1] * .587 + c[..., 2] * .114


def snap(x):  # same G1 palette map as pixellab_idle.py
    op = x[..., 3] > 0
    px = x[op][:, :3]
    d = ((px[:, None] - pal[None]) ** 2).sum(-1)
    y = x.copy(); y[op, :3] = pal[d.argmin(1)]
    return y


def isblack(x):
    return (x[..., 3] > 0) & (x[..., :3].sum(-1) == 0)


def boxsum(m):
    p = np.pad(m, WIN, mode="edge"); c = np.zeros_like(m)
    for dy in range(2 * WIN + 1):
        for dx in range(2 * WIN + 1):
            c += p[dy:dy + H, dx:dx + W]
    return c


SL = lum(S[..., :3].astype(float))
Spad = np.pad(S, ((R, R), (R, R), (0, 0)))
SLpad = np.pad(SL, R)
gmask = np.zeros((H, W), bool)
for x0, x1, y0, y1 in a.glint:
    gmask[y0:y1, x0:x1] = True
only = [tuple(int(v) for v in s.split(",")) for s in a.glint_only]
capf, capn = set(), None
if a.cap:
    fr, n = a.cap.split(":"); capf = {int(v) for v in fr.split(",")}; capn = int(n)
ramp = None
if a.glint:
    rc = np.unique(S[gmask & sop & ~isblack(S)][:, :3], axis=0)
    ramp = rc[np.argsort(lum(rc.astype(float)))]

frames, stats = [], []
for k in range(1, 9):
    G = snap(load(src / f"raw_{k}.png"))
    gop = G[..., 3] > 0
    GL = lum(G[..., :3].astype(float))
    costs, shifts = [], []
    for dy in range(-R, R + 1):
        for dx in range(-R, R + 1):
            Ss = Spad[R + dy:R + dy + H, R + dx:R + dx + W]
            SLs = SLpad[R + dy:R + dy + H, R + dx:R + dx + W]
            sop_s = Ss[..., 3] > 0
            mm = np.where(gop != sop_s, 2.0, np.where(gop, np.minimum(np.abs(GL - SLs) / 40.0, 1.5), 0.0))
            costs.append(boxsum(mm) + LAM * (abs(dx) + abs(dy))); shifts.append((dy, dx))
    C = np.stack(costs); best = C.argmin(0)
    # chunk smoothing: 5x5 mode of the chosen shift among opaque pixels
    bp = np.pad(np.where(gop, best, -1), 2, constant_values=-1)
    votes = np.zeros((len(shifts), H, W), np.int16)
    for yy in range(5):
        for xx in range(5):
            v = bp[yy:yy + H, xx:xx + W]
            for s in range(len(shifts)):
                votes[s] += (v == s)
    best = np.where(gop, votes.argmax(0), best)
    out = np.zeros_like(G)
    blk = isblack(G)
    out[blk] = G[blk]
    moved = locked = fill = glints = capped = 0
    for y, x in zip(*np.where(gop & ~blk)):
        dy, dx = shifts[best[y, x]]
        sy, sx = y + dy, x + dx
        c = None
        if 0 <= sy < H and 0 <= sx < W and sop[sy, sx] and S[sy, sx, :3].sum() > 0:
            c = S[sy, sx]
        else:  # source is outline / empty: nearest non-black still pixel around the source spot
            fill += 1
            for r in range(1, 5):
                ys, xs = np.mgrid[max(0, sy - r):min(H, sy + r + 1), max(0, sx - r):min(W, sx + r + 1)]
                ok = sop[ys, xs] & (S[ys, xs, :3].sum(-1) > 0)
                if ok.any():
                    dd = (ys - sy) ** 2 + (xs - sx) ** 2; dd[~ok] = 1 << 20
                    i = np.unravel_index(dd.argmin(), dd.shape); c = S[ys[i], xs[i]]; break
            if c is None:
                c = G[y, x]
        c = c.copy()
        moved += (dy, dx) != (0, 0); locked += (dy, dx) == (0, 0)
        if gmask[y, x] and GL[y, x] > lum(c[:3].astype(float)) and (not only or tuple(c[:3]) in only):
            g = G[y, x].copy()
            if k in capf and ramp is not None:
                ri = lambda col: int(np.abs(lum(ramp.astype(float)) - lum(col[:3].astype(float))).argmin())
                i, j = ri(c), ri(g)
                capped += j > i + capn
                g[:3] = ramp[min(j, i + capn)] if j > i else c[:3]
            c = g; glints += 1
        out[y, x] = c
    still_same = int((gop & ~blk & (out == S).all(-1)).sum())
    stats.append({"frame": k, "moved": int(moved), "unmoved": int(locked), "src_fill": int(fill),
                  "glint_kept": int(glints), "glint_capped": int(capped), "equal_to_still": still_same})
    frames.append(Image.fromarray(out.astype(np.uint8), "RGBA"))
    print(stats[-1])

sheet = Image.new("RGBA", (W * 8, H))
for i, f in enumerate(frames):
    sheet.paste(f, (i * W, 0))
sheet.save(dst / f"sheet_8x1_{W}x{H}.png")
frames[0].save(dst / "preview.gif", save_all=True, append_images=frames[1:], duration=150, loop=0, disposal=2)
big = Image.new("RGBA", sheet.size, (40, 44, 52, 255)); big.alpha_composite(sheet)
big.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST).save(dst / "sheet_x2.png")
for n in ("request.json", "description.txt", "raw_0.png"):
    shutil.copy(src / n, dst / n)
(dst / "lock.json").write_text(json.dumps({"src": src.name, "glint": a.glint, "glint_only": only, "cap": a.cap,
                                           "frames": stats}, indent=1) + "\n", encoding="utf8")
print("OUT:", dst)
