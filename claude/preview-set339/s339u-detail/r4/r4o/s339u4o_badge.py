# s339u-detail r4o — rarity gem badge on the detail panel's top edge (owner drawing, picks A1 · B2 · F1), PIL mock
# on the r4o Godot shots (panel top + content already moved down by the badge rise in s342h/g detail_panel.gd).
# Geometry (panel-local UI, y 0 = panel outer top), all from the D4 frame art + the gem:
#   t = frame line 10 art px × cs · cut cp = 30 art px × cs · plate s = gem 11 + equal clearance on straight + cut sides
#   detour (owner drawing): plate outline offset by GAP 4 (gap) + t (line); left half = up and over the top to the
#   centre, right half = down and under the bottom to the centre (180° turn of each other)
#   V1 = panel fill follows the detour (bump up left, notch right) · V2 = fill stays a rectangle, only the line moves
# Usage: python s339u4o_badge.py <shots dir> <log dir> <frame dir> <gem dir> <out dir>
import sys, re, math
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt

SHOTS, LOGS, FRAMES, GEMS, OUT = sys.argv[1:6]
SS = 8          # supersampling per screen px
GAP = 4.0
P6_FILL = np.array([22, 40, 58], float)

def geo(R, case):
    for ln in open(f"{LOGS}/s339u4o_check_{R}.log", encoding="utf-8", errors="ignore"):
        if ln.startswith(f"S339U4O_GEO {case} "):
            g = {}
            g["po"] = [float(v) for v in re.search(r"panel_px_origin=\(([^)]*)\)", ln).group(1).split(",")]
            g["ps"] = [float(v) for v in re.search(r"panel_px_scale=\(([^)]*)\)", ln).group(1).split(",")]
            m = re.search(r"panel_ui=\[P: \(([^)]*)\), S: \(([^)]*)\)\]", ln)
            g["size"] = [float(v) for v in m.group(2).split(",")]
            for k in ["cs", "t", "cp", "s", "D", "rise"]:
                g[k] = float(re.search(r'"%s": ([0-9.e-]+)' % k, ln).group(1))
            g["rar"] = re.search(r"rar=(\S+)", ln).group(1)
            g["gem"] = re.search(r"gem=(\S+)", ln).group(1)
            return g
    raise SystemExit("no geo " + R + " " + case)

def cutpoly(x0, y0, w, h, c):   # house shape: TL + BR cut (legs c)
    return [(x0 + c, y0), (x0 + w, y0), (x0 + w, y0 + h - c), (x0 + w - c, y0 + h), (x0, y0 + h), (x0, y0 + c)]

def offset(x0, y0, w, h, c, d):   # outward mitre offset of the cut box by d
    return x0 - d, y0 - d, w + 2 * d, h + 2 * d, c + d * (2 - math.sqrt(2))

def rast(poly, gx, gy):   # polygon → bool mask on the subpixel grid (even-odd ray cast)
    inside = np.zeros(gx.shape, bool)
    n = len(poly)
    for i in range(n):
        (x1, y1), (x2, y2) = poly[i], poly[(i + 1) % n]
        if y1 == y2: continue
        cond = (gy >= min(y1, y2)) & (gy < max(y1, y2))
        xi = x1 + (gy - y1) * (x2 - x1) / (y2 - y1)
        inside ^= cond & (gx < xi)
    return inside

