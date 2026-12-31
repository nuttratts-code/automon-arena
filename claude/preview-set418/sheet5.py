# set 418f sheet: r6-cards.jpg (gold cards, 1:1 screen px, two sizes) + r6-small.png (36 px). Run in this folder
from PIL import Image, ImageDraw, ImageFont
S = "D:/GitHub/automon-scratch/s418-food/"
F = lambda n: ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", n)
BG = (13, 20, 30); INK = (235, 228, 210)
shop = Image.open(S + "out/f1-nc4-shop.png").convert("RGB").crop((632, 22, 1768, 238))
o = Image.new("RGB", (1330, 1640), BG); d = ImageDraw.Draw(o); y = 14
d.text((32, y), "ตัวละครบนการ์ดร้าน (ไว้เทียบเม็ดพิกเซล)", font=F(30), fill=INK); y += 52
o.paste(shop, (32, y)); y += 236
for t, tag in (("ขนาด 1: เม็ดเท่าตัวละคร", "f1-nc4"), ("ขนาด 2: ใหญ่ขึ้น 1 ขั้น", "f1-nc5")):
    d.text((32, y), t, font=F(30), fill=INK); y += 52
    o.paste(Image.open(S + "out/%s.png" % tag).convert("RGB").crop((326, 270, 1594, 771)), (32, y)); y += 501 + 24
o.crop((0, 0, 1330, y)).save("r6-cards.jpg", quality=93)
o = Image.new("RGB", (1000, 220), BG); d = ImageDraw.Draw(o)
d.text((30, 10), "ขนาดจริง 36 px", font=F(24), fill=INK); d.text((340, 10), "ขยาย 4 เท่า", font=F(24), fill=INK)
for i, n in enumerate(("pouch", "lantern", "shield")):
    s = Image.open(S + "f1/nc-36-%s.png" % n); o.paste(s, (30 + i * 64, 110), s)
    b = s.resize((144, 144), 0); o.paste(b, (340 + i * 200, 56), b)
o.save("r6-small.png")
