# set 347 r2 (10 Dec 2026, chat 2) — icon sample sheet BEFORE the GPT call (memory show-sample-before-gpt, ui-preview 5c list sheet).
# Old icons (owner B: all 4): rune book "0" · enemy skull "100%" · legend notepad · gear placeholder. Owner C1: book → ปิ่นโต (food, set 346 A1).
# Style ref = S336t GPT 2 family (claude/preview-set336/S336t-gpt2-*.png, flat 2-tone, no outline — set 336 owner pick).
# Treatments T1/T2/T3 = open options from 339p (① outline ② dark plate ③ colour), drawn with the OLD shapes as stand-ins.
# Run: python s347r2_icons.py <r1 base.png> <r2 shop shot.png> <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops

BASE, SHOP, OUT = sys.argv[1:4]
G = "D:/GitHub/automon-scratch/s342h/g/data"
FB = G + "/fonts/IBMPlexSansThai-SemiBold.ttf"; FR = G + "/fonts/IBMPlexSansThai-Regular.ttf"
S336 = "D:/GitHub/automon-arena/claude/preview-set336/S336t-gpt2-%s.png"
BG = (16, 22, 30, 255); INK = (240, 238, 230, 255); DIM = (170, 182, 192, 255); GOLD = (240, 200, 96, 255)
F = lambda px, b=True: ImageFont.truetype(FB if b else FR, px, layout_engine=ImageFont.Layout.RAQM)
base = Image.open(BASE).convert("RGBA"); shop = Image.open(SHOP).convert("RGBA")
W, H = 1600, 1320
im = Image.new("RGBA", (W, H), BG); d = ImageDraw.Draw(im)
def T(x, y, t, px=24, col=INK, b=True, a="la"): d.text((x, y), t, font=F(px, b), fill=col, anchor=a)

def x2(img, k): return img.resize((round(img.width * k), round(img.height * k)), Image.NEAREST)

T(40, 24, "set 347 r2 · ไอคอนเก่า 4 ตัว → ชุดใหม่  (ตัวอย่างก่อนส่ง GPT)", 34)
# ① now
y = 90; T(40, y, "1 · ตอนนี้ในเกม (ของเก่า, Kenney) — ขยาย ×2", 26, GOLD); y += 44
row = base.crop((1095, 282, 1395, 336)); gear = shop.crop((1505, 8, 1595, 84))
im.alpha_composite(x2(row, 2), (40, y)); im.alpha_composite(x2(gear, 2), (720, y - 22))
T(40, y + 118, "หนังสือ = จำนวนรูน → จะเป็น ปิ่นโต  ·  หัวกะโหลก = ความแรงศัตรู", 21, DIM, False); T(40, y + 148, "สมุดโน้ต = เปิดคำอธิบายไอคอน", 21, DIM, False)
T(720, y + 152, "เฟือง = เปิดเมนู (ตัวชั่วคราว)", 21, DIM, False)
T(1000, y + 10, "ปัญหา: สีครีมแบน ไม่มีขอบ", 21, DIM, False); T(1000, y + 40, "ขอบเป็นขั้นบันได จมหายบนหญ้าสว่าง", 21, DIM, False)
T(1000, y + 70, "ไม่เข้าชุดกับไอคอนใหม่ด้านล่าง", 21, DIM, False)

# ② style ref
y = 330; T(40, y, "2 · ชุดใหม่ที่มีแล้ว (S336t) = เรฟสไตล์ที่จะแนบให้ GPT", 26, GOLD); y += 46
x = 40
for n in ["reroll", "lockopen", "lockshut", "heart", "trophy", "coin"]:
    ic = Image.open(S336 % n).convert("RGBA"); k = 110 / ic.height; ic = ic.resize((round(ic.width * k), 110), Image.LANCZOS)
    im.alpha_composite(ic, (x, y)); x += ic.width + 26
hdr = base.crop((112, 24, 500, 206)); im.alpha_composite(hdr, (W - 40 - hdr.width, y - 30))
T(40, y + 124, "เทาอ่อน แบน 2 โทน ไม่มีเส้นขอบ · สีเฉพาะบางตัว (หัวใจแดงหม่น เหรียญทองหม่น)", 21, DIM, False)
T(W - 40 - hdr.width, y + 158, "ในเกม (หัวร้าน)", 19, DIM, False)

