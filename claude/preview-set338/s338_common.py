# set 338: shared helpers — frame list from gui327 out/s338/frames.json, NineFrame emulation (NINE / THREE / WHOLE)
import json

import numpy as np
from PIL import Image

S = 4.5  # texture px per UI unit (= shop plate master texture, ~2x a 1920 screen)
G = "D:/GitHub/automon-scratch/gui327"
# one entry per distinct frame (key, part scene, node path suffix)
PICK = [("odds", "p1_shop", "OddsTag"), ("reroll", "p1_shop", "Reroll/Frame"), ("lock", "p1_shop", "Lock/Frame"),
        ("chip", "p4_tribes", "R_วายุ/Frame"), ("tray", "p5_bench", "Tray/BenchTray"), ("socket", "p5_bench", "n_0/BenchSocket/Frame"),
        ("info", "p6_info_fight", "Info/Frame"), ("fight", "p6_info_fight", "Fight/Frame")]


def frames():
    d = json.load(open(G + "/out/s338/frames.json", encoding="utf-8"))
    out = {}
    for key, part, suf in PICK:
        r = [x for x in d[part] if x["path"].endswith(suf)][0]
        u = r["unit"]
        gl, gt, gr, gb = r["grow"]
        r["key"], r["part"] = key, part
        r["ux"], r["uy"] = r["x"] / u - gl, r["y"] / u - gt  # drawn rect top-left (units)
        r["uw"], r["uh"] = r["w"] / u + gl + gr, r["h"] / u + gt + gb
        r["fx"], r["fy"] = r["x"] / r["vw"] - gl * u / r["vw"], r["y"] / r["vh"] - gt * u / r["vh"]
        r["vwu"], r["vhu"] = r["vw"] / u, r["vh"] / u
        out[key] = r
    return out


def _pm(im):  # premultiplied float
    a = np.asarray(im.convert("RGBA")).astype(np.float32)
    a[..., :3] *= a[..., 3:] / 255.0
    return a


def _rs(a, box, size):
    x0, y0, x1, y1 = box
    sub = a[int(y0):int(y1), int(x0):int(x1)]
    if sub.size == 0 or size[0] <= 0 or size[1] <= 0:
        return None
    ch = [np.asarray(Image.fromarray(sub[..., k]).resize(size, Image.LANCZOS)) for k in range(4)]
    return np.stack(ch, -1)


def render(tex_path, mode, m, cs, f, W, H):
    """Emulate NineFrame._paint at W x H texture px (1 unit = S px). Returns RGBA uint8."""
    src = Image.open(tex_path)
    a = _pm(src)
    th, tw = a.shape[:2]
    out = np.zeros((H, W, 4), np.float32)
    if mode == 2:
        out = _rs(a, (0, 0, tw, th), (W, H))
    elif mode == 1:
        mm = th * f
        md = int(round(min(mm * H / th, W * 0.5)))
        parts = [((0, 0, mm, th), 0, md), ((mm, 0, tw - mm, th), md, W - md), ((tw - mm, 0, tw, th), W - md, W)]
        for box, x0, x1 in parts:
            p = _rs(a, box, (x1 - x0, H))
            if p is not None:
                out[:, x0:x1] = p
    else:
        d = int(round(min(m * cs * S, min(W, H) * 0.5)))
        sx, sy = [0, m, tw - m, tw], [0, m, th - m, th]
        dx, dy = [0, d, W - d, W], [0, d, H - d, H]
        for i in range(3):
            for j in range(3):
                p = _rs(a, (sx[i], sy[j], sx[i + 1], sy[j + 1]), (dx[i + 1] - dx[i], dy[j + 1] - dy[j]))
                if p is not None:
                    out[dy[j]:dy[j + 1], dx[i]:dx[i + 1]] = p
    al = out[..., 3:]
    out[..., :3] = np.where(al > 0, out[..., :3] * 255.0 / np.maximum(al, 1e-3), 0)
    return out.clip(0, 255).astype(np.uint8)
