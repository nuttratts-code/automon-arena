# set 418e sheet: r5-cards.jpg/png (gold cards under the creature cards, 1:1 screen px) + r5-small.png (36 px)
from PIL import Image, ImageDraw, ImageFont
S = "D:/GitHub/automon-scratch/s418-food/"; O = "claude/preview-set418/"
F = lambda n: ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", n)
BG = (13, 20, 30); INK = (235, 228, 210)
shop = Image.open(S + "out/f1-px-shop.png").convert("RGB").crop((632, 22, 1768, 238))
o = Image.new("RGB", (1330, 1640), BG); d = ImageDraw.Draw(o); y = 14
for t, tag in (("แบบ 1 พิกเซล (เม็ดเท่าตัวละคร)", "f1-px"), ("แบบ 2 สามมิติเนียน", "f1-3d")):
    d.text((32, y), t, font=F(34), fill=INK); y += 56
    o.paste(shop, (32, y)); y += 224
    o.paste(Image.open(S + "out/%s.png" % tag).convert("RGB").crop((326, 270, 1594, 771)), (32, y)); y += 501 + 28
o.crop((0, 0, 1330, y)).save(O + "r5-cards.jpg", quality=93)
N = ["pouch", "lantern", "shield"]
def small(tag, n, cut):                      # 36 px box; cut = without the loop
    m = Image.open(S + "f1/%s-%s.png" % (tag, n)).convert("RGBA")
    if cut: m = m.crop((0, m.height - round(m.height * 36 / 48), m.width, m.height)); m = m.crop(m.getbbox())
    k = 36 / m.height
    if k != 1: m = m.resize((max(1, round(m.width * k)), 36), Image.LANCZOS)
    b = Image.new("RGBA", (36, 36)); b.paste(m, ((36 - m.width) // 2, 0)); return b
rows = [("พิกเซล ตัดห่วงออก", "px1", 1), ("พิกเซล มีห่วง (ย่อ)", "px1", 0), ("3D ตัดห่วงออก", "s1", 1), ("3D มีห่วง (ย่อ)", "s1", 0)]
o = Image.new("RGB", (1180, 60 + 170 * 4), BG); d = ImageDraw.Draw(o)
d.text((330, 10), "ขนาดจริง 36 px", font=F(24), fill=INK); d.text((640, 10), "ขยาย 4 เท่า", font=F(24), fill=INK)
for j, (t, tag, cut) in enumerate(rows):
    yy = 56 + j * 170; d.text((24, yy + 54), t, font=F(24), fill=INK)
    for i, n in enumerate(N):
        s = small(tag, n, cut); s.save(S + "f1/s36-%s-%s%s.png" % (tag, n, "-cut" if cut else ""))
        o.paste(s, (330 + i * 64, yy + 54), s); b = s.resize((144, 144), 0); o.paste(b, (640 + i * 170, yy), b)
o.save(O + "r5-small.png")
