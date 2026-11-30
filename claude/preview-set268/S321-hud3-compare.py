# set 321 note 307: left column gold · reroll · lock — before (note 306) / after, PC + phone
from PIL import Image, ImageDraw, ImageFont
O = 'D:/GitHub/automon-scratch/out/'
sh = lambda t: Image.open(O + f's302_{t}/8_prepH_hybrid.png').convert('RGB')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
W = 900; fit = lambda im: im.resize((W, round(W * im.size[1] / im.size[0])), Image.LANCZOS)
pcl = (0, 0, 900, 330); phl = (0, 0, 760, 280)
rows = [(t, fit(im)) for t, im in [('ก่อน PC', sh('s321hud2_pc').crop(pcl)), ('ใหม่ PC', sh('s321hud3_pc').crop(pcl)),
        ('ก่อน มือถือ', sh('s321hud2_ph').crop(phl)), ('ใหม่ มือถือ', sh('s321hud3_ph').crop(phl))]]
S = Image.new('RGB', (W + 250, sum(r[1].size[1] + 14 for r in rows) + 10), (24, 26, 30)); d = ImageDraw.Draw(S); y = 10
for t, im in rows:
    d.text((12, y + im.size[1] // 2 - 16), t, font=f, fill=(240, 230, 200)); S.paste(im, (240, y)); y += im.size[1] + 14
S.save('S321-hud3-left.png')
for v in ('pc', 'ph'):
    im = sh(f's321hud3_{v}'); im.thumbnail((1400, 1400)); im.save(f'S321-hud3-full-{v}.png')
print('ok')
