# set 321 note 306: gold row under reroll + one-row round box — before (note 305 c) / after, PC + phone, zoomed crops
from PIL import Image, ImageDraw, ImageFont
O = 'D:/GitHub/automon-scratch/out/'
sh = lambda t: Image.open(O + f's302_{t}/8_prepH_hybrid.png').convert('RGB')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
def sheet(rows, W, out):
    fit = lambda im: im.resize((W, round(W * im.size[1] / im.size[0])), Image.LANCZOS)
    rows = [(t, fit(im)) for t, im in rows]
    H = sum(r[1].size[1] + 14 for r in rows) + 10
    S = Image.new('RGB', (W + 250, H), (24, 26, 30)); d = ImageDraw.Draw(S); y = 10
    for t, im in rows:
        d.text((12, y + im.size[1] // 2 - 16), t, font=f, fill=(240, 230, 200)); S.paste(im, (240, y)); y += im.size[1] + 14
    S.save(out)
pcl = (0, 0, 900, 330); phl = (0, 0, 760, 280)        # shop plate left: lock / reroll / gold / Lv
pcb = (0, 860, 820, 1061); phb = (0, 620, 760, 780)   # round box
sheet([('ก่อน PC', sh('s321hud_c_pc').crop(pcl)), ('ใหม่ PC', sh('s321hud2_pc').crop(pcl)),
       ('ก่อน มือถือ', sh('s321hud_c_ph').crop(phl)), ('ใหม่ มือถือ', sh('s321hud2_ph').crop(phl))], 900, 'S321-hud2-gold.png')
sheet([('ก่อน PC', sh('s321hud_c_pc').crop(pcb)), ('ใหม่ PC', sh('s321hud2_pc').crop(pcb)),
       ('ก่อน มือถือ', sh('s321hud_c_ph').crop(phb)), ('ใหม่ มือถือ', sh('s321hud2_ph').crop(phb))], 900, 'S321-hud2-box.png')
for d in ('pc', 'ph'):
    im = sh(f's321hud2_{d}'); im.thumbnail((1400, 1400)); im.save(f'S321-hud2-full-{d}.png')
print('ok')
