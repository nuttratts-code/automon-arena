# r4p evidence sheet: card name before (r4n, fill 245) | after (r4o, fill 255), zoom + brightness map (read-only on shots)
import sys
from PIL import Image, ImageDraw, ImageFont
N4, O4, OUT = sys.argv[1:4]
F = ImageFont.truetype(r"C:/Windows/Fonts/tahoma.ttf", 20)
L = lambda p: 0.2126*p[0] + 0.7152*p[1] + 0.0722*p[2]
def z(im, b, k): c = im.crop(b); return c.resize((c.width*k, c.height*k), Image.NEAREST)
def cmap(im, b, k):
    c = im.crop(b).convert("RGB"); m = c.copy(); px = m.load(); n = [0, 0]
    for y in range(c.height):
        for x in range(c.width):
            v = L(c.getpixel((x, y)))
            if v >= 235: px[x, y] = (40, 230, 90); n[0] += 1
            elif v >= 120: px[x, y] = (240, 200, 40); n[1] += 1
            else: px[x, y] = tuple(int(q*0.35) for q in c.getpixel((x, y)))
    return m.resize((m.width*k, m.height*k), Image.NEAREST), n
rows = []
for R, sk, box in (("1920x1061", 1.0, (636, 208, 700, 227)), ("1600x900", 1600/1920*1.0, None)):
    if box is None:
        k = 1.875 / 2.2104; box = (530, 177, 584, 194)
    n = Image.open(f"{N4}/c{R}_8_hl5.png").convert("RGB"); o = Image.open(f"{O4}/c{R}_3_hl5.png").convert("RGB")
    K = 9 if R.startswith("1920") else 10
    rows.append((f"{R} · ชื่อบนการ์ดร้าน ×{K} · ซ้าย = r4n (สีชื่อ 245) · ขวา = r4o (สีชื่อ 255 ขาวล้วน)", [z(n, box, K), z(o, box, K)]))
    mn, cn = cmap(n, box, K); mo, co = cmap(o, box, K)
    pn = round(100*cn[0]/sum(cn)); po = round(100*co[0]/sum(co))
    rows.append((f"แผนที่ความสว่าง · เขียว = ขาวจริง (≥235) · เหลือง = ขอบจาง (120–235) · r4n เขียว {pn}% → r4o เขียว {po}% ของเนื้อตัวอักษร", [mn, mo]))
Wd = max(sum(p.width for p in ps) + 16*(len(ps)-1) for _, ps in rows) + 20
notes = ["หลักฐาน (วัดจากภาพจริง ไม่ได้แก้อะไร):",
         "1. สีเดิม 245 = ขาว 96% อยู่แล้ว → เปลี่ยนเป็น 255 จุดที่เปลี่ยนจริงสว่างขึ้นเฉลี่ย +7 (สูงสุด +11) จาก 255 = ตาแยกไม่ออก",
         "2. เส้นตัวอักษรหนาแค่ ~1.5–2 px (ฟอนต์ 7 = 15 px ที่ 1920, 13 px ที่ 1600) → แต่ละเส้นมีขอบจางเกือบทั้งเส้น",
         "3. ตัวอักษรถูกวางเหลื่อมครึ่ง/เศษพิกเซล (Godot วางตัวอักษรเล็กทีละ ¼ px) → เส้นตั้งของ F แตกเป็น 2 คอลัมน์ 205 | 254",
         "→ ส่วนที่ 'ขาวจริง' มีแค่ส่วนน้อย ที่เหลือเป็นเทาจางที่ขอบ จึงดูเทาเหมือนเดิมไม่ว่าจะตั้งสีขาวแค่ไหน"]
Hd = sum(max(p.height for p in ps) + 36 for _, ps in rows) + 30*len(notes) + 30
sh = Image.new("RGB", (Wd, Hd), (22, 22, 26)); d = ImageDraw.Draw(sh); y = 8
for t in notes: d.text((10, y), t, fill=(235, 235, 235), font=F); y += 30
y += 8
for t, ps in rows:
    d.text((10, y), t, fill=(235, 235, 235), font=F); y += 32; x = 10
    for p in ps: sh.paste(p, (x, y)); x += p.width + 16
    y += max(p.height for p in ps) + 4
sh.save(f"{OUT}/s339u4p-name-cause.png"); print(sh.size)
