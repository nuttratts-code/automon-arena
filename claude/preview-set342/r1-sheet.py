from PIL import Image, ImageDraw, ImageFont
f = ImageFont.truetype("C:/Windows/Fonts/LeelawUI.ttf", 22)
box = (700, 0, 1310, 236)
labs = [("s1_lift0", "ปัจจุบัน (ไม่ยก)"), ("s1_lift4", "L1 ยก 4 + ขยาย 3 %"), ("s1_lift5", "L2 ยก 5 + ขยาย 4 %"), ("s1_lift6", "L3 ยก 6 + ขยาย 5 %")]
w, h = box[2]-box[0], box[3]-box[1]
S = Image.new("RGB", (w*2+30, (h+40)*2+10), (24, 24, 28)); d = ImageDraw.Draw(S)
for i, (n, t) in enumerate(labs):
    x, y = 10 + (i % 2)*(w+10), 5 + (i//2)*(h+40)
    d.text((x, y), t, font=f, fill=(255, 230, 150))
    S.paste(Image.open(f"out1/{n}.png").convert("RGB").crop(box), (x, y+32))
S.save("preview/R1-lift-levels.png")
# zoom of card 3 only, x2
zb = (880, 0, 1125, 236)
Z = Image.new("RGB", ((zb[2]-zb[0])*2*4+50, (zb[3]-zb[1])*2+45), (24,24,28)); d = ImageDraw.Draw(Z)
for i, (n, t) in enumerate(labs):
    x = 10 + i*((zb[2]-zb[0])*2+10)
    d.text((x, 5), t, font=f, fill=(255,230,150))
    im = Image.open(f"out1/{n}.png").convert("RGB").crop(zb); Z.paste(im.resize((im.width*2, im.height*2), Image.NEAREST), (x, 40))
Z.save("preview/R1-lift-zoom.png")
