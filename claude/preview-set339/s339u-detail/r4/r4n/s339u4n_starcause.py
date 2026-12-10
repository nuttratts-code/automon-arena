# r4n C evidence: tab ★ ink bbox (diff vs a shot with the stars hidden) against the tab face, both sizes
import sys, re
from PIL import Image, ImageChops, ImageDraw
OUT = sys.argv[1]; LOG = sys.argv[2]; DST = sys.argv[3]
rows = []
for R, ps in (("1600x900", 1.875), ("1920x1061", 2.21041666666667)):
    log = open(f"{LOG}/s339u4n_check_{R}.log", encoding="utf-8", errors="ignore").read()
    plates = [tuple(map(float, m)) for m in re.findall(r"S339U4N_STAR 1_board1 n=\d .*?plate_screen=\[P: \(([\d.]+), ([\d.]+)\), S: \(([\d.]+), ([\d.]+)\)\]", log)]
    a = Image.open(f"{OUT}/c{R}_1_board1.png").convert("RGB")
    b = Image.open(f"{OUT}/c{R}_1_board1_nostar.png").convert("RGB")
    c = Image.open(f"{OUT}/c{R}_1_board1_noshadow.png").convert("RGB")
    x0 = int(plates[0][0]) - 10; y0 = int(plates[0][1]) - 14; x1 = int(plates[2][0] + plates[2][2]) + 10; y1 = int(plates[0][1] + plates[0][3]) + 18
    crop = a.crop((x0, y0, x1, y1)).resize(((x1 - x0) * 3, (y1 - y0) * 3), Image.NEAREST)
    d = ImageDraw.Draw(crop)
    for i, (px, py, pw, ph) in enumerate(plates):
        box = (int(px) - 4, int(py) - 6, int(px + pw) + 4, int(py + ph) + 14)
        def bbox(im):
            m = ImageChops.difference(im.crop(box), b.crop(box)).convert("L").point(lambda v: 255 if v > 24 else 0)
            bb = m.getbbox(); return None if bb is None else (bb[0] + box[0], bb[1] + box[1], bb[2] + box[0], bb[3] + box[1])
        full = bbox(a); star = bbox(c)
        face = (px + 1.5 * ps, py + 1.5 * ps, px + pw - 1.5 * ps, py + ph - 1.5 * ps)   # inside the 1-UI edge line (_p6: r = 1..size-1, line 1 UI wide)
        fcx = (face[0] + face[2]) / 2; fcy = (face[1] + face[3]) / 2
        scx = (star[0] + star[2]) / 2; scy = (star[1] + star[3]) / 2
        rows.append(f"{R} tab{i+1}: face y {face[1]:.1f}-{face[3]:.1f} (centre {fcy:.1f}) · star+outline ink y {star[1]}-{star[3]} (centre {scy:.1f}) → {scy - fcy:+.1f} px low, x {scx - fcx:+.1f} px · gap top {star[1] - face[1]:.1f} bottom {face[3] - star[3]:.1f} · with shadow ink bottom {full[3]} ({face[3] - full[3]:+.1f} px to face bottom)")
        S = lambda v, o: (v - o) * 3
        d.rectangle((S(face[0], x0), S(face[1], y0), S(face[2], x0), S(face[3], y0)), outline=(60, 255, 90))
        d.rectangle((S(star[0], x0), S(star[1], y0), S(star[2], x0) - 1, S(star[3], y0) - 1), outline=(255, 60, 60))
        d.line((S(face[0], x0), S(fcy, y0), S(face[2], x0), S(fcy, y0)), fill=(60, 255, 90))
        d.line((S(star[0], x0), S(scy, y0), S(star[2], x0), S(scy, y0)), fill=(255, 60, 60))
    crop.save(f"{DST}/s339u4n-C-cause-{R}.png")
print("\n".join(rows))
