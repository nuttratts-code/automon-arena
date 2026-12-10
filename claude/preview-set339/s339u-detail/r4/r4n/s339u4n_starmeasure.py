# r4n C check: tab ★ (+ outline) ink centre vs the tab face, both from the image (face = inside the light edge line,
# found in a shot with the stars hidden; ink = diff of the no-shadow shot vs that shot)
import sys, re
from PIL import Image, ImageChops
OUT, LOG, PRE = sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "1_board1"
for R in ("1600x900", "1920x1061"):
    log = open(f"{LOG}/s339u4n_check_{R}.log", encoding="utf-8", errors="ignore").read()
    plates = [tuple(map(float, m)) for m in re.findall(r"S339U4N_STAR 1_board1 n=\d .*?plate_screen=\[P: \(([\d.]+), ([\d.]+)\), S: \(([\d.]+), ([\d.]+)\)\]", log)]
    b = Image.open(f"{OUT}/c{R}_{PRE}_nostar.png").convert("RGB"); c = Image.open(f"{OUT}/c{R}_{PRE}_noshadow.png").convert("RGB"); L = b.convert("L")
    for i, (px, py, pw, ph) in enumerate(plates):
        cx = int(px + pw * 0.3); cy = int(py + ph / 2)
        def peak(vals, lo, hi, axis):
            return max(range(lo, hi), key=lambda v: L.getpixel((cx, v)) if axis == "y" else L.getpixel((v, cy)))
        # light edge line: last bright row/col of the top/left line, first of the bottom/right line (search ±5 px of the expected edge)
        top = max(v for v in range(int(py) - 2, int(py) + 6) if L.getpixel((cx, v)) > 105) + 1
        bot = min(v for v in range(int(py + ph) - 6, int(py + ph) + 3) if L.getpixel((cx, v)) > 105)
        lef = max(v for v in range(int(px) - 2, int(px) + 8) if L.getpixel((v, cy)) > 100) + 1
        rig = min(v for v in range(int(px + pw) - 8, int(px + pw) + 3) if L.getpixel((v, cy)) > 100)
        bx = (int(px) - 4, int(py) - 6, int(px + pw) + 4, int(py + ph) + 14)
        m = ImageChops.difference(c.crop(bx), b.crop(bx)).convert("L").point(lambda v: 255 if v > 10 else 0).getbbox()
        s = (m[0] + bx[0], m[1] + bx[1], m[2] + bx[0], m[3] + bx[1])   # exclusive right/bottom
        print(f"{R} tab{i+1}: face x {lef}..{rig - 1} y {top}..{bot - 1} · ink x {s[0]}..{s[2] - 1} y {s[1]}..{s[3] - 1} · gap L {s[0] - lef} R {rig - s[2]} · T {s[1] - top} B {bot - s[3]} · off x {((s[0] + s[2]) - (lef + rig)) / 2:+.1f} y {((s[1] + s[3]) - (top + bot)) / 2:+.1f} px")
