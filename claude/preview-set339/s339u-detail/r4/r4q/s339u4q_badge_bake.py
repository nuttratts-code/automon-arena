# s339u-detail r4q — bake the B1 gem badge (owner OK r4p cont. A1; r4q pick B1 = one picture per screen size) as RGBA
# pictures drawn 1:1 on screen px: same recipe as the r4p mock (r4p/s339u4p_badge.py + r4o/s339u4o_badge.py) —
# house-shape plate (TL + BR cut) in the frame art's own line profile, panel fill inside, gem_<rar> 11 UI centred
# (LANCZOS), 3 px margin; plate box starts on a whole px (runtime puts the picture's top-left on a whole screen px).
# Fill = the panel fill near its top, where the mock measured it (detail_panel "fill": P6_FILL lightened 0.16·(1−t),
# darkened 0.18·t; t ≈ 0.0106 at the mock's sample row) at alpha 1 − 0.16² (the mock's fill-over-panel-fill over the arena).
# Usage: python -I s339u4q_badge_bake.py <frame dir> <gem dir> <out dir>
import sys, os, math, json
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'r4o'))
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt
FRAMES, GEMS, OUT = sys.argv[1:4]
_a = sys.argv; sys.argv = [_a[0], '', '', FRAMES, GEMS, OUT]   # r4o module reads 5 args at import
import s339u4o_badge as B
sys.argv = _a
B.FRAMES = FRAMES
SS = B.SS
CS = (107.0 - 9.0) / 460.0
T, CP = 10 * CS, 30 * CS
CG = 11 * 32 / 96
S = 11 + 2 * (CP - CG) / (2 - math.sqrt(2))
FA = 1 - 0.16 ** 2
_t = 0.0106
FILL = B.P6_FILL / 255.0
FILL = (FILL + (1 - FILL) * 0.16 * (1 - _t)) * (1 - 0.18 * _t) * 255.0
SCALES = {"1920x1061": (2.211982, 2.210417), "1600x900": (1.873536, 1.875)}   # panel px scale (s339u4o_check logs)
RARS = ["mute", "r-unc", "r-rare", "r-epic", "r-legend"]
meta = {"fill": [round(v, 2) for v in FILL], "s": S, "t": T, "cp": CP, "margin": 3, "fill_a": FA, "sizes": {}}
for R, (sx, sy) in SCALES.items():
    pw, ph, pc = S * sx, S * sy, CP * sx
    px0 = py0 = 3   # plate box top-left inside the picture (whole px)
    zw, zh = int(math.ceil(px0 + pw)) + 3, int(math.ceil(py0 + ph)) + 3
    nx, ny = zw * SS, zh * SS
    gx, gy = np.meshgrid((np.arange(nx) + 0.5) / SS, (np.arange(ny) + 0.5) / SS)
    platem = B.rast(B.cutpoly(px0, py0, pw, ph, pc), gx, gy)
    dP = distance_transform_edt(platem) / SS / sy
    down = lambda a: a.reshape(ny // SS, SS, nx // SS, SS, -1).mean(axis=(1, 3))
    covP = down(platem[..., None].astype(float))
    gs = round(11 * sx)
    gx0, gy0 = round(px0 + pw / 2 - gs / 2), round(py0 + ph / 2 - gs / 2)
    meta["sizes"][R] = {"sx": sx, "sy": sy, "w": zw, "h": zh, "gem": [gx0, gy0, gs]}
    for rar in RARS:
        pcol, pa = B.prof_at(B.profile(rar), dP / CS)
        pcol = np.where(platem[..., None], pcol, 0); pa = np.where(platem[..., None], pa, 0)
        Pc, Pa = down(pcol), down(pa)
        A = FA * (covP - Pa) + Pa                                   # premultiplied: fill under the line profile
        C = FILL * FA * (covP - Pa) + Pc
        rgb = np.where(A > 1e-6, C / np.maximum(A, 1e-6), 0)
        im = Image.fromarray(np.dstack([np.clip(rgb + 0.5, 0, 255), np.clip(A[..., 0] * 255 + 0.5, 0, 255)]).astype(np.uint8), "RGBA")
        gem = Image.open(f"{GEMS}/gem_{rar}.png").convert("RGBA").resize((gs, gs), Image.LANCZOS)
        im.alpha_composite(gem, (gx0, gy0))
        im.save(f"{OUT}/badge_{rar}_{R}.png")
json.dump(meta, open(f"{OUT}/badge.json", "w"), indent=1)
print(json.dumps(meta))
