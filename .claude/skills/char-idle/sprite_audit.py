#!/usr/bin/env python3
# sprite_audit.py (set 309, owner B1: cut-down from an owner-pasted draft) - pixel QA for PixelLab / hub sprites.
# run: python -I sprite_audit.py <frame.png> [more.png ...] [--ref <star_still.png>] [--tol 0] [--sheet-dir <dir>] [--scale 6]
# Checks: 1 partial alpha (0<a<255) FAIL · 2 floating 1x1 pixels (no 8-neighbour) FAIL · 3 colours not in the ★ still FAIL
#         4 isolated 1x1 colour specks WARN (eyes / glints are fine) · 5 4-panel sheet: colour · black silhouette (+1x) · grey value · defects
# Dropped on purpose (our creatures carry a dark outline, set 260): pillow-shading / muddy-shadow / 1px-spike checks -> judge by eye on panel 3.
import argparse, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw


def rgba(p):
    return np.array(Image.open(p).convert('RGBA'), dtype=np.uint8)


def nbr_count(m):
    p = np.pad(m.astype(np.int32), 1)
    h, w = m.shape
    return sum(p[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dy or dx)


def coords(m, n=10):
    ys, xs = np.where(m)
    return ', '.join(f'({x},{y})' for x, y in list(zip(xs, ys))[:n])


def sheet(a, op, masks, k, out):
    h, w = op.shape
    up = lambda arr: Image.fromarray(arr).resize((w * k, h * k), Image.NEAREST)
    yy, xx = np.indices((h * k, w * k))
    cb = np.where(((yy // max(4, k // 2)) + (xx // max(4, k // 2))) % 2 == 0, 215, 185).astype(np.uint8)
    p1 = Image.alpha_composite(Image.fromarray(np.dstack([cb] * 3 + [np.full_like(cb, 255)])), up(a)).convert('RGB')
    sil = np.full((h, w, 3), 235, np.uint8); sil[op] = 15
    p2 = up(sil)
    if w * 2 < w * k: p2.paste(Image.fromarray(sil), (4, 4))
    g = (0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]).astype(np.uint8)
    val = np.full((h, w, 3), 128, np.uint8); val[op] = np.stack([g[op]] * 3, -1)
    p3 = up(val)
    d = np.full((h, w, 3), 42, np.uint8); d[op] = (a[..., :3][op] * 0.35 + 30).astype(np.uint8)
    for key, col in (('speck', (0, 229, 255)), ('offpal', (255, 213, 0)), ('float', (255, 34, 34)), ('alpha', (255, 0, 255))):
        d[masks[key]] = col
    p4 = up(d)
    pad, hd, W, H = 16, 22, w * k, h * k
    s = Image.new('RGB', (W * 2 + pad * 3, (H + hd) * 2 + pad * 3), (28, 30, 36))
    dr = ImageDraw.Draw(s)
    for im, t, x, y in ((p1, f'1 colour {k}x', pad, pad), (p2, 'silhouette (+1x)', W + 2 * pad, pad),
                        (p3, 'value (shading/banding by eye)', pad, H + hd + 2 * pad),
                        (p4, 'mag alpha·red float·yel pal·cyan dot', W + 2 * pad, H + hd + 2 * pad)):
        dr.text((x, y), t, fill=(230, 235, 240)); s.paste(im, (x, y + hd))
    out.parent.mkdir(parents=True, exist_ok=True); s.save(out)


def audit(path, ref, tol, sheet_dir, k):
    a = rgba(path); h, w = a.shape[:2]; al = a[..., 3]
    op = al == 255
    res = []  # (level, text)
    m = {'alpha': (al > 0) & (al < 255)}
    n = int(m['alpha'].sum())
    res.append(('FAIL', f'partial alpha {n}px: {coords(m["alpha"])}') if n else ('PASS', 'alpha clean'))
    m['float'] = op & (nbr_count(op) == 0)
    n = int(m['float'].sum())
    res.append(('FAIL', f'floating pixels {n}: {coords(m["float"])}') if n else ('PASS', 'no floating pixels'))
    pk = (a[..., 0].astype(np.int64) << 16) | (a[..., 1].astype(np.int64) << 8) | a[..., 2]
    pk = np.where(op, pk, -1)
    pp = np.pad(pk, 1, constant_values=-2)
    same = np.zeros((h, w), bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dy or dx: same |= pp[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] == pk
    m['speck'] = op & ~same & ~m['float']
    n = int(m['speck'].sum())
    res.append(('WARN', f'1x1 colour specks {n} (eyes/glints ok?): {coords(m["speck"])}') if n else ('PASS', 'no 1x1 specks'))
    m['offpal'] = np.zeros((h, w), bool)
    cols = np.unique(a[..., :3][op], axis=0)
    if ref:
        r = rgba(ref); P = np.unique(r[..., :3][r[..., 3] == 255], axis=0).astype(np.int32)
        bad = [c for c in cols if np.sqrt(((P - c.astype(np.int32)) ** 2).sum(1).min()) > tol]
        for c in bad: m['offpal'] |= op & np.all(a[..., :3] == c, -1)
        res.append(('FAIL', f'{len(bad)} colours not in ★ ({int(m["offpal"].sum())}px, tol {tol}): '
                    + ', '.join('#%02X%02X%02X' % tuple(c) for c in bad[:8])) if bad else ('PASS', f'all colours in ★ (tol {tol})'))
    print(f'=== {path}  {w}x{h}  {len(cols)} colours')
    for lv, t in res: print(f'  [{lv}] {t}')
    if sheet_dir:
        o = Path(sheet_dir) / f'{Path(path).stem}_audit.png'; sheet(a, op, m, k, o); print(f'  sheet: {o}')
    return any(lv == 'FAIL' for lv, _ in res)


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('targets', nargs='+', type=Path)
    ap.add_argument('--ref', type=Path, help='the creature ★ still (palette source, art-style V2.7)')
    ap.add_argument('--tol', type=float, default=0.0, help='allowed RGB distance from a ★ colour')
    ap.add_argument('--sheet-dir', type=Path)
    ap.add_argument('--scale', type=int, default=6)
    x = ap.parse_args()
    fails = [audit(t, x.ref, x.tol, x.sheet_dir, x.scale) for t in x.targets]
    print(f'Result: {"FAILED" if any(fails) else "PASSED"} ({sum(fails)}/{len(fails)} files fail)')
    sys.exit(1 if any(fails) else 0)
