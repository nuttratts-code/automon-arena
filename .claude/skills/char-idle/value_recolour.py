#!/usr/bin/env python3
# value_recolour.py (set 309, owner J1: GPT re-shades a GREYSCALE copy, colours come back from the ★ ramps)
# grey:    python -I value_recolour.py grey <star.png> <out_grey_k.png> [--k 8]      -> greyscale ×k (NEAREST) on #FF00FF for GPT
# back:    python -I value_recolour.py back <star.png> <gpt_grey.png> <out.png>      -> 1x sprite, same pixels/alpha as ★, ★ colours only
# How back works: every opaque ★ pixel keeps its material ramp (colours grouped by hue; near-black = outline, never changed);
# the GPT picture is read per pixel cell (median of the cell centre), and the pixel takes the ramp colour whose luminance is nearest.
import argparse
import colorsys
import numpy as np
from PIL import Image

lum = lambda c: 0.299 * c[..., 0] + 0.587 * c[..., 1] + 0.114 * c[..., 2]


def ramps(cols, hue_gap=40, dark=40):
    """colour index -> ramp id; near-black / near-grey colours form their own ramps."""
    out = {}
    hues = []
    for i, c in enumerate(cols):
        h, l, s = colorsys.rgb_to_hls(*(c / 255))
        if lum(c[None])[0] < dark: out[i] = 'outline'; continue
        if s < 0.12: out[i] = 'grey'; continue
        hues.append((h * 360, s, i))
    hues.sort(key=lambda t: (t[1] >= 0.35, t[0]))
    rid = 0; prev = None
    for h, s, i in hues:   # new ramp on a hue jump; muted (S<0.35) vs vivid split too (HL-1: teal skin vs blue armour)
        band = s >= 0.35
        if prev is not None and (h - prev[0] > hue_gap or band != prev[1]): rid += 1
        out[i] = f'r{rid}'; prev = (h, band)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('mode', choices=['grey', 'back'])
    ap.add_argument('star'); ap.add_argument('a'); ap.add_argument('b', nargs='?')
    ap.add_argument('--k', type=int, default=8)
    x = ap.parse_args()
    s = np.array(Image.open(x.star).convert('RGBA')).astype(int)
    op = s[..., 3] == 255; h, w = op.shape
    if x.mode == 'grey':
        g = lum(s[..., :3]).round().astype(np.uint8)
        o = np.zeros((h, w, 3), np.uint8); o[:] = (255, 0, 255); o[op] = np.stack([g[op]] * 3, -1)
        Image.fromarray(o).resize((w * x.k, h * x.k), Image.NEAREST).save(x.a); print('grey ->', x.a); return
    cols, inv = np.unique(s[..., :3][op], axis=0, return_inverse=True)
    rp = ramps(cols)
    idx = np.full((h, w), -1); idx[op] = inv.ravel()
    gimg = np.array(Image.open(x.a).convert('RGB')).astype(int)
    k = gimg.shape[0] / h
    out = s.copy(); changed = 0
    for y, xx in zip(*np.where(op)):
        i = idx[y, xx]
        if rp[i] == 'outline': continue
        y0, x0 = int((y + .25) * k), int((xx + .25) * k); y1, x1 = max(y0 + 1, int((y + .75) * k)), max(x0 + 1, int((xx + .75) * k))
        t = np.median(lum(gimg[y0:y1, x0:x1].reshape(-1, 3).astype(float)))
        same = [j for j in range(len(cols)) if rp[j] == rp[i]]
        j = min(same, key=lambda j: abs(lum(cols[j][None])[0] - t))
        if j != i: changed += 1
        out[y, xx, :3] = cols[j]
    Image.fromarray(out.astype(np.uint8)).save(x.b)
    print('ramps:', {r: ['#%02X%02X%02X' % tuple(cols[j]) for j in rp if rp[j] == r] for r in sorted(set(rp.values()))})
    print(f'back -> {x.b}  pixels changed {changed}')


if __name__ == '__main__':
    main()
