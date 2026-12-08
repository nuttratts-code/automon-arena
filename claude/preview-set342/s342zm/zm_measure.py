# s342zm: measure every stat-chip gap in screen px from the probe shots (out_zm/<tag>_<shot>.png + .json)
# usage: python -I zm_measure.py <out dir> <tag> → prints a report + writes <tag>_zoom.png (x8 crops)
import json, sys, os
from PIL import Image, ImageDraw

d, tag = sys.argv[1], sys.argv[2]
DARK = 50
Z = 8


def dark(px):
    return max(px[0], px[1], px[2]) < DARK


def run_info(img, xs, ys, horiz):
    # pattern of dark ('D') / other ('.') along a short line; xs = list of x (horiz) or fixed x
    s = ''
    for v in (xs if horiz else ys):
        p = img.getpixel((v, ys) if horiz else (xs, v))
        s += 'D' if dark(p) else '.'
    return s


report = []
crops = []
for shot in ['a_4chips', 'b_7chips', 'c_lv2']:
    js = json.load(open(os.path.join(d, f'{tag}_{shot}.json')))
    img = Image.open(os.path.join(d, f'{tag}_{shot}.png')).convert('RGB')
    W, H = img.size
    for g in js['groups']:
        if g['kind'] in ('stars', 'card_vp') or g.get('shown', 1) < 0.5:
            continue
        gimg = img
        if g['kind'] == 'card_lo':  # the 3D card's flat picture (vp_lo texels), see-through → grey ground
            lo = Image.open(os.path.join(d, g['img'])).convert('RGBA')
            gimg = Image.new('RGBA', lo.size, (128, 128, 128, 255))
            gimg.alpha_composite(lo)
            gimg = gimg.convert('RGB')
        rows = {int(k): sorted(v, key=lambda r: r[0]) for k, v in g['rows'].items()}
        offs = [abs(c - round(c)) for rr in rows.values() for r in rr for c in r]
        name = g['name'].split('/')[-3] if g['kind'] != 'board' else g['name']
        if g['kind'] in ('card', 'card_lo'):
            parts = g['name'].split('/')
            name = '/'.join(p for p in parts if p.startswith(('s_', 'b', 'Bench', 'Shop', 'Hand', 'Drag')))[-40:] or parts[-1]
        hgaps, hpat, vpat = [], set(), set()
        for ri, rr in rows.items():
            for a, b in zip(rr, rr[1:]):
                ar = round(a[0] + a[2])
                bl = round(b[0])
                hgaps.append(bl - ar)
                top = round(max(a[1], b[1]))
                h = round(min(a[3], b[3]))
                for y in range(top + 4, top + h - 4):
                    if 0 <= y < gimg.size[1]:
                        hpat.add(run_info(gimg, list(range(ar - 2, bl + 2)), y, True))
        vg = []
        if 1 in rows and 0 in rows:
            lo, up = rows[0], rows[1]
            for u in up:
                for l in lo:
                    x0 = round(max(u[0], l[0])) + 5
                    x1 = round(min(u[0] + u[2], l[0] + l[2])) - 5
                    if x1 <= x0:
                        continue
                    ub = round(u[1] + u[3])
                    lt = round(l[1])
                    vg.append(lt - ub)
                    for x in range(x0, x1):
                        vpat.add(run_info(gimg, x, list(range(ub - 2, lt + 2)), False))
        # gap px all dark, the plate px right next to it on both sides not dark (px 2 away may be an icon outline)
        ok = all(set(p[2:-2]) == {'D'} and p[1] == '.' and p[-2] == '.' for p in hpat | vpat)
        line = (f'{shot:9s} {g["kind"]:5s} {name:28s} chips={sum(len(r) for r in rows.values())} rows={len(rows)} '
                f'max_off_px={max(offs) if offs else 0:.3f} hgap_px={sorted(set(hgaps))} vgap_px={sorted(set(vg))} '
                f'h_patterns={sorted(hpat)} v_patterns={sorted(vpat)} {"OK" if ok else "CHECK"}')
        report.append(line)
        allr = [r for rr in rows.values() for r in rr]
        if allr and (shot != 'c_lv2' or g['kind'] == 'board'):
            x0 = int(min(r[0] for r in allr)) - 6
            y0 = int(min(r[1] for r in allr)) - (30 if g['kind'] == 'board' and shot == 'c_lv2' else 6)
            x1 = int(max(r[0] + r[2] for r in allr)) + 6
            y1 = int(max(r[1] + r[3] for r in allr)) + 6
            c = gimg.crop((max(x0, 0), max(y0, 0), min(x1, W), min(y1, H)))
            crops.append((f'{shot} {g["kind"]} {name} · gap {sorted(set(hgaps))} px · rows {sorted(set(vg))} px · {"OK" if ok else "CHECK"}',
                          c.resize((c.width * Z, c.height * Z), Image.NEAREST)))

print('\n'.join(report))
# zoom sheet: board crops + one of each card kind (dedupe by label prefix)
seen, pick = set(), []
for lab, c in crops:
    k = lab.split(' · ')[0].rsplit(' ', 1)[0] if ' card ' in lab else lab
    if k in seen:
        continue
    seen.add(k)
    pick.append((lab, c))
wmax = max(c.width for _, c in pick)
hs = sum(c.height + 26 for _, c in pick)
sheet = Image.new('RGB', (wmax + 20, hs + 10), (30, 30, 34))
dr = ImageDraw.Draw(sheet)
y = 6
for lab, c in pick:
    dr.text((10, y), lab, fill=(235, 235, 235))
    sheet.paste(c, (10, y + 18))
    y += c.height + 26
sheet.save(os.path.join(d, f'{tag}_zoom.png'))
print('sheet', sheet.size, len(pick), 'crops')
