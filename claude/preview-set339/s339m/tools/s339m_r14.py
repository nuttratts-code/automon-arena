# set 339m round 14: owner picks CURVE 3.5 (r13 A1) on A2 (hand between E4 round text + Fight, 24 px gaps) -> confirm 1..6 cards + mouse over one card (owner B1).
# Hover = r11b: card stays in place, only drawn on top. Usage: same args as s339m_r7.py
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_r12.py'), encoding='utf-8').read().split('for fit, tag in')[0])
CURVE = 3.5
def cursor():
    pts = [(0, 0), (0, 30), (8, 23), (14, 36), (19, 34), (13, 21), (23, 21)]
    c = Image.new('RGBA', (28, 40), (0, 0, 0, 0)); d = ImageDraw.Draw(c)
    d.polygon(pts, fill=(250, 250, 250), outline=(6, 8, 10), width=2)
    return c
CUR = cursor()

def hand(n, h=None):
    im = FLOOR.copy(); bottom_band(im, 150)
    im.alpha_composite(E4, (0, LH - E4.height))
    im.alpha_composite(FIGHT, (FB[0] - 6, FB[1] - 6))
    lo, hi = E4X1 + GAP, FB[0] - GAP
    maxw, hcx = hi - lo, (lo + hi) / 2
    step = PITCH if n == 1 or (n - 1) * PITCH + CW <= maxw else (maxw - CW) / (n - 1)
    c = (n - 1) / 2
    base = LH - TEXT_H - CHH
    pos = [(hcx + (i - c) * step, base - CURVE * (c * c - (i - c) ** 2)) for i in range(n)]
    order = [j for j in range(n) if j != h] + ([h] if h is not None else [])
    for i in order:
        cx, y = pos[i]
        sh, pad = ellipse_layer(CW, 26, 110, 8)
        im.alpha_composite(sh, (round(cx - CW / 2) - pad, round(y + CHH - 14 - pad)))
        im.alpha_composite(cards[i], (round(cx - CW / 2), round(y)))
    if h is not None:
        im.alpha_composite(CUR, (round(pos[h][0] + 20), round(pos[h][1] + 70)))
    d = ImageDraw.Draw(im)
    d.text((hcx, LH - TEXT_H / 2), f'ม้านั่ง {n}/6', font=fcnt, fill=(236, 238, 240), anchor='mm', stroke_width=2, stroke_fill=(6, 8, 10))
    x0 = pos[0][0] - CW / 2; x1 = pos[-1][0] + CW / 2
    ov = max(0, CW - step)
    top = round(min(p[1] for p in pos))
    msg = f'{n} ใบ' + (f' · เมาส์ชี้ใบ {h + 1}' if h is not None else '') + f' · x {x0:.0f}–{x1:.0f} · ขอบบน y {top} · ' + (f'ซ้อนใบละ {ov:.0f}' if ov else (f'ห่าง {step - CW:.0f}' if n > 1 else 'ใบเดียวกลาง'))
    print(msg)
    return msg, im.convert('RGB')

R = []
for n, h in ((1, None), (2, None), (3, None), (4, None), (5, None), (6, None), (6, 2), (4, 1)):
    m, im = hand(n, h)
    im.save(f'{OUT}/s339m-R14-n{n}' + (f'-h{h + 1}' if h is not None else '') + '-full.png')
    R.append((m, im))
sheet(R[0:3], 'set 339m รอบ 14 · โค้ง 3.5 · A2 · 1 / 2 / 3 ใบ', f'{OUT}/s339m-R14-n1to3.png')
sheet(R[3:6], 'set 339m รอบ 14 · โค้ง 3.5 · A2 · 4 / 5 / 6 ใบ', f'{OUT}/s339m-R14-n4to6.png')
sheet(R[6:], 'set 339m รอบ 14 · โค้ง 3.5 · เมาส์ชี้ (ใบอยู่ที่เดิม ขึ้นบนสุด) · 6 ใบชี้ใบ 3 / 4 ใบชี้ใบ 2', f'{OUT}/s339m-R14-hover.png')
print('r14 ok')
