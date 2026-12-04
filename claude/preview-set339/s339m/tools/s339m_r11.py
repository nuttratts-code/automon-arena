# set 339m round 11: 6-card growing arc hand (r10) + the card under the mouse lifted and drawn on top, full card + sell price visible.
# Owner: lift 24 px vs ~90 px (A3), neighbours stay (B1) vs move aside (B2, every card left of it -overlap, right of it +overlap), same size (C1).
# Hovered = card 3 (Bhameleon). Usage: same args as s339m_r7.py
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_r10.py'), encoding='utf-8').read().split('R10 = [')[0])

def cursor():
    pts = [(0, 0), (0, 30), (8, 23), (14, 36), (19, 34), (13, 21), (23, 21)]
    c = Image.new('RGBA', (28, 40), (0, 0, 0, 0)); d = ImageDraw.Draw(c)
    d.polygon(pts, fill=(250, 250, 250), outline=(6, 8, 10), width=2)
    return c
CUR = cursor()

def hover(lift, push, h=2, n=6):
    im = FLOOR.copy(); bottom_band(im, 150)
    step = PITCH if (n - 1) * PITCH + CW <= MAXW else (MAXW - CW) / (n - 1)
    ov = max(0, CW - step)
    c = (n - 1) / 2
    base = LH - TEXT_H - CHH
    pos = []
    for i in range(n):
        cx = LW / 2 + (i - c) * step
        if push and i != h:
            cx += -ov if i < h else ov
        y = base - CURVE * (c * c - (i - c) ** 2)
        pos.append((cx, y))
    for i in [j for j in range(n) if j != h] + [h]:
        cx, y = pos[i]
        if i == h:
            y -= lift
        sh, pad = ellipse_layer(CW, 26, 110 if i != h else 150, 8 if i != h else 12)
        sy = pos[i][1] + CHH - 14 - pad
        im.alpha_composite(sh, (round(cx - CW / 2) - pad, round(sy)))
        im.alpha_composite(cards[i], (round(cx - CW / 2), round(y)))
    cx, y = pos[h]
    im.alpha_composite(CUR, (round(cx + 20), round(y - lift + 70)))
    d = ImageDraw.Draw(im)
    d.text((LW / 2, LH - TEXT_H / 2), f'ม้านั่ง {n}/6', font=fcnt, fill=(236, 238, 240), anchor='mm', stroke_width=2, stroke_fill=(6, 8, 10))
    width = round(pos[-1][0] - pos[0][0] + CW)
    msg = f'ยก {lift} px · ' + ('ใบข้างๆ ขยับหลบ' if push else 'ใบข้างๆ อยู่ที่เดิม') + f' · กว้าง {width} px ({width * 100 // LW}% จอ) · ใบที่ชี้ top y {round(y - lift)} (ยกจากเดิม {lift})'
    print(msg)
    return msg, im.convert('RGB')

R11 = [hover(24, False), hover(24, True), hover(90, False), hover(90, True)]
if os.environ.get('R11B'):
    R = [hover(0, False, h) for h in (1, 2, 4)]
    for h, (m, im) in zip((1, 2, 4), R): im.save(f'{OUT}/s339m-R11b-h{h + 1}-full.png')
    sheet([(f'ใบที่ชี้ = ใบ {h + 1} · ไม่ยก · ทุกใบอยู่ที่เดิม · ใบที่ชี้ขึ้นมาอยู่บนสุด', im) for h, (m, im) in zip((1, 2, 4), R)],
          'set 339m รอบ 11b · ใบที่เมาส์ชี้ไม่ยก อยู่ที่เดิม แค่ขึ้นมาบนสุด (เห็นราคาเต็ม)', f'{OUT}/s339m-R11b-hover-flat.png')
    print('r11b ok'); sys.exit()
for t, (m, im) in zip(['L24-stay', 'L24-push', 'L90-stay', 'L90-push'], R11): im.save(f'{OUT}/s339m-R11-{t}-full.png')
sheet(R11, 'set 339m รอบ 11 · มือการ์ด 6 ใบ · ใบที่เมาส์ชี้ยกขึ้นเห็นเต็มใบ (ใบ 3) · ยก 24 / 90 px · ใบข้างๆ อยู่ที่เดิม / ขยับหลบ', f'{OUT}/s339m-R11-hover.png')
print('r11 ok')
