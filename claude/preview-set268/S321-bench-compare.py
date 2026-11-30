# set 321: bench in game — target / before (z3) / now, PC crops + phone crop
from PIL import Image, ImageDraw, ImageFont
O = 'D:/GitHub/automon-scratch/out/'
T = Image.open('D:/GitHub/automon-arena/claude/preview-set301/S301-owner-target.webp').convert('RGB')
sx, sy = T.size[0] / 1400, T.size[1] / 788
pcb = (540, 850, 1540, 1061)
rows = [('เป้า', T.crop((int(430 * sx), int(630 * sy), int(1130 * sx), int(768 * sy))).resize((1000, 211), Image.LANCZOS)),
        ('ก่อน', Image.open(O + 's302_s307z3_pc/8_prepH_hybrid.png').convert('RGB').crop(pcb)),
        ('ตอนนี้ PC', Image.open(O + 's302_s321bench_pc/8_prepH_hybrid.png').convert('RGB').crop(pcb))]
ph = Image.open(O + 's302_s321bench_ph/8_prepH_hybrid.png').convert('RGB').crop((520, 625, 1270, 780))
rows.append(('ตอนนี้ มือถือ', ph.resize((1000, round(1000 * ph.size[1] / ph.size[0])), Image.LANCZOS)))
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 28)
H = sum(r[1].size[1] + 14 for r in rows) + 10
S = Image.new('RGB', (1240, H), (24, 26, 30)); d = ImageDraw.Draw(S); y = 10
for t, im in rows:
    d.text((12, y + im.size[1] // 2 - 16), t, font=f, fill=(240, 230, 200)); S.paste(im, (230, y)); y += im.size[1] + 14
S.save('S321-bench-ingame.png')
full = Image.open(O + 's302_s321bench_pc/8_prepH_hybrid.png').convert('RGB'); full.thumbnail((1400, 1400)); full.save('S321-bench-full-pc.png')
full = Image.open(O + 's302_s321bench_ph/8_prepH_hybrid.png').convert('RGB'); full.save('S321-bench-full-phone.png')
