import sys
from PIL import Image, ImageDraw, ImageFont
Z = sys.argv[1]; OUT = sys.argv[2]; FONT = sys.argv[3]
F = lambda s: ImageFont.truetype(FONT, s)
BG = (24, 24, 28); INK = (235, 235, 240); DIM = (160, 160, 170)
def crop(f, box, scale):
    im = Image.open(f"{Z}/{'sw' if f.startswith('SW') else 'prep'}/{f}.png").convert("RGB").crop(box)
    return im.resize((int(im.width * scale), int(im.height * scale)), Image.LANCZOS)
SHOP = (505, 0, 720, 205); BENCH = (690, 668, 905, 890); ROW = (770, 350, 915, 470); FXB = (690, 150, 990, 470); SW = (690, 380, 1050, 740)
def lv2_cells(k):
    a = "now" if k == "now" else k
    if k == "gold":
        return [crop("B_gold", SHOP, 1) if False else None, crop("B_gold", BENCH, 1), crop("B_gold", ROW, 2), crop("FX_gold_t075", FXB, 0.75), crop("SW3_now_d1", SW, 0.6), crop("SW3_now_d0", SW, 0.6)]
    return [crop(f"A_{a}", SHOP, 1), crop(f"B_{a}", BENCH, 1), crop(f"B_{a}", ROW, 2), crop(f"FX_{a}_t075", FXB, 0.75), crop(f"SW2_{a}_d1", SW, 0.6), crop(f"SW2_{a}_d0", SW, 0.6)]
def sheet(title, sub, heads, rows, cells_of, out):
    cw = [c.width if c else 215 for c in cells_of(rows[0][0])]
    rh = max(c.height for c in cells_of(rows[0][0]) if c)
    LW = 300; G = 10; TH = 110; HH = 34
    W = LW + sum(cw) + G * (len(cw) + 1); H = TH + HH + len(rows) * (rh + G) + 20
    S = Image.new("RGB", (W, H), BG); d = ImageDraw.Draw(S)
    d.text((20, 16), title, font=F(30), fill=INK); d.text((20, 60), sub, font=F(18), fill=DIM)
    x = LW + G
    for h, w in zip(heads, cw):
        d.text((x + 4, TH + 4), h, font=F(17), fill=DIM); x += w + G
    y = TH + HH
    for k, name, hexs in rows:
        col = tuple(int(hexs[i:i + 2], 16) for i in (1, 3, 5))
        d.rectangle((20, y + 10, 64, y + 54), fill=col, outline=(90, 90, 96))
        d.text((76, y + 6), k if k not in ("now", "gold") else "", font=F(24), fill=INK)
        d.text((76 if k in ("now", "gold") else 116, y + 8), name, font=F(20), fill=INK)
        d.text((76, y + 40), hexs, font=F(18), fill=DIM)
        x = LW + G
        for c, w in zip(cells_of(k), cw):
            if c: S.paste(c, (x, y))
            else: d.text((x + 10, y + rh // 2 - 10), "(ไม่มี)", font=F(16), fill=DIM)
            x += w + G
        y += rh + G
    S.save(out)
LV2 = [("now", "ตอนนี้ ขาวอุ่น", "#FFF0D1"), ("s1", "เงินฟ้า (ค่า Lv1 เดิม)", "#9EB8E6"), ("s2", "เงินฟ้าอ่อน", "#B4C8EE"), ("s3", "เงินอ่อน", "#C8D4E8"), ("s4", "ฟ้าเงินเข้ม", "#8AA6E0"), ("s5", "เงินเทา", "#D6DCE4"), ("gold", "3 ดาว ทอง (คงเดิม เทียบ)", "#FFDB1F")]
sheet("s342zk  ดาว 2 ดวง (Lv2) — เลือก 1 สี (โทนเงิน หลังสลับ)", "ภาพจริงจากตัวอย่าง s342h/g ใส่สีตอนถ่าย · แถวดาวบนสนามขยาย ×2 · แสงสลับ = จังหวะสว่างสุด (t 0.5) · ทอง 3 ดวงเทียบไว้ ไม่เปลี่ยน",
      ["ร้าน: คำ UPGRADE", "การ์ดม้านั่ง 2 ดาว", "แถวดาวบนสนาม ×2", "เลเวลอัป (ดาวใหญ่ค้าง)", "แสงสลับ การ์ด→ตัว", "แสงสลับ ตัว→การ์ด"], LV2, lv2_cells, f"{OUT}/s342zk-sheet-lv2.png")
LV1 = [("now", "ตอนนี้ เงินฟ้า", "#9EB8E6"), ("w1", "ขาวอุ่น (ค่า 2 ดาวเดิม)", "#FFF0D1"), ("w2", "ขาวล้วน", "#FFFFFF"), ("w3", "ครีม", "#FFE4B0"), ("w4", "ขาวนวล", "#F4EEE6"), ("w5", "ทองแดงอ่อน", "#F0C090")]
def lv1_cells(k):
    return [crop(f"SW1_{k}_d1", SW, 0.7), crop(f"SW1_{k}_d0", SW, 0.7), crop("SW2_s1_d1", SW, 0.7)]
sheet("s342zk  Lv1 (ไม่มีดาว) แสงสลับ — เลือก 1 สี (โทนขาวอุ่น หลังสลับ)", "Lv1 ไม่มีดาว สีนี้เห็นแค่ตอนลากสลับตัว↔การ์ด · ช่องขวาสุด = 2 ดาว s1 ไว้เทียบว่าแยกกันออกไหม",
      ["แสงสลับ การ์ด→ตัว", "แสงสลับ ตัว→การ์ด", "เทียบ 2 ดาว s1 การ์ด→ตัว"], LV1, lv1_cells, f"{OUT}/s342zk-sheet-lv1.png")
print("ok")
