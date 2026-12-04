# set 339m round 9: card-hand bench at SHOP card size (owner: "same size as the shop"), all layouts L1-L4,
# several spacings (owner: "make many"), empty = E3 (no empty slots, count "ม้านั่ง 2/6").
# Spacing (1708-shot px, x k native): S1 shop pitch 205 (gap 7 = as the shop row) · S2 190 · S3 176 (= spacing b, overlap) · S4 160
# L4 overlap: step 0.66 / 0.80 card. L2 arc / L3 fan at S1 and S3.
# Usage: same args as s339m_r7.py / r8
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_r8.py'), encoding='utf-8').read().split('R8a =')[0])

def hand9(layout='L1', pitch=205, ov=None, f=1.0):
    im = FLOOR.copy(); bottom_band(im, 150)
    cards = [sc(c.convert('RGBA'), f * k) for c in CARDS]
    cw, ch = cards[0].size
    step = round(cw * ov) if ov else round(pitch * k)
    curve = {'L2': 7, 'L3': 9}.get(layout, 0)
    lift = 44 if curve else 0
    for i in range(6):
        cx = LW / 2 + (i - 2.5) * step
        y = LH - ch - 14 - lift + curve * (i - 2.5) ** 2 - (22 if i == 0 else 0)
        ang = -(i - 2.5) * 3.2 if layout == 'L3' else 0
        if i >= 2:
            if i == 2:
                d = ImageDraw.Draw(im)
                d.text((LW / 2 + 1.5 * -step + cw / 2 + 24, LH - 14 - ch / 2), 'ม้านั่ง 2/6', font=fth, fill=(236, 238, 240), anchor='lm', stroke_width=2, stroke_fill=(6, 8, 10))
            continue
        card = cards[i]
        if ang:
            card = card.rotate(ang, Image.BICUBIC, expand=True)
        x = round(cx - card.width / 2); yy = round(y + ch / 2 - card.height / 2)
        sh, pad = ellipse_layer(cw, 26, 110, 8)
        im.alpha_composite(sh, (round(cx - cw / 2) - pad, round(y + ch - 14 - pad)))
        im.alpha_composite(card, (x, yy))
    return im.convert('RGB'), (cw, ch, step)

def info(t, r):
    im, (cw, ch, step) = r
    print(t, 'card', cw, 'x', ch, 'step', step, 'row', step * 5 + cw)
    return (t, im)

R9a = [info('S1 แถวตรง · ระยะแบบร้าน (ห่าง 7)', hand9('L1', 205)),
       info('S2 แถวตรง · ระยะ 190 (ซ้อนนิด)', hand9('L1', 190)),
       info('S3 แถวตรง · ระยะ b 176 (ซ้อนขอบ)', hand9('L1', 176)),
       info('S4 แถวตรง · ระยะ 160 (ซ้อนมาก)', hand9('L1', 160))]
R9b = [info('L2 โค้งตื้น · ระยะแบบร้าน', hand9('L2', 205)),
       info('L2 โค้งตื้น · ระยะ b 176', hand9('L2', 176)),
       info('L3 พัดเอียง · ระยะแบบร้าน', hand9('L3', 205)),
       info('L3 พัดเอียง · ระยะ b 176', hand9('L3', 176)),
       info('L4 ซ้อน · เห็น 2/3 ใบ', hand9('L4', ov=0.66)),
       info('L4 ซ้อน · เห็น 4/5 ใบ', hand9('L4', ov=0.80))]
tags_a = ['S1', 'S2', 'S3', 'S4']; tags_b = ['L2-S1', 'L2-S3', 'L3-S1', 'L3-S3', 'L4-66', 'L4-80']
for t, (n, im) in zip(tags_a, R9a): im.save(f'{OUT}/s339m-R9-{t}-full.png')
for t, (n, im) in zip(tags_b, R9b): im.save(f'{OUT}/s339m-R9-{t}-full.png')
sheet(R9a, 'set 339m รอบ 9 · การ์ดม้านั่งขนาดเท่าร้าน · แถวตรง 4 ระยะ · ไม่แสดงช่องว่าง (E3)', f'{OUT}/s339m-R9-spacing.png')
sheet(R9b, 'set 339m รอบ 9 · การ์ดม้านั่งขนาดเท่าร้าน · โค้ง / พัด / ซ้อน · ไม่แสดงช่องว่าง (E3)', f'{OUT}/s339m-R9-layouts.png')
print('r9 ok')
