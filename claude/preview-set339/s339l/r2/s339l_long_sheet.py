# s339l r2: owner sheet — long-number V3 chips as seen on screen, x3, columns hp 999 / 1.2K / 12K,
# rows 1600 shop · bench · board, 1920 shop · bench · board. Room = chip row edge vs the frame's coloured line
# (outer edge, found in the card picture vp_lo at the chip row top − 4 px; + = inside the frame, − = sticks out).
# usage: python -I s339l_long_sheet.py <out dir>
import json, sys, os
from PIL import Image, ImageDraw
d = sys.argv[1]; Z = 3
def lit(p): return max(p[:3]) > 60
def frame_edges(im, y, c):
    xs = [x for x in range(int(c[0]) - 2, int(c[0] + c[2]) + 3) if 0 <= x < im.width and lit(im.getpixel((x, y)))]
    return xs[0], xs[-1]
cells, rep = {}, []
for size in ['1600x900', '1920x1080']:
    for hp in range(3):
        js = json.load(open(os.path.join(d, f'r{size}_hp{hp}_a_4chips.json')))
        scr = Image.open(os.path.join(d, f'r{size}_hp{hp}_a_4chips.png')).convert('RGB')
        for g in js['groups']:
            rr = sorted([r for v in g['rows'].values() for r in v], key=lambda r: r[0])
            if len(rr) != 4 or g['kind'] not in ('board', 'card_lo'): continue
            x0, x1 = round(rr[0][0]), round(rr[-1][0] + rr[-1][2]) - 1   # first / last chip px
            y0, y1 = round(min(r[1] for r in rr)), round(max(r[1] + r[3] for r in rr))
            gaps = [round(b[0]) - round(a[0] + a[2]) for a, b in zip(rr, rr[1:])]
            if g['kind'] == 'board':
                kind, room = 'board', ''
                box = (x0 - 8, y0 - 8, x1 + 9, y1 + 8)
            else:
                kind = 'shop' if '/Shop/' in g['name'] else 'bench'
                if kind == 'shop' and '/s_2/' not in g['name']: continue
                im = Image.open(os.path.join(d, g['img'])).convert('RGBA')
                fl, fr = frame_edges(im, y0 - 4, g['card'])
                room = f'room L {x0 - fl:+d} R {fr - x1:+d}'
                t0 = g['tex0']; c = g['card']
                box = (round(t0[0] + c[0]) - 4, round(t0[1]) + y0 - 10, round(t0[0] + c[0] + c[2]) + 4, round(t0[1]) + y1 + 8)
            ok = all(v == 2 for v in gaps) and (not room or ('-' not in room))
            lab = f'{size[:4]} {kind} hp {["999","1.2K","12K"][hp]} · gaps {gaps} · {room} · {"OK" if ok else "OVER FRAME"}'
            rep.append(lab)
            cr = scr.crop(box)
            cells[(size, kind, hp)] = (lab, cr.resize((cr.width * Z, cr.height * Z), Image.NEAREST), ok)
print('\n'.join(rep))
rows = [(s, k) for s in ['1600x900', '1920x1080'] for k in ['shop', 'bench', 'board']]
cw = [max(cells[(s, k, h)][1].width for s, k in rows) for h in range(3)]
rh = [max(cells[(s, k, h)][1].height for h in range(3)) for s, k in rows]
W = sum(cw) + 40; H = sum(h + 22 for h in rh) + 10
sh = Image.new('RGB', (W, H), (30, 30, 34)); dr = ImageDraw.Draw(sh); y = 6
for (s, k), h in zip(rows, rh):
    x = 10
    for hp in range(3):
        lab, c, ok = cells[(s, k, hp)]
        dr.text((x, y), lab, fill=(150, 230, 150) if ok else (255, 120, 120))
        sh.paste(c, (x, y + 16)); x += cw[hp] + 10
    y += h + 22
sh.save(os.path.join(d, 's339l-long-chips-x3.png')); print('sheet', sh.size)
