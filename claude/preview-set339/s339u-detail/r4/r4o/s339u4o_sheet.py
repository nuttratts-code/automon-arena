# s339u-detail r4o sheets: badge mock V1 | V2 (on the r4o Godot shots) + Godot fixes before (r4n) | after (r4o)
# Usage: python s339u4o_sheet.py <r4n shots> <r4o shots> <mock dir> <out dir>
import sys
from PIL import Image, ImageDraw, ImageFont
N4, O4, MK, OUT = sys.argv[1:5]
F = ImageFont.truetype(r"C:/Windows/Fonts/tahoma.ttf", 22)
RISE = 15.216464853088
GEO = {"1920x1061": dict(ox=1318.34, oy=298.41, sx=2.2104, W=254.72, H=237.58),
       "1600x900": dict(ox=1099.77, oy=253.13, sx=1.875, W=258.6, H=237.58)}

def z(im, box, k):
    c = im.crop(tuple(int(round(v)) for v in box))
    return c.resize((c.width * k, c.height * k), Image.NEAREST)

def name_max(im, box):
    px = sorted(im.crop(box).convert("RGB").getdata(), key=sum)
    return px[-1]

for R, g in GEO.items():
    ox, oy, sx, W, H = g["ox"], g["oy"], g["sx"], g["W"], g["H"]
    sh = 2 * RISE * sx   # content moved down on screen by 2 × rise (panel top + content offset)
    rows = []
    # 1 badge mock: whole panel, V1 | V2 (HL-5 rare)
    pb = (ox - 24, oy - RISE * sx - 22, ox + W * sx + 24, oy + H * sx + 10)
    a = Image.open(f"{MK}/s339u4o-{R}-3_hl5-V1.png"); b = Image.open(f"{MK}/s339u4o-{R}-3_hl5-V2.png")
    rows.append(("ป้ายเพชร mock · HL-5 · ซ้าย V1 พื้นแผงตามขอบอ้อม · ขวา V2 พื้นแผงสี่เหลี่ยมเดิม · " + R + " x1", [z(a, pb, 1), z(b, pb, 1)]))
    # 2 badge zoom ×3: rare + mute, V1 | V2
    m = ox + W * sx / 2
    zb = (m - 52 * sx, oy - RISE * sx - 10, m + 52 * sx, oy + (RISE + 6) * sx + 10)
    for case, lab in [("3_hl5", "หายาก (ฟ้า)"), ("1_board1", "ธรรมดา (เทา)")]:
        a = Image.open(f"{MK}/s339u4o-{R}-{case}-V1.png"); b = Image.open(f"{MK}/s339u4o-{R}-{case}-V2.png")
        rows.append((f"ป้ายเพชร x3 · {lab} · ซ้าย V1 · ขวา V2", [z(a, zb, 3), z(b, zb, 3)]))
    # 3 tab ★: before (r4n) | after (r4o, no shadow) ×2
    o_hl = Image.open(f"{O4}/c{R}_3_hl5.png"); n_hl = Image.open(f"{N4}/c{R}_8_hl5.png")
    ty_new = oy + (7 + RISE + 92 + 4) * sx
    tb = (ox + 6 * sx, ty_new - 4, ox + (W - 6) * sx, ty_new + 22 * sx)
    tb_old = (tb[0], tb[1] - sh, tb[2], tb[3] - sh)
    rows.append(("ดาวบนปุ่ม x2 · บน = r4n (มีเงา) · ล่าง = r4o (ไม่มีเงา)", [z(n_hl, tb_old, 2)]))
    rows.append(("", [z(o_hl, tb, 2)]))
    # 4 header ×3: before | after (HL-5 2 tribes, board1 1 tribe)
    hy = oy + (7 + RISE + 4.5) * sx
    hb = (ox + 117 * sx, hy - 6, ox + (W - 4) * sx, hy + 18 * sx)
    hb_old = (hb[0] - 0, hb[1] - sh, hb[2], hb[3] - sh)
    o_b1 = Image.open(f"{O4}/c{R}_1_board1.png"); n_b1 = Image.open(f"{N4}/c{R}_1_board1.png")
    rows.append(("หัวแผง x3 · บน = r4n · ล่าง = r4o (ไอคอนแบบบนการ์ด ย่อถูกวิธี · ไม่มีเพชร) · HL-5 2 เผ่า", [z(n_hl, hb_old, 3)]))
    rows.append(("", [z(o_hl, hb, 3)]))
    rows.append(("หัวแผง x3 · 1 เผ่า · บน = r4n · ล่าง = r4o (อยู่กลาง)", [z(n_b1, hb_old, 3)]))
    rows.append(("", [z(o_b1, hb, 3)]))
    # 5 names ×4: shop · panel card · bench, before | after
    k = sx / 2.2104
    shop = tuple(v * k for v in (636, 206, 720, 230)); bench = tuple(v * k for v in (408, 988, 492, 1012))
    card_new = (ox + 13 * sx, oy + (7 + RISE + 75) * sx, ox + 52 * sx, oy + (7 + RISE + 88) * sx)
    card_old = (card_new[0], card_new[1] - sh, card_new[2], card_new[3] - sh)
    nb = [z(n_hl, shop, 4), z(n_hl, card_old, 4), z(n_hl, bench, 4)]
    na = [z(o_hl, shop, 4), z(o_hl, card_new, 4), z(o_hl, bench, 4)]
    mx_b = [name_max(n_hl, tuple(int(v) for v in bx)) for bx in (shop, card_old, bench)]
    mx_a = [name_max(o_hl, tuple(int(v) for v in bx)) for bx in (shop, card_new, bench)]
    rows.append((f"ชื่อการ์ด x4 · ร้าน · แผง · ม้านั่ง · บน = r4n สว่างสุด {mx_b} · ล่าง = r4o ขาวล้วน {mx_a}", nb))
    rows.append(("", na))
    Wd = max(sum(p.width for p in ps) + 16 * (len(ps) - 1) for _, ps in rows) + 20
    Hd = sum(max(p.height for p in ps) + (36 if t else 8) for t, ps in rows) + 20
    sheet = Image.new("RGB", (Wd, Hd), (22, 22, 26)); d = ImageDraw.Draw(sheet); y = 8
    for t, ps in rows:
        if t:
            d.text((10, y), t, fill=(235, 235, 235), font=F); y += 32
        x = 10
        for p in ps:
            sheet.paste(p, (x, y)); x += p.width + 16
        y += max(p.height for p in ps) + 8
    sheet.save(f"{OUT}/s339u4o-{R}-sheet.png")
    print(R, sheet.size, "names before", mx_b, "after", mx_a)
