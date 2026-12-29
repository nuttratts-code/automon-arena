# set 347 r2: compare sheet — old vs GPT 1 vs GPT 2 (status row + gear crops ×2 from the real 1600 shots, keyed icons big).
# Run: python s347r2_compare.py <out.png>   (inside r2/)
import sys
from PIL import Image, ImageDraw, ImageFont
G = "D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-SemiBold.ttf"
F = lambda px: ImageFont.truetype(G, px, layout_engine=ImageFont.Layout.RAQM)
rows = [("ของเก่า", "s347r2-1-shop-gear.png", None), ("GPT แบบ 1", "s347r2-5-icons-gpt1.png", "gpt1"), ("GPT แบบ 2", "s347r2-5-icons-gpt2.png", "gpt2")]
W, RH = 1600, 400; im = Image.new("RGBA", (W, 70 + RH * 3), (16, 22, 30, 255)); d = ImageDraw.Draw(im)
d.text((30, 20), "set 347 r2 · ไอคอนใหม่จาก GPT (ขอบดำ 1 px · เทาอ่อน) — เลือก 1 แบบ · ซ้าย = ในจอจริง ×2 · ขวาบน = ขนาดจริง", font=F(26), fill=(240, 238, 230))
for i, (lab, shot, g) in enumerate(rows):
    y = 70 + i * RH; s = Image.open(shot).convert("RGBA")
    d.text((30, y + 6), lab, font=F(26), fill=(240, 200, 96))
    row = s.crop((1095, 270, 1415, 348)); im.alpha_composite(row.resize((row.width * 2, row.height * 2), Image.LANCZOS), (30, y + 46))
    gear = s.crop((1512, 10, 1588, 82)); im.alpha_composite(gear.resize((gear.width * 2, gear.height * 2), Image.LANCZOS), (700, y + 46))
    im.alpha_composite(s.crop((1095, 0, 1600, 348)).resize((505 * 3 // 4, 348 * 3 // 4), Image.LANCZOS), (W - 30 - 505 * 3 // 4, y + 6))
    im.alpha_composite(row, (30, y + 220)); im.alpha_composite(gear, (380, y + 222))
    if g:
        x = 520
        for n in ["pinto", "skull", "notepad", "gear"]:
            ic = Image.open("gpt/S347r2-%s-%s.png" % (g, n)).convert("RGBA"); k = 110 / ic.height
            im.alpha_composite(ic.resize((round(ic.width * k), 110), Image.LANCZOS), (x, y + 228)); x += round(ic.width * k) + 18
im.convert("RGB").save(sys.argv[1], optimize=True); print("ok")
