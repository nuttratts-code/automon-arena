# set 339m round 2: V5 with 2 bought units (units cut from the real game shot r38port/out/s339f/1920x1061-prep-bought.png)
# Usage: python -I s339m_units.py <orig 1708 shot> <E4 shot> <outdir> <1920 prep-bought shot>
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 's339m_bench.py'), encoding='utf-8').read().split('NAMES = {')[0]
exec(src)
BOUGHT = sys.argv[4]
big = Image.open(BOUGHT).convert('RGB')
bA = np.array(big).astype(int)
# 1920 shot sockets: gold x 627+148i .. 747+148i, y 874..1013 ; socket 3 (i=2) is empty
BX0, BY0, BW, BH, BSTEP = 627, 874, 121, 140, 148
empty = bA[BY0:BY0 + BH, BX0 + 2 * BSTEP:BX0 + 2 * BSTEP + BW]
S = 960 / 1061   # game UI scales by height

def unit_sprite(i):
    cell = bA[BY0:BY0 + BH, BX0 + i * BSTEP:BX0 + i * BSTEP + BW]
    diff = np.abs(cell - empty).max(axis=2) > 18
    diff[:6, :] = False; diff[-6:, :] = False; diff[:, :6] = False; diff[:, -6:] = False   # skip the rim
    yy, xx = np.mgrid[0:BH, 0:BW]
    diff &= ((xx + yy) > 34) & (((BW - 1 - xx) + (BH - 1 - yy)) > 34)   # skip the cut-corner bevels
    rgba = np.dstack([cell, diff * 255]).astype('uint8')
    im = Image.fromarray(rgba)
    bb = im.getbbox()
    sp = im.crop(bb)
    sp = sp.resize((round(sp.width * S), round(sp.height * S)), Image.LANCZOS)
    # offset of the sprite from the cell centre, scaled
    cx = (bb[0] + bb[2]) / 2 - BW / 2; cy = (bb[1] + bb[3]) / 2 - BH / 2
    return sp, cx * S, cy * S

sprites = [unit_sprite(0), unit_sprite(1)]

def v5_with_units(rim):
    im = base.copy()
    im = erase_tray(im).convert('RGBA')
    im.paste(orig.crop(TRAY), (TRAY[0], TRAY[1]))
    for i in range(5):
        x, y = SX0 + STEP * i, SY0
        if i < 2:
            s = (sock_gold if rim == 'gold' else sock_black).copy()
            im.alpha_composite(s, (x, y))
            sp, ox, oy = sprites[i]
            # socket centre in the 1708 shot (gold ring 555..670 x, 793..914 y -> crop offsets 2..117, 2..123)
            ccx, ccy = x + 2 + 116 / 2, y + 2 + 122 / 2
            im.alpha_composite(sp, (round(ccx + ox - sp.width / 2), round(ccy + oy - sp.height / 2)))
        else:
            im.alpha_composite(socket('black'), (x, y))
    return im.convert('RGB')

rows = []
for rim, name in [('black', 'V5 · ช่องมีตัว ขอบดำ (เหมือนช่องว่าง)'), ('gold', 'V5 · ช่องมีตัว ขอบทอง (ช่องว่างขอบดำ)')]:
    im = v5_with_units(rim)
    im.save(f'{OUT}/s339m-V5-units-{rim}.png')
    rows.append((name, im.crop((0, 720, W, H))))
rh = 240 + 44
sheet = Image.new('RGB', (W, 60 + rh * len(rows)), (18, 20, 24))
dr = ImageDraw.Draw(sheet)
dr.text((16, 14), 'set 339m รอบ 2 · V5 ตอนซื้อมา 2 ตัว · ตำแหน่งเดิม x 880', font=fontb, fill=(255, 230, 120))
for i, (n, c) in enumerate(rows):
    y = 60 + rh * i
    dr.text((16, y + 8), n, font=font, fill=(235, 235, 235))
    sheet.paste(c, (0, y + 44))
sheet.save(f'{OUT}/s339m-sheet2-V5-units.png')
z = Image.new('RGB', (2 * 330, 2 * 175), (18, 20, 24))
for i, (n, c) in enumerate(rows):
    z.paste(c.crop((520, 40, 850, 215)), (0, 0) if i == 0 else (330, 0))
z.crop((0, 0, 660, 175)).resize((1320, 350), Image.NEAREST).save(f'{OUT}/s339m-sheet2-zoom.png')
print('ok')
