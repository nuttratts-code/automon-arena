# set 321 note 305: round box (before / after) + gold tab spots c / l / r, PC + phone
# usage (inside claude/preview-set268): python S321-hud-compare.py -> S321-hud-tab.png + S321-hud-box.png + S321-hud-<c|l|r>-full-<pc|ph>.png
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
names = {'c': 'กลางแผง', 'l': 'เหนือล็อก/สุ่ม', 'r': 'เหนือการ์ดขวา'}
pct = (0, 0, 1920, 240); pht = (0, 0, 1688, 230)    # top strip (shop plate + tab)
rows = []
for s in 'clr':
    rows += [(f'{s} {names[s]} PC', sh(f's321hud_{s}_pc').crop(pct)), (f'{s} มือถือ', sh(f's321hud_{s}_ph').crop(pht))]
sheet(rows, 1500, 'S321-hud-tab.png')
pcb = (0, 840, 820, 1061); phb = (0, 600, 760, 780)  # round box, bottom-left
sheet([('ก่อน PC', sh('s321r6_t6_x1_pc').crop(pcb)), ('ใหม่ PC', sh('s321hud_c_pc').crop(pcb)),
       ('ก่อน มือถือ', sh('s321r6_t6_x0_ph').crop(phb)), ('ใหม่ มือถือ', sh('s321hud_c_ph').crop(phb))], 900, 'S321-hud-box.png')
for s in 'clr':
    for d in ('pc', 'ph'):
        im = sh(f's321hud_{s}_{d}'); im.thumbnail((1400, 1400)); im.save(f'S321-hud-{s}-full-{d}.png')
print('ok')