# ③ treatments on grass — old shapes tinted to the S336t grey as stand-ins
y = 600; T(40, y, "3 · แบบวางบนหญ้า — ใช้รูปเก่าแทนไปก่อน (รูปทรงจริง GPT วาด) · บน = ขยาย ×1.7 · ล่าง = ขนาดจริง", 26, GOLD); y += 46
lk = Image.open(S336 % "lockopen").convert("RGBA").resize((64, 76))
px = [p for p in lk.get_flattened_data() if p[3] > 200]; px.sort(key=lambda p: sum(p[:3])); LIGHT = px[len(px) * 3 // 4][:3]; DARK = px[len(px) // 5][:3]
grass = base.crop((785, 282, 1085, 336))
def sil(n, h=38):
    s = Image.open(G + "/ui_icons/%s.png" % n).convert("RGBA").resize((h, h), Image.NEAREST); a = s.split()[3]
    top = Image.new("RGBA", s.size, LIGHT + (255,)); bot = Image.new("RGBA", s.size, DARK + (255,))
    m = Image.linear_gradient("L").resize(s.size).point(lambda v: 255 if v > 150 else 0)   # 2-tone split: lower part darker
    c = Image.composite(bot, top, m); c.putalpha(a); return c
def outline(c, px=1):
    a = c.split()[3].filter(ImageFilter.MaxFilter(2 * px + 1)); o = Image.new("RGBA", c.size, (8, 10, 14, 255)); o.putalpha(a)
    pad = Image.new("RGBA", c.size); pad.alpha_composite(o); pad.alpha_composite(c); return pad
def shadow(dst, c, xy, a=150):
    s = Image.new("RGBA", c.size, (0, 5, 15, a)); s.putalpha(ImageChops.multiply(c.split()[3], Image.new("L", c.size, a)))
    dst.alpha_composite(s, (xy[0] + 2, xy[1] + 2)); dst.alpha_composite(c, xy)
def row_img(kind):
    r = grass.copy(); rd = ImageDraw.Draw(r)
    if kind == 3:
        pl = Image.open(G + "/ui_shop/m338_info_fill.png").convert("RGBA").resize((290, 48)); r.alpha_composite(pl, (5, 3))
    x = 12
    for n, t in [("rune", "0"), ("enemy", "100%"), ("legend", None)]:
        c = sil(n); c2 = Image.new("RGBA", (c.width + 4, c.height + 4)); c2.alpha_composite(c, (2, 2))
        if kind == 2: c2 = outline(c2)
        shadow(r, c2, (x, 6)) if kind != 2 else r.alpha_composite(c2, (x, 6)); x += c2.width + 6
        if t:
            f = F(28)
            if kind == 2: rd.text((x, 27), t, font=f, fill=LIGHT + (255,), anchor="lm", stroke_width=1, stroke_fill=(8, 10, 14))
            else: rd.text((x + 2, 29), t, font=f, fill=(0, 5, 15, 150), anchor="lm"); rd.text((x, 27), t, font=f, fill=LIGHT + (255,), anchor="lm")
            x += round(f.getlength(t)) + 16
    return r
labels = ["T1 ชุด S336t ล้วน (เงาจาง ไม่มีขอบ)", "T2 + ขอบดำ 1 px แบบถ้วย/หัวใจ (แนะนำ)", "T3 + แผ่นรองเข้มใต้แถว"]
for i, lab in enumerate(labels):
    xx = 40 + i * 520; r = row_img(i + 1)
    im.alpha_composite(r.resize((r.width * 5 // 3, r.height * 5 // 3), Image.NEAREST), (xx, y))
    im.alpha_composite(r, (xx, y + 100)); T(xx, y + 166, lab, 21, INK if i == 1 else DIM, False)

# ④ brief draft
y = 900; T(40, y, "4 · ร่างคำสั่ง GPT (ส่งครั้งเดียว หลังคุณสั่งแก้ครบ)", 26, GOLD); y += 48
for line in ["1. วาด 4 ไอคอนในภาพเดียว แถวเดียว เรียง: ปิ่นโต · หัวกะโหลก · สมุดโน้ต · เฟือง",
             "2. สไตล์เดียวกับชุด S336t (แนบภาพชุดนั้น): เทาอ่อนนูน แบน 2 โทน ไม่มีเส้นขอบ",
             "3. ปิ่นโต = ปิ่นโตไทย 3 ชั้นมีหูหิ้ว (แทนอาหารที่ถืออยู่) · หัวกะโหลก = ความแรงศัตรู",
             "    สมุดโน้ต = เปิดคำอธิบาย · เฟือง = เปิดเมนู (วางบนแผ่นปุ่มแบบปุ่มสุ่ม/ล็อก)",
             "4. พื้นหลังม่วงแดง (magenta) · ไม่มีตัวหนังสือ · ขอ 2 แบบ",
             "5. ขอบดำ / แผ่นรอง (T2/T3) ใส่เองทีหลังตามที่เลือก — ไม่ให้ GPT วาด",
             "6. ขนาดในเกมเท่าของเดิม (สูง ~38 px ที่จอ 1600)"]:
    T(60, y, line, 23, INK, False); y += 40
y += 20; T(40, y, "ส่งให้ GPT: เฉพาะภาพชุด S336t + ภาพนี้ส่วน 1 (ไม่มีข้อมูลอื่น)", 20, DIM, False)
im.convert("RGB").save(OUT, optimize=True); print("ok", OUT)
