# set 321: tribe row (set 212 chips) appears once the sample has a real team — PC + phone top-left, before / after
from PIL import Image, ImageDraw, ImageFont
O = 'D:/GitHub/automon-scratch/out/'
W = 900
def fit(im): return im.resize((W, round(W * im.size[1] / im.size[0])), Image.LANCZOS)
sh = lambda t: Image.open(O + f's302_{t}/8_prepH_hybrid.png').convert('RGB')
rows = [('ก่อน (ทีมว่าง) PC', fit(sh('s321info_a_pc').crop((0, 0, 900, 300)))),
        ('มีทีมจริง PC', fit(sh('s321team_pc').crop((0, 0, 900, 300)))),
        ('มีทีมจริง มือถือ', fit(sh('s321team_ph').crop((0, 0, 800, 280))))]
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
H = sum(r[1].size[1] + 14 for r in rows) + 10
S = Image.new('RGB', (W + 250, H), (24, 26, 30)); d = ImageDraw.Draw(S); y = 10
for t, im in rows:
    d.text((12, y + im.size[1] // 2 - 16), t, font=f, fill=(240, 230, 200)); S.paste(im, (240, y)); y += im.size[1] + 14
S.save('S321-team-tribes.png')
