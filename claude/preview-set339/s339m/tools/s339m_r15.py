# set 339m round 15 (339n): owner OK r14 (curve 3.5, A2, 5 cards overlap 4 px OK = B1) + "use the real cards" (A1):
# cards = latest gui327 p1_shop (339k tuned: name 7 / price 8 / price box moved, emblem B 50 %), rendered by Godot on a
# transparent background at scale 219/107 (gui327/tests/s339n_cards.gd -> gui327/out/s339n/cards_row.png).
# Only 5 distinct shop cards exist -> card 6 = Volcanmole again. Usage: same args as s339m_r7.py + CARDROW env = path of cards_row.png
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 's339m_r14.py'), encoding='utf-8').read().split('R = []')[0]
exec(src)
S = 219 / 107
row = Image.open(os.environ['CARDROW']).convert('RGBA')
real = [row.crop((round((10 + 120 * i) * S), round(10 * S), round((10 + 120 * i) * S) + 219, round(10 * S) + 188)) for i in range(5)]
cards = real + [real[1]]
CW, CHH = cards[0].size
print('real cards', CW, CHH)
R = []
for n, h in ((1, None), (2, None), (3, None), (4, None), (5, None), (6, None), (6, 2), (4, 1)):
    m, im = hand(n, h)
    im.save(f'{OUT}/s339m-R15-n{n}' + (f'-h{h + 1}' if h is not None else '') + '-full.png')
    R.append((m, im))
sheet(R[0:3], 'set 339m รอบ 15 · การ์ดจริงรุ่นล่าสุด · โค้ง 3.5 · A2 · 1 / 2 / 3 ใบ', f'{OUT}/s339m-R15-n1to3.png')
sheet(R[3:6], 'set 339m รอบ 15 · การ์ดจริงรุ่นล่าสุด · โค้ง 3.5 · A2 · 4 / 5 / 6 ใบ (ใบ 6 = Volcanmole ซ้ำ)', f'{OUT}/s339m-R15-n4to6.png')
sheet(R[6:], 'set 339m รอบ 15 · การ์ดจริง · เมาส์ชี้ (ใบอยู่ที่เดิม ขึ้นบนสุด) · 6 ใบชี้ใบ 3 / 4 ใบชี้ใบ 2', f'{OUT}/s339m-R15-hover.png')
print('r15 ok')
