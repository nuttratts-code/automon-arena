# set 418q: checks that every picture on the 53 cards is the library file at exactly 5 x 5 screen px per dot, then makes three sheets (real pixels).
import glob, re
from PIL import Image
D = 'D:/GitHub/automon-scratch/s418-food/q/'
IT = 'D:/GitHub/automon-scratch/s339zzf/g/data/items/'
OUT = 'D:/GitHub/automon-arena/claude/preview-set418/'
log = open(D + 'q-cards-th.log', encoding='utf8', errors='replace').read()
rows = {m[1]: tuple(map(int, m.groups()[1:])) for m in re.finditer(r'^ROW (\S+) (\d+) (\d+) (\d+) (\d+)', log, re.M)}
pics = {}
for m in re.finditer(r'^PIC (\S+) at ([\d.]+) ([\d.]+)', log, re.M):
    pics.setdefault(m[1].replace(',', '-'), []).append((float(m[2]), float(m[3])))
cards, bad = [], []
for g, (x0, y0, x1, y1) in rows.items():
    im = Image.open(D + f'out-th/q-th-{g}.png').convert('RGB')
    ids = g.split('-')
    for i, k in enumerate(ids):
        t = Image.open(IT + k + '.png').convert('RGBA')
        big = t.resize((t.width * 5, t.height * 5), 0)
        px, a = big.load(), None
        bx, by = pics[g][i]
        best = 9e9
        pts = [(x, y) for y in range(0, big.height, 2) for x in range(0, big.width, 2) if px[x, y][3] == 255]
        for dx in range(-2, 4):
            for dy in range(-2, 4):
                ox = round(bx) + dx + (36 - t.width) // 2 * 5
                oy = round(by) + dy + (36 - t.height) * 5
                e = max(max(abs(p - q) for p, q in zip(im.getpixel((ox + x, oy + y)), px[x, y][:3])) for x, y in pts[::7])
                best = min(best, e)
        if best > 2:
            bad.append((k, best))
        w = (x1 - x0 - 2 * 13.4) / 3
        cx = x0 + i * (w + 13.4)
        cards.append((k, im.crop((round(cx) - 4, y0 - 4, round(cx + w) + 5, y1 + 5))))
print('cards', len(cards), 'not exact', bad)
W, H = max(c.width for _, c in cards), max(c.height for _, c in cards)
for n in range(3):
    part = cards[n * 18:n * 18 + 18]
    s = Image.new('RGB', (6 * W + 40, 3 * H + 40), (13, 20, 29))
    for j, (k, c) in enumerate(part):
        s.paste(c, (20 + j % 6 * W, 20 + j // 6 * H))
    s.save(OUT + f'q-s{n + 1}.jpg', quality=93, subsampling=0)
    s.resize((s.width // 2, s.height // 2), 3).save(D + f'q-s{n + 1}-half.png')
    print(s.size)
