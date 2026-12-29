# s339u-detail r4p — gem badge B1 (owner pick): the plate is its own piece with a full closed border in the frame
# art's line profile; the panel's top frame line runs into the plate's sides and stops (no detour, no open lines).
# Plate centred on the panel centre x + the top line centre (as r4o). PIL mock on the r4o Godot shots.
# Note: r4o shots have the panel top at the r4o rise (15.22 UI, incl. the detour 6.13); B1 needs only s/2 - t/2.
# Usage: python s339u4p_badge.py <shots dir> <log dir> <frame dir> <gem dir> <out dir>
import sys, math, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt
import s339u4o_badge as B
SHOTS, LOGS, FRAMES, GEMS, OUT = sys.argv[1:6]
B.LOGS, B.FRAMES = LOGS, FRAMES
SS = B.SS
def render(R, case):
    g = B.geo(R, case)
    op = np.array(Image.open(f"{SHOTS}/c{R}_{case}.png").convert("RGB"), float)
    cl = np.array(Image.open(f"{SHOTS}/c{R}_5_closed.png").convert("RGB"), float)
    ox, oy = g["po"]; sx, sy = g["ps"]; W = g["size"][0]
    t, cp, s, cs = g["t"], g["cp"], g["s"], g["cs"]
    px0 = round(ox + (W / 2 - s / 2) * sx); py0 = round(oy + (t / 2 - s / 2) * sy)
    pw, ph, pc = s * sx, s * sy, cp * sx
    zx0, zx1 = px0 - 3, int(math.ceil(px0 + pw)) + 3; zy0, zy1 = py0 - 3, int(math.ceil(py0 + ph)) + 3
    nx, ny = (zx1 - zx0) * SS, (zy1 - zy0) * SS
    gx, gy = np.meshgrid(zx0 + (np.arange(nx) + 0.5) / SS, zy0 + (np.arange(ny) + 0.5) / SS)
    platem = B.rast(B.cutpoly(px0, py0, pw, ph, pc), gx, gy)
    prof = B.profile(g["rar"])
    dP = distance_transform_edt(platem) / SS / sy
    pcol, pa = B.prof_at(prof, dP / cs)
    pcol = np.where(platem[..., None], pcol, 0); pa = np.where(platem[..., None], pa, 0)
    down = lambda a: a.reshape(ny // SS, SS, nx // SS, SS, -1).mean(axis=(1, 3))
    covP, Pc, Pa = down(platem[..., None].astype(float)), down(pcol), down(pa)
    T = t * sy; ys = int(round(oy + T)) + 3; xs0, xs1 = int(ox + 12 * sx), int(ox + 40 * sx)
    f = ((op[ys:ys + 4, xs0:xs1] - 0.16 * cl[ys:ys + 4, xs0:xs1]) / 0.84).reshape(-1, 3).mean(axis=0)
    arena = cl[zy0:zy1, zx0:zx1]
    plate_fill = 0.84 * f + 0.16 * (0.84 * f + 0.16 * arena)
    base = op[zy0:zy1, zx0:zx1]
    img = base * (1 - covP) + plate_fill * (covP - Pa) + Pc
    out = op.copy(); out[zy0:zy1, zx0:zx1] = img
    oim = Image.fromarray(np.clip(out + 0.5, 0, 255).astype(np.uint8))
    gem = Image.open(f"{GEMS}/gem_{g['gem']}.png").convert("RGBA"); gs = round(11 * sx)
    gem = gem.resize((gs, gs), Image.LANCZOS)
    gx0 = round(px0 + pw / 2 - gs / 2); gy0 = round(py0 + ph / 2 - gs / 2)
    oim.paste(gem, (gx0, gy0), gem)
    return oim, dict(R=R, case=case, plate_px=(px0, py0, round(pw, 2)), gem_px=(gx0, gy0, gs), rise_B1=round(s / 2 - t / 2, 2), rise_r4o=g["rise"])
for R in ["1920x1061", "1600x900"]:
    for case in ["1_board1", "3_hl5"]:
        im, info = render(R, case); im.save(f"{OUT}/s339u4p-{R}-{case}-B1.png"); print(info)