def profile(rar):   # frame line colours across the top edge (outer → inner), art px rows 0..10
    im = Image.open(f"{FRAMES}/frame_noband_{rar}.png").convert("RGBA")
    a = np.array(im, float)
    return a[0:11, a.shape[1] // 2, :]

def prof_at(prof, d_art):   # colour (premultiplied rgb, a) at art-px distance from the outer edge
    i = np.clip(d_art - 0.5, 0, len(prof) - 1)
    i0 = np.floor(i).astype(int); i1 = np.minimum(i0 + 1, len(prof) - 1); f = (i - i0)[..., None]
    c = prof[i0] * (1 - f) + prof[i1] * f
    a = c[..., 3:4] / 255.0
    a = np.where(d_art[..., None] < len(prof), a, 0.0)
    return c[..., :3] * a, a

def render(R, case, variant):
    g = geo(R, case)
    op = np.array(Image.open(f"{SHOTS}/c{R}_{case}.png").convert("RGB"), float)
    cl = np.array(Image.open(f"{SHOTS}/c{R}_5_closed.png").convert("RGB"), float)
    ox, oy = g["po"]; sx, sy = g["ps"]
    W = g["size"][0]
    t, cp, s, D, cs = g["t"], g["cp"], g["s"], g["D"], g["cs"]
    # everything in screen px; plate box snapped to whole px, centred on the panel centre + the top line centre
    px0 = round(ox + (W / 2 - s / 2) * sx); py0 = round(oy + (t / 2 - s / 2) * sy)
    pw, ph, pc = s * sx, s * sy, cp * sx
    T = t * sy
    m = px0 + pw / 2
    big = offset(px0, py0, pw, ph, pc, D * sx)
    mid = offset(px0, py0, pw, ph, pc, GAP * sx)
    ytop = oy                         # panel outer top (px)
    # zone to rebuild
    zx0 = int(math.floor(big[0])) - 3; zx1 = int(math.ceil(big[0] + big[2])) + 3
    zy0 = int(math.floor(big[1])) - 3; zy1 = int(math.ceil(big[1] + big[3])) + 3
    nx, ny = (zx1 - zx0) * SS, (zy1 - zy0) * SS
    gx, gy = np.meshgrid(zx0 + (np.arange(nx) + 0.5) / SS, zy0 + (np.arange(ny) + 0.5) / SS)
    rect = (gy >= ytop)
    bigm = rast(cutpoly(*big), gx, gy)
    midm = rast(cutpoly(*mid), gx, gy)
    shapeL = rect | (bigm & (gy < ytop))
    shapeR = rect & ~(midm & (gy >= ytop))
    left = gx < m
    # line band = inside the shape within t of its edge (L: rect ∪ bump · R: rect − notch), split at the centre
    dL = distance_transform_edt(shapeL) / SS / sy     # px → UI (sy ≈ sx)
    dR = distance_transform_edt(shapeR) / SS / sy
    dist = np.where(left, dL, dR)
    inside = np.where(left, shapeL, shapeR)
    prof = profile(g["rar"])
    lc, la = prof_at(prof, dist / cs)
    lc = np.where(inside[..., None], lc, 0); la = np.where(inside[..., None], la, 0)
    fillm = inside if variant == "V1" else rect
    platem = rast(cutpoly(px0, py0, pw, ph, pc), gx, gy)
    dP = distance_transform_edt(platem) / SS / sy
    pcol, pa = prof_at(prof, dP / cs)
    pcol = np.where(platem[..., None], pcol, 0); pa = np.where(platem[..., None], pa, 0)
    def down(a):   # subpixel → screen px (box average)
        return a.reshape(ny // SS, SS, nx // SS, SS, -1).mean(axis=(1, 3))
    covF = down(fillm[..., None].astype(float))
    covP = down(platem[..., None].astype(float))
    Lc, La = down(lc), down(la)
    Pc, Pa = down(pcol), down(pa)
    arena = cl[zy0:zy1, zx0:zx1]
    # panel fill as the game draws it (α .84, lit top): solved from the open vs closed shot just under the old line
    ys = int(round(ytop + T)) + 3
    xs0, xs1 = int(ox + 12 * sx), int(ox + 40 * sx)
    f = ((op[ys:ys + 4, xs0:xs1] - 0.16 * cl[ys:ys + 4, xs0:xs1]) / 0.84).reshape(-1, 3).mean(axis=0)
    panel_px = 0.84 * f + 0.16 * arena
    img = arena * (1 - covF) + panel_px * covF
    img = img * (1 - La) + Lc                                   # detour + top line
    plate_fill = (0.84 * f + 0.16 * (0.84 * f + 0.16 * arena))   # opaque-ish: the panel fill as seen
    inner = covP - Pa
    img = img * (1 - covP) + plate_fill * inner + Pc + img * 0  # plate: fill + its own frame line
    out = op.copy()
    out[zy0:zy1, zx0:zx1] = img
    oim = Image.fromarray(np.clip(out + 0.5, 0, 255).astype(np.uint8))
    gem = Image.open(f"{GEMS}/gem_{g['gem']}.png").convert("RGBA")
    gs = round(11 * sx)
    gem = gem.resize((gs, gs), Image.LANCZOS)
    gx0 = round(px0 + pw / 2 - gs / 2); gy0 = round(py0 + ph / 2 - gs / 2)
    oim.paste(gem, (gx0, gy0), gem)
    info = dict(R=R, case=case, variant=variant, plate_px=(px0, py0, round(pw, 2), round(ph, 2)), gem_px=(gx0, gy0, gs),
                big_px=tuple(round(v, 2) for v in big), line_px=round(T, 2), zone=(zx0, zy0, zx1, zy1), fill=tuple(np.round(f, 1)))
    return oim, info

if __name__ == "__main__":
    for R in ["1920x1061", "1600x900"]:
        for case in ["1_board1", "2_pl2", "3_hl5", "4_shop"]:
            for v in ["V1", "V2"]:
                im, info = render(R, case, v)
                im.save(f"{OUT}/s339u4o-{R}-{case}-{v}.png")
                print(info)
