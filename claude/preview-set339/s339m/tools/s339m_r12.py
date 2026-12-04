# set 339m round 12: growing arc hand (r10) with the round text (E4, set 339l) and the Fight button BACK at their old spots (owner).
# A1 = old spots, hand unchanged (centred, max width = 5 cards) · A2 = hand narrowed to fit between them (24 px each side, centred between).
# Card counts 2 / 4 / 6 (B1). E4 cut from s339l-E4.png (1708, scaled by k), Fight cut from the native prep-late shot (same spot).
# Usage: same args as s339m_r7.py
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_r10.py'), encoding='utf-8').read().split('def grow(')[0])
E4SRC = Image.open(sys.argv[2]).convert('RGBA')
GAP = 24

# Fight button: bbox of the bright gold frame in the native shot, bottom-right
def bbox_gold(img, box):
    a = np.array(img.crop(box).convert('RGB')).astype(int)
    m = (a[..., 0] > 170) & (a[..., 1] > 130) & (a[..., 2] < 90)
    cols = np.nonzero(m.sum(axis=0) > 20)[0]; rows = np.nonzero(m.sum(axis=1) > 20)[0]   # frame lines only (flowers are small)
    return box[0] + cols.min(), box[1] + rows.min(), box[0] + cols.max() + 1, box[1] + rows.max() + 1
    ys, xs = np.nonzero(m)
    return box[0] + xs.min(), box[1] + ys.min(), box[0] + xs.max() + 1, box[1] + ys.max() + 1
FB = bbox_gold(L0, (1500, 820, LW, LH))   # from 1500: left of it = yellow flowers
FIGHT = L0.crop((FB[0] - 6, FB[1] - 6, FB[2] + 6, FB[3] + 6)).convert('RGBA')
_m = np.ones((FIGHT.height, FIGHT.width)); _x = np.arange(FIGHT.width); _y = np.arange(FIGHT.height)
_m *= np.clip(np.minimum(_x, FIGHT.width - 1 - _x) / 6, 0, 1)[None, :] * np.clip(np.minimum(_y, FIGHT.height - 1 - _y) / 6, 0, 1)[:, None]
FIGHT.putalpha(Image.fromarray((_m * 255).astype('uint8')))
# E4 round text: bright text pixels bottom-left of the 1708 E4 shot
a = np.array(E4SRC.crop((0, 840, 460, 960)).convert('RGB')).astype(int)
txt = (a.min(axis=2) > 200) | ((a[..., 0] > 200) & (a[..., 1] < 140)) | ((a[..., 0] > 190) & (a[..., 2] > 120) & (a[..., 1] < 170))   # white text / red heart / pink lives
ys, xs = np.nonzero(txt[:, :420])
E4B = (0, 840, int(xs.max()) + 30, 960)
E4 = sc(E4SRC.crop(E4B), k)
fm = np.ones((E4.height, E4.width)); e = np.arange(E4.width)
fm *= np.clip((E4.width - 1 - e) / 40, 0, 1)[None, :]; fm *= np.clip(np.arange(E4.height) / 30, 0, 1)[:, None]
E4.putalpha(Image.fromarray((fm * 255).astype('uint8')))
E4X1 = round((xs.max() + 1) * k)          # text ink right edge (native)
print('Fight', FB, 'E4 text right', E4X1)

def grow2(n, fit):
    im = FLOOR.copy(); bottom_band(im, 150)
    im.alpha_composite(E4, (0, LH - E4.height))
    im.alpha_composite(FIGHT, (FB[0] - 6, FB[1] - 6))
    if fit:
        lo, hi = E4X1 + GAP, FB[0] - GAP
        maxw, hcx = hi - lo, (lo + hi) / 2
    else:
        maxw, hcx = MAXW, LW / 2
    step = PITCH if (n - 1) * PITCH + CW <= maxw else (maxw - CW) / (n - 1)
    c = (n - 1) / 2
    base = LH - TEXT_H - CHH
    for i in range(n):
        cx = hcx + (i - c) * step
        y = base - CURVE * (c * c - (i - c) ** 2)
        sh, pad = ellipse_layer(CW, 26, 110, 8)
        im.alpha_composite(sh, (round(cx - CW / 2) - pad, round(y + CHH - 14 - pad)))
        im.alpha_composite(cards[i], (round(cx - CW / 2), round(y)))
    d = ImageDraw.Draw(im)
    d.text((hcx, LH - TEXT_H / 2), f'ม้านั่ง {n}/6', font=fcnt, fill=(236, 238, 240), anchor='mm', stroke_width=2, stroke_fill=(6, 8, 10))
    x0 = hcx - c * step - CW / 2; x1 = hcx + c * step + CW / 2
    ov = max(0, CW - step)
    msg = ('A2 แคบลงให้พอดี' if fit else 'A1 ที่เดิม') + f' · {n} ใบ · x {x0:.0f}–{x1:.0f} · ห่างรอบ {x0 - E4X1:.0f} · ห่างปุ่ม {FB[0] - x1:.0f} · ' + (f'ซ้อนใบละ {ov:.0f}' if ov else f'ห่าง {step - CW:.0f}')
    print(msg)
    return msg, im.convert('RGB')

for fit, tag in ((False, 'A1'), (True, 'A2')):
    R = [grow2(n, fit) for n in (2, 4, 6)]
    for n, (m, im) in zip((2, 4, 6), R): im.save(f'{OUT}/s339m-R12-{tag}-n{n}-full.png')
    sheet(R, f'set 339m รอบ 12 · {tag} · มือการ์ด + รอบ (E4) + ปุ่มเริ่มสู้ กลับที่เดิม · 2 / 4 / 6 ใบ', f'{OUT}/s339m-R12-{tag}.png')
print('r12 ok')
