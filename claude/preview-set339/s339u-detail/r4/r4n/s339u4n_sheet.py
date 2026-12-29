# r4n sheet per size: B1 header (1 tribe · PL-2 · HL-5) ×3 · A while dragging (board unit, bench card) · C tab ★ cause
import sys, re
from PIL import Image, ImageDraw, ImageFont, ImageChops
OUT, LOG, DST, FONT = sys.argv[1:5]
F = ImageFont.truetype(FONT, 26)
TH = {"1600x900": (1.875, 43.2, 129.6), "1920x1061": (2.21041666666667, 41.9, 125.7)}
def lab(im, t):
    c = Image.new("RGB", (im.width, im.height + 40), (24, 26, 30)); c.paste(im, (0, 40))
    ImageDraw.Draw(c).text((8, 4), t, font=F, fill=(235, 235, 235)); return c
def stack(ims, horiz=False, gap=16):
    W = sum(i.width for i in ims) + gap * (len(ims) - 1) if horiz else max(i.width for i in ims)
    H = max(i.height for i in ims) if horiz else sum(i.height for i in ims) + gap * (len(ims) - 1)
    c = Image.new("RGB", (W, H), (12, 13, 16)); o = 0
    for i in ims:
        c.paste(i, (o, 0) if horiz else (0, o)); o += (i.width if horiz else i.height) + gap
    return c
for R, (ps, s3, tw) in TH.items():
    log = open(f"{LOG}/s339u4n_check_{R}.log", encoding="utf-8", errors="ignore").read()
    d1, d2 = [float(v) for v in re.findall(r"S339U4N_DIV 2_board2 screen_x=([\d.]+)", log)]
    tl = d1 - 19.0 * ps; tr_ = tl + tw * ps   # B-A1: gem slot = GEM_W 11 + 4 + 4
    im2 = Image.open(f"{OUT}/c{R}_2_board2.png").convert("RGB")
    best = None   # divider = a vertical run of lit pixels, 14 UI tall, within 3 px of the logged x (canvas offset)
    for x in range(int(d1) - 5, int(d1) + 6):
        st = None
        for y in range(int(im2.height * 0.2), int(im2.height * 0.45) + 1):
            lit = sum(im2.getpixel((x, y))) > 420
            if lit and st is None: st = y
            if not lit and st is not None:
                r = (abs((y - st) - 14 * ps), st, y - 1, x); best = r if best is None or r < best else best; st = None
    hy0, hy1 = best[1], best[2]
    box = (int(tl) - 12, hy0 - 10, int(tr_) + 12, hy1 + 10)
    hdr = []
    for n, t in (("1_board1", "1 เผ่า"), ("2_board2", "PL-2 เพลิงเผา+สายฟ้า"), ("8_hl5", "HL-5 เหล็กกล้า+เพลิงเผา (ยาวสุด)")):
        c = Image.open(f"{OUT}/c{R}_{n}.png").convert("RGB").crop(box)
        c = c.resize((c.width * 3, c.height * 3), Image.NEAREST)
        dd = ImageDraw.Draw(c)
        for x in (tl, tr_):   # table edges (yellow ticks)
            X = int((x - box[0]) * 3); dd.line((X, 0, X, 12), fill=(255, 220, 0)); dd.line((X, c.height - 12, X, c.height), fill=(255, 220, 0))
        hdr.append(lab(c, f"B1 (B-A1) {t} · {R} ×3"))
    # A: whole screen while dragging, half size
    A = []
    for n, t in (("3_dragging", "A ลากตัวบนสนาม (เคยมีเส้นขาว)"), ("6_bench_dragging", "A ลากการ์ดม้านั่ง ขณะแผงตัวบนสนามเปิดอยู่")):
        c = Image.open(f"{OUT}/c{R}_{n}.png").convert("RGB"); c = c.resize((c.width // 2, c.height // 2), Image.LANCZOS)
        A.append(lab(c, f"{t} · {R} ย่อ 50%"))
    # C: tabs ×3 with face centre (green) and star+outline centre (red)
    plates = [tuple(map(float, m)) for m in re.findall(r"S339U4N_STAR 1_board1 n=\d .*?plate_screen=\[P: \(([\d.]+), ([\d.]+)\), S: \(([\d.]+), ([\d.]+)\)\]", log)]
    a = Image.open(f"{OUT}/c{R}_1_board1.png").convert("RGB"); b = Image.open(f"{OUT}/c{R}_1_board1_nostar.png").convert("RGB"); ns = Image.open(f"{OUT}/c{R}_1_board1_noshadow.png").convert("RGB")
    x0 = int(plates[0][0]) - 10; y0 = int(plates[0][1]) - 10; x1 = int(plates[2][0] + plates[2][2]) + 10; y1 = int(plates[0][1] + plates[0][3]) + 12
    cc = a.crop((x0, y0, x1, y1)).resize(((x1 - x0) * 3, (y1 - y0) * 3), Image.NEAREST); dd = ImageDraw.Draw(cc)
    L = b.convert("L")
    for (px, py, pw, ph) in plates:
        cx = int(px + pw * 0.3); col = [L.getpixel((cx, y)) for y in range(int(py) - 6, int(py + ph) + 6)]; n_ = len(col)
        top = max(range(0, n_ // 2), key=lambda k: col[k]) + int(py) - 6 + 1; bot = max(range(n_ // 2, n_), key=lambda k: col[k]) + int(py) - 6
        bx = (int(px) - 4, int(py) - 6, int(px + pw) + 4, int(py + ph) + 14)
        m = ImageChops.difference(ns.crop(bx), b.crop(bx)).convert("L").point(lambda v: 255 if v > 10 else 0).getbbox()
        sy0, sy1 = m[1] + bx[1], m[3] + bx[1]
        fc = (top + bot) / 2; sc = (sy0 + sy1) / 2
        for y, colr in ((fc, (60, 255, 90)), (sc, (255, 60, 60))):
            Y = int((y - y0) * 3); dd.line((int((px - x0) * 3), Y, int((px + pw - x0) * 3), Y), fill=colr, width=2)
    C = lab(cc, f"C ดาวบนปุ่ม หลังแก้ · {R} ×3 · เขียว = กลางพื้นปุ่ม · แดง = กลางดาว(+ขอบดำ)")
    sheet = stack([stack(hdr), stack(A, horiz=True), C])
    sheet.save(f"{DST}/s339u4n-{R}-sheet.png")
    print(R, sheet.size, "header y", hy0, hy1, "table", round(tl), round(tr_))
