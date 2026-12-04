# set 339m round 13: A2 (hand fitted between round text E4 + Fight, owner) with LESS arc so the hand eats less of the field (owner: only lower the arc, many levels).
# Cards unchanged (shop size). CURVE 7 (r12) / 5 / 3.5 (half) / 2 / 0 (flat) on 6 cards; middle lift = 6.25 x CURVE.
# Usage: same args as s339m_r7.py
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_r12.py'), encoding='utf-8').read().split('for fit, tag in')[0])
R = []
for cv in (7, 5, 3.5, 2, 0):
    CURVE = cv
    m, im = grow2(6, True)
    top = LH - TEXT_H - CHH - round(cv * 6.25)
    R.append((f'โค้ง {cv} · ใบกลางยก {round(cv * 6.25)} px · ขอบบนสุด y {top} (จาก 1061) · ' + m.split(' · ', 2)[2], im))
    im.save(f'{OUT}/s339m-R13-c{str(cv).replace(".", "")}-full.png')
    print(R[-1][0])
sheet(R[:3], 'set 339m รอบ 13 · A2 · 6 ใบ · ลดความโค้ง 7 / 5 / 3.5 (ครึ่ง)', f'{OUT}/s339m-R13-curve-a.png')
sheet(R[3:], 'set 339m รอบ 13 · A2 · 6 ใบ · ลดความโค้ง 2 / 0 (แถวตรง)', f'{OUT}/s339m-R13-curve-b.png')
print('r13 ok')
