# set 335d: 6 plate ideas under the board stat chips (PIL on the real board: s333_bg.png + Godot chips-only layer p3_x1.0_alpha.png)
import sys
from PIL import Image, ImageDraw, ImageFilter
GUI = sys.argv[1]; OUT = sys.argv[2]
bg = Image.open(GUI + '/data/ui_shop/s333/s333_bg.png').convert('RGBA')
chips = Image.open(GUI + '/out/s335/p3_x1.0_alpha.png').convert('RGBA')
S = 1920 / 868; D = 2  # px per scene unit · plate pixel dot (≈ chip dot 1.63 px)
ROWS = {  # cell: x, y, w, h (scene units, from S335ROW) · tribe · pills
 'b_0_0': (432.57, 244, 38.86, 9.6, 'bolt', ['hp', 'atk']),
 'b_1_0': (315.16, 244, 47.68, 9.6, 'spirit', ['hp', 'atk']),
 'b_2_0': (152.14, 244, 75.73, 9.6, 'steel', ['hp', 'atk', 'armor']),
 'b_0_1': (493.34, 356, 71.32, 9.6, 'wind', ['hp', 'atk', 'multi']),
 'b_1_1': (323.55, 356, 66.91, 9.6, 'fiend', ['hp', 'atk', 'heal']),
 'b_2_1': (140.34, 356, 71.32, 9.6, 'fire', ['hp', 'atk', 'burn']),
}
TRIBE = {'steel': (151,166,181), 'fire': (240,118,75), 'bolt': (240,196,69), 'wind': (76,196,158), 'spirit': (164,140,232), 'fiend': (224,86,111)}
DARK = {'hp': (38,120,56), 'atk': (140,30,44), 'armor': (48,90,150), 'heal': (30,110,90), 'burn': (132,66,22), 'multi': (102,85,140), 'shock': (132,110,28)}

def row_box(c):
    x, y, w, h = ROWS[c][:4]
    a = chips.crop((int(x*S)-4, int(y*S)-4, int((x+w)*S)+6, int((y+h)*S)+6))
    bb = a.getbbox()
    return (int(x*S)-4+bb[0], int(y*S)-4+bb[1], int(x*S)-4+bb[2], int(y*S)-4+bb[3])

def chip_boxes(c):
    x0, y0, x1, y1 = row_box(c)
    al = chips.crop((x0, y0, x1, y1)).split()[3]
    cols = [any(al.getpixel((i, j)) > 40 for j in range(al.height)) for i in range(al.width)]
    out, start, gap = [], None, 0
    for i, v in enumerate(cols + [False]*8):
        if v:
            if start is None: start = i
            gap = 0; end = i
        elif start is not None:
            gap += 1
            if gap >= 6: out.append((x0+start, y0, x0+end+1, y1)); start = None
    return out

def cut_rect(d, box, fill, cut=D*2, outline=None):
    x0, y0, x1, y1 = box
    pts = [(x0+cut, y0), (x1, y0), (x1, y1-cut), (x1-cut, y1), (x0, y1), (x0, y0+cut)]
    d.polygon(pts, fill=fill, outline=outline)

def pad(b, px, py): return (b[0]-px, b[1]-py, b[2]+px, b[3]+py)

def variant(n):
    lay = Image.new('RGBA', bg.size, (0,0,0,0)); d = ImageDraw.Draw(lay)
    for c in ROWS:
        rb = row_box(c)
        if n == 1:
            for b in chip_boxes(c): cut_rect(d, pad(b, D*2, D), (16,22,30,175))
        elif n == 2:
            cut_rect(d, pad(rb, D*3, D*2), (16,22,30,175))
        elif n == 3:
            for b, k in zip(chip_boxes(c), ROWS[c][5]): cut_rect(d, pad(b, D*2, D), DARK[k] + (215,))
        elif n == 4:
            b = pad(rb, D*4, D*3)
            cut_rect(d, b, (12,16,22,235))
            cut_rect(d, pad(b, -D, -D), (150,165,180,255))
            cut_rect(d, pad(b, -2*D, -2*D), (24,30,40,235))
        elif n == 5:
            b = pad(rb, D*3, D*2); b = (b[0]-D*3, b[1], b[2], b[3])
            cut_rect(d, b, (16,22,30,185))
            d.rectangle((b[0]+D, b[1]+D, b[0]+D*3, b[3]-D), fill=TRIBE[ROWS[c][4]] + (255,))
        elif n == 6:
            b = pad(rb, 26, 12)
            d.ellipse(b, fill=(8,10,14,165))
    if n == 6: lay = lay.filter(ImageFilter.GaussianBlur(7))
    im = bg.copy(); im.alpha_composite(lay); im.alpha_composite(chips)
    return im

NAMES = {0: '0 now (no plate)', 1: '1 dark plate per chip', 2: '2 one dark band per row', 3: '3 stat-colour plate per chip',
         4: '4 pixel frame (light 1-dot edge)', 5: '5 dark band + tribe strip', 6: '6 soft dark oval'}
CROP = (250, 380, 1350, 820)
tiles = []
for n in range(7):
    im = variant(n) if n else (lambda b: (b.alpha_composite(chips), b)[1])(bg.copy())
    t = im.crop(CROP).convert('RGB'); dr = ImageDraw.Draw(t)
    dr.rectangle((0, 0, 330, 30), fill=(0,0,0)); dr.text((8, 8), NAMES[n], fill=(255,230,0))
    tiles.append(t)
    zoom = im.crop((560, 760, 1300, 820)).resize((2220, 180), Image.NEAREST).convert('RGB')
    zoom.save(OUT + '/S335d-plate-%d-zoom.png' % n)
W, H = tiles[0].size
sheet = Image.new('RGB', (W*2, H*4), (0,0,0))
for i, t in enumerate(tiles): sheet.paste(t, ((i % 2)*W, (i//2)*H))
sheet.save(OUT + '/S335d-plates-sheet.png')
print('ok', [len(chip_boxes(c)) for c in ROWS])
