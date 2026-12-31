# set 418d: today | s1 | s2 side by side, same fixed frame for all, plus 36 px. python sheet3.py -> c/sheet-418d.png
from PIL import Image, ImageDraw, ImageFont
D = "D:/GitHub/automon-scratch/s418-food/c/"
BOX = (80, 120, 944, 984); CARD = (80, 170, 944, 860)      # same frames as sheet2.py
f = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 28); g = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 20)
S = Image.new("RGB", (1740, 1260), (13, 22, 31)); d = ImageDraw.Draw(S)
for n, (tag, t) in enumerate((("a", "เดิม (ผ่าน 30 ธ.ค.)"), ("s1", "A1 ลดนิดเดียว"), ("s2", "A2 ลดชัด"))):
    x = 20 + n * 575
    d.text((x, 14), t, font=f, fill=(230, 225, 210))
    for r, k in enumerate(("tomyum", "mango")):
        im = Image.open(D + "%s-%s.png" % (k, tag)).convert("RGBA")
        im.crop(CARD).save(D + "card-%s-%s.png" % (k, tag))
        b = im.crop(CARD).resize((555, 443), Image.LANCZOS); S.paste(b, (x, 60 + r * 600), b)
        sq = im.crop(BOX); y = 520 + r * 600
        for s, dx in ((72, 60), (36, 160)):
            z = sq.resize((s, s), Image.LANCZOS); S.paste(z, (x + dx, y + (72 - s) // 2), z)
            d.text((x + dx, y + 76), "%d px" % s, font=g, fill=(150, 160, 170))
        z = sq.resize((36, 36), Image.LANCZOS).resize((144, 144), Image.NEAREST); S.paste(z, (x + 250, y - 25), z)
        d.text((x + 400, y + 40), "36 px ขยาย", font=g, fill=(150, 160, 170))
S.save(D + "sheet-418d.png")
