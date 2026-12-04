# set 339m round 8: bench as a card hand (owner liked N3) — many layouts; name + price bar kept (owner: the spot will show the sell price)
# layouts: L1 straight row · L2 shallow arc · L3 tilted fan · L4 overlapping · L5 mini x0.6 straight (all with empty = dark card + "+")
# empty slots on L1: E1 dark card + "+" · E2 very faint card shadow · E3 no empty slots, count "ม้านั่ง 2/6" instead
# Usage: same args as s339m_r7.py
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_r7.py'), encoding='utf-8').read().split('def n1():')[0])
CARDS = [orig.crop((558, 42, 756, 212)), orig.crop((763, 42, 961, 212))]

def hand(layout='L1', empty='E1', f=0.78):
    im = FLOOR.copy(); bottom_band(im, 150)
    cards = [sc(c.convert('RGBA'), f * k) for c in CARDS]
    cw, ch = cards[0].size
    if layout == 'L4':
        step = round(cw * 0.66)
    else:
        step = cw + 10
    curve = {'L2': 7, 'L3': 9}.get(layout, 0)
    lift = 44 if curve else 0
    for i in range(6):
        cx = LW / 2 + (i - 2.5) * step
        y = LH - ch - 14 - lift + curve * (i - 2.5) ** 2 - (22 if i == 0 else 0)
        ang = -(i - 2.5) * 3.2 if layout == 'L3' else 0
        if i < 2:
            card = cards[i]
        elif empty == 'E1':
            card = cut_rect(cw, ch, 14, 110); card.alpha_composite(alpha_mul(PLUS, 0.7), (round(cw / 2 - PLUS.width / 2), round(ch / 2 - PLUS.height / 2)))
        elif empty == 'E2':
            card = cut_rect(cw, ch, 14, 45)
        else:
            if i == 2:
                d = ImageDraw.Draw(im)
                d.text((cx - cw / 2 + 10, LH - 14 - ch / 2), 'ม้านั่ง 2/6', font=fth, fill=(236, 238, 240), anchor='lm', stroke_width=2, stroke_fill=(6, 8, 10))
            continue
        if ang:
            card = card.rotate(ang, Image.BICUBIC, expand=True)
        x = round(cx - card.width / 2); yy = round(y + ch / 2 - card.height / 2)
        if i < 2:
            sh, pad = ellipse_layer(cw, 26, 110, 8)
            im.alpha_composite(sh, (round(cx - cw / 2) - pad, round(y + ch - 14 - pad)))
        im.alpha_composite(card, (x, yy))
    return im.convert('RGB')

R8a = [('L1 แถวตรง เท่ากันทุกใบ (ใบซ้ายยก = เลือกอยู่)', hand('L1')),
       ('L2 โค้งตื้น', hand('L2')),
       ('L3 พัดเอียง (การ์ดเอียง 3° ต่อใบ)', hand('L3')),
       ('L4 ซ้อนกันบางส่วน (เห็น 2/3 ใบ)', hand('L4', f=0.9)),
       ('L5 การ์ดจิ๋ว ×0.6 แถวตรง', hand('L1', f=0.6))]
R8b = [('E1 ช่องว่าง = การ์ดมืด + (แถวตรง)', hand('L1', 'E1')),
       ('E2 ช่องว่าง = เงาการ์ดจางมาก', hand('L1', 'E2')),
       ('E3 ไม่แสดงช่องว่าง · บอกจำนวน "ม้านั่ง 2/6" แทน', hand('L1', 'E3'))]
for t, (n, im) in zip(['L1', 'L2', 'L3', 'L4', 'L5'], R8a): im.save(f'{OUT}/s339m-R8-{t}-full.png')
for t, (n, im) in zip(['E1', 'E2', 'E3'], R8b): im.save(f'{OUT}/s339m-R8-{t}-full.png')
sheet(R8a, 'set 339m รอบ 8 · ม้านั่งแบบการ์ด · 5 แบบการวาง · แถบชื่อ + ราคาคงไว้ (ต่อไปใช้บอกราคาขาย)', f'{OUT}/s339m-R8-layouts.png')
sheet(R8b, 'set 339m รอบ 8 · ม้านั่งแบบการ์ด · ช่องว่าง 3 แบบ (บนแถวตรง)', f'{OUT}/s339m-R8-empty.png')
print('r8 ok')
