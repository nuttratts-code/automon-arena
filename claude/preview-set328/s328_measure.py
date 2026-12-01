# set 328 — placement acceptance (spec §14.0 / AC-01…AC-10) on the R1 sample.
# Each element layer is saved alone on #ff00ff by s328_r1.py; visible edge = first pixel with RGB distance > 48 from #ff00ff.
# Usage: python s328_measure.py <out dir>   → prints PASS/FAIL lines + writes measure.md
import sys, os, json
from PIL import Image, ImageChops

OUT = sys.argv[1]; R = json.load(open(os.path.join(OUT, 'rects.json')))
s, WL, CL = R['s'], R['WL'], R['CL']; RECT = R['rects']
TOL, EQ = 1.0 * s, max(0.5 * s, 2.0)   # ±1 bu positions · equalities ±0.5 bu, never below ±2 px (spec v5 §14.0)

def edges(eid):
    im = Image.open(os.path.join(OUT, 'layers', eid + '.png')).convert('RGB')
    r, g, b = [ch.point(lambda v, c=c: (v - c) ** 2 // 64) for ch, c in zip(im.split(), (255, 0, 255))]
    d2 = ImageChops.add(ImageChops.add(r, g), b)          # dist² / 64 (fits 8 bit)
    m = d2.point(lambda v: 255 if v > 48 * 48 // 64 else 0)
    bb = m.getbbox(); return bb                             # (left, top, right+1, bottom+1) in px

rows = []; fails = 0
def check(ac, what, got, want, tol):
    global fails
    ok = abs(got - want) <= tol; fails += (not ok)
    rows.append((ac, what, f'{got:.1f}', f'{want:.1f}', f'±{tol:.1f}', 'PASS' if ok else f'FAIL ({got - want:+.1f})'))

M = {}
for eid in os.listdir(os.path.join(OUT, 'layers')):
    M[eid[:-4]] = edges(eid[:-4])
def spec(eid): return [v * s for v in RECT[eid]]

# AC-01 E1 + every placed element against §5.2×s (= §5.3)
for eid in ['E1', 'E3b', 'E3c', 'E3e', 'E8', 'E9', 'E10', 'E11', 'E12', 'E13'] + [f'E4.{k}' for k in range(5)] + [f'E11a.{k}' for k in range(5)] + ['E11d.0', 'E11d.2']:
    if eid not in M: continue
    g, w = M[eid], spec(eid)
    for i, side in enumerate(('left', 'top', 'right', 'bottom')):
        check('AC-01' if eid == 'E1' else 'pos', f'{eid} {side}', g[i], w[i], TOL)
# AC-02 centred on CL; 5 sockets
for eid in ('E1', 'E11'):
    g = M[eid]; check('AC-02', f'{eid} centre x', (g[0] + g[2]) / 2, CL * s, EQ)
check('AC-02', 'socket count', sum(1 for k in M if k.startswith('E11a.')), 5, 0)
# AC-03 bottoms on BL
for eid in ('E11', 'E12', 'E13'): check('AC-03', f'{eid} bottom = BL', M[eid][3], 468 * s, EQ)
# AC-04 lines
check('AC-04', 'E1 top = TL', M['E1'][1], 12 * s, EQ); check('AC-04', 'E12 left = EL', M['E12'][0], 12 * s, EQ)
check('AC-04', 'E13 right = ER', M['E13'][2], (WL - 12) * s, EQ); check('AC-04', 'E10 left = EL', M['E10'][0], 12 * s, EQ)
# AC-05 cards same size, 6 bu gaps, plate pad 5
c = [M[f'E4.{k}'] for k in range(5)]
for k in range(1, 5):
    check('AC-05', f'card {k} width = card 0', c[k][2] - c[k][0], c[0][2] - c[0][0], EQ)
    check('AC-05', f'card {k} height = card 0', c[k][3] - c[k][1], c[0][3] - c[0][1], EQ)
    check('AC-05', f'gap card {k-1}→{k}', c[k][0] - c[k - 1][2], 6 * s, EQ)
e1 = M['E1']
check('AC-05', 'pad top (E1→cards)', c[0][1] - e1[1], 5 * s, EQ); check('AC-05', 'pad bottom (cards→E1)', e1[3] - c[0][3], 5 * s, EQ)
check('AC-05', 'pad right (card 4→E1)', e1[2] - c[4][2], 5 * s, EQ); check('AC-05', 'pad left (E1→E3b)', M['E3b'][0] - e1[0], 5 * s, EQ)
# AC-06 sockets same size, 6 bu gaps, tray pad 5, star centre y 455
so = [M[f'E11a.{k}'] for k in range(5)]; tr = M['E11']
for k in range(1, 5):
    check('AC-06', f'socket {k} width = socket 0', so[k][2] - so[k][0], so[0][2] - so[0][0], EQ)
    check('AC-06', f'gap socket {k-1}→{k}', so[k][0] - so[k - 1][2], 6 * s, EQ)
check('AC-06', 'tray pad left', so[0][0] - tr[0], 5 * s, EQ); check('AC-06', 'tray pad right', tr[2] - so[4][2], 5 * s, EQ)
check('AC-06', 'tray pad top', so[0][1] - tr[1], 5 * s, EQ); check('AC-06', 'tray pad bottom', tr[3] - so[0][3], 5 * s, EQ)
for k in range(5):
    g = M[f'E11c.{k}']; check('AC-06', f'star centre y socket {k}', (g[1] + g[3]) / 2, 455 * s, EQ)
# AC-07 reroll = lock size; rows; E3d tap rect
b_, c_ = M['E3b'], M['E3c']
check('AC-07', 'E3b width = E3c width', b_[2] - b_[0], c_[2] - c_[0], EQ); check('AC-07', 'E3b height = E3c height', b_[3] - b_[1], c_[3] - c_[1], EQ)
check('AC-07', 'E3d tap rect top', RECT['E3d_tap'][1], 85, 0); check('AC-07', 'E3d tap rect bottom', RECT['E3d_tap'][3], 104, 0)
# AC-08 info plate right = shop right; tops = SB+6; toast centred
check('AC-08', 'E9 right = E1 right', M['E9'][2], e1[2], EQ)
check('AC-08', 'E8 top = SB+6', M['E8'][1], 110 * s, EQ); check('AC-08', 'E9 top = SB+6', M['E9'][1], 110 * s, EQ)
check('AC-08', 'E8 centre x = CL', (M['E8'][0] + M['E8'][2]) / 2, CL * s, EQ)
check('AC-08', 'E8→E9 gap ≥ 9 bu (capped)', min(M['E9'][0] - M['E8'][2], 9 * s), 9 * s, 0)
# AC-09 tribes top 116
check('AC-09', 'E10 top = 116', M['E10'][1], 116 * s, EQ)
# R-1 latch (spec A-3 default) + bench merge badge centred on ring top edge
if 'E4.3L' in M:
    g, w = M['E4.3L'], spec('E4L')
    for i, side in enumerate(('left', 'top', 'right', 'bottom')): check('E4L', f'latch {side}', g[i], w[i], TOL)
if 'E11d.2b' in M:
    g = M['E11d.2b']; check('E11d', 'merge badge centre y = ring top', (g[1] + g[3]) / 2, 407 * s, EQ)
    check('E11d', 'merge badge size', g[2] - g[0], 12 * s, TOL)
# AC-10 no HUD rects intersect; board band 116…391 only E8, E9, E10
hud = ['E1', 'E8', 'E9', 'E10', 'E11', 'E12', 'E13']
inter = []
for i, a in enumerate(hud):
    for bnm in hud[i + 1:]:
        A, B = M[a], M[bnm]
        if A[0] < B[2] and B[0] < A[2] and A[1] < B[3] and B[1] < A[3]: inter.append(f'{a}×{bnm}')
fails += bool(inter); rows.append(('AC-10', 'HUD rect overlaps', ', '.join(inter) or 'none', 'none', '', 'FAIL' if inter else 'PASS'))
band = [e for e in ('E1', 'E11', 'E12', 'E13') if M[e][3] > 116 * s and M[e][1] < 391 * s]
fails += bool(band); rows.append(('AC-10', 'in board band 116…391', ', '.join(band) or 'none', 'none', '', 'FAIL' if band else 'PASS'))

md = ['| AC | what | got px | spec px | tol | result |', '|---|---|---|---|---|---|'] + ['| ' + ' | '.join(r) + ' |' for r in rows]
md.append(f'\n**{len(rows) - fails} / {len(rows)} PASS · {fails} FAIL**')
open(os.path.join(OUT, 'measure.md'), 'w', encoding='utf-8').write('\n'.join(md))
for r in rows:
    if r[-1] != 'PASS': print(' '.join(r))
print(f'{len(rows) - fails}/{len(rows)} PASS, {fails} FAIL')
