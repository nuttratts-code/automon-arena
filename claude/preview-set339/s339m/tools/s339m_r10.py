# set 339m round 10: shallow-arc card hand (L2) that GROWS with the card count (owner): centred on the screen,
# 1 card in the middle, 2-5 spread at the shop pitch (no overlap), max width = 5-card hand (owner A1) -> 6 cards squeeze in and overlap.
# Count text "ม้านั่ง n/6" centred UNDER the hand (owner B). Round box + Fight still hidden (C1). Shop card size x1.0, no raised card.
# Usage: same args as s339m_r7.py
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_r8.py'), encoding='utf-8').read().split('def hand(')[0])
CARDS6 = [orig.crop((558 + 205 * i, 42, 756 + 205 * i, 212)) for i in range(5)] + [orig.crop((763, 42, 961, 212))]
fcnt = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 26)
TEXT_H = 40            # room under the cards for the count text
CURVE = 7              # arc depth per (slot offset)^2, as L2

cards = [sc(c.convert('RGBA'), k) for c in CARDS6]
CW, CHH = cards[0].size
PITCH = round(205 * k)              # shop pitch (gap = PITCH - CW)
MAXW = PITCH * 4 + CW               # 5-card hand width

def grow(n):
    im = FLOOR.copy(); bottom_band(im, 150)
    step = PITCH if (n - 1) * PITCH + CW <= MAXW else (MAXW - CW) / (n - 1)
    width = round((n - 1) * step + CW)
    c = (n - 1) / 2
    base = LH - TEXT_H - CHH                       # top of the end cards
    for i in range(n):
        cx = LW / 2 + (i - c) * step
        y = base - CURVE * (c * c - (i - c) ** 2)  # middle highest, ends on the base line
        sh, pad = ellipse_layer(CW, 26, 110, 8)
        im.alpha_composite(sh, (round(cx - CW / 2) - pad, round(y + CHH - 14 - pad)))
        im.alpha_composite(cards[i], (round(cx - CW / 2), round(y)))
    d = ImageDraw.Draw(im)
    d.text((LW / 2, LH - TEXT_H / 2), f'ม้านั่ง {n}/6', font=fcnt, fill=(236, 238, 240), anchor='mm', stroke_width=2, stroke_fill=(6, 8, 10))
    ov = max(0, CW - step)
    lift = round(CURVE * c * c)
    msg = f'{n} ใบ · กว้าง {width} px ({width * 100 // LW}% จอ) · ระยะ {step:.0f} · ' + (f'ซ้อนใบละ {ov:.0f} px' if ov else f'ห่าง {step - CW:.0f} px') + f' · กลางยกสูง {lift} px'
    print(msg)
    return msg, im.convert('RGB')

R10 = [grow(n) for n in range(1, 7)]
for n, (m, im) in enumerate(R10, 1): im.save(f'{OUT}/s339m-R10-n{n}-full.png')
sheet(R10[:3], 'set 339m รอบ 10 · มือการ์ดโค้งตื้น ยืดตามจำนวน (1–3 ใบ) · การ์ดเท่าร้าน · กว้างสุด = 5 ใบ', f'{OUT}/s339m-R10-grow-1to3.png')
sheet(R10[3:], 'set 339m รอบ 10 · มือการ์ดโค้งตื้น ยืดตามจำนวน (4–6 ใบ) · 6 ใบบีบเข้าความกว้าง 5 ใบ → ซ้อน', f'{OUT}/s339m-R10-grow-4to6.png')
print('r10 ok', CW, CHH, PITCH, MAXW)
