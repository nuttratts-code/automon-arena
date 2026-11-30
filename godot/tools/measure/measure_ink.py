# Set 323 (plan-set323 step 6, owner H1): dev tool, never exported. Reads flat_shot.gd's output (<dir>/flat.png, spot_NN.png,
# spots.json) and prints, per spot, how far the ink sits from the middle of the visible frame lines above and below it.
#   ink   = pixels that differ between flat.png and spot_NN.png (the same screen with only that item hidden)
#   lines = from the ink's top / bottom, scan outward (in the item-hidden shot) to the first frame-line pixel
#           (luminance jump >= JUMP over the panel just inside it), at several columns across the ink → median
#   off   = (bottom gap − top gap) / 2 in UI units: + = move the item DOWN by that much, − = UP. |off| <= 0.5 = centred.
# usage: python -I godot/tools/measure/measure_ink.py <dir> [--json]
import json, sys, statistics
from PIL import Image

JUMP = 25      # a frame line is this much brighter than the panel next to it (0–255 luminance)
DIFF = 24      # ink = any channel differs by more than this

def lum(p):
    return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]

def main():
    d = sys.argv[1]
    meta = json.load(open(d + '/spots.json', encoding='utf-8'))
    sc = meta['scale']
    full = Image.open(d + '/flat.png').convert('RGB')
    W, H = full.size
    fp = full.load()
    rows = []
    for k, s in enumerate(meta['spots']):
        hid = Image.open(d + '/spot_%02d.png' % k).convert('RGB').load()
        fx, fy, fw, fh = s['frame']
        ix, iy, iw, ih = s['item']
        x0, x1 = max(0, int(min(fx, ix)) - 2), min(W, int(max(fx + fw, ix + iw)) + 2)
        y0, y1 = max(0, int(min(fy, iy)) - 2), min(H, int(max(fy + fh, iy + ih)) + 2)
        ink = [(x, y) for y in range(y0, y1) for x in range(x0, x1)
               if max(abs(fp[x, y][c] - hid[x, y][c]) for c in range(3)) > DIFF]
        if not ink:
            rows.append({'name': s['name'], 'err': 'no ink'})
            continue
        xs = sorted(p[0] for p in ink)
        ys = [p[1] for p in ink]
        it, ib = min(ys), max(ys)
        cols = [xs[int(len(xs) * q)] for q in (0.2, 0.35, 0.5, 0.65, 0.8)]
        ups, downs = [], []
        for x in cols:
            base = lum(hid[x, it])
            y = it - 1
            while y > max(0, int(fy) - 3) and lum(hid[x, y]) - base < JUMP:
                base = min(base, lum(hid[x, y])) if lum(hid[x, y]) < base + 8 else base
                y -= 1
            ups.append(it - y - 1)
            base = lum(hid[x, ib])
            y = ib + 1
            while y < min(H - 1, int(fy + fh) + 3) and lum(hid[x, y]) - base < JUMP:
                base = min(base, lum(hid[x, y])) if lum(hid[x, y]) < base + 8 else base
                y += 1
            downs.append(y - ib - 1)
        up, dn = statistics.median(ups), statistics.median(downs)
        rows.append({'name': s['name'], 'text': s.get('text', ''), 'ink_px': [it, ib], 'gap_up': round(up / sc, 2),
                     'gap_down': round(dn / sc, 2), 'off': round((dn - up) / 2 / sc, 2)})
    if '--json' in sys.argv:
        print(json.dumps(rows, ensure_ascii=False, indent=1))
        return
    bad = 0
    for r in rows:
        if 'err' in r:
            print('%-26s %s' % (r['name'], r['err']))
            continue
        ok = abs(r['off']) <= 0.5
        bad += 0 if ok else 1
        print('%-26s up %5.2f  down %5.2f  off %+5.2f  %s' % (r['name'], r['gap_up'], r['gap_down'], r['off'], 'ok' if ok else 'MOVE'))
    print('MEASURE: %d spot(s) off by more than 0.5' % bad)

main()
