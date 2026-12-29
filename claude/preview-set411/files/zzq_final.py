# 411zzq sheets for the owner: python zzq_final.py <work folder with c1 c2 c3> <out folder>
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFont
W, OUT = sys.argv[1], sys.argv[2]
F = lambda n, b=False: ImageFont.truetype('C:/Windows/Fonts/' + ('leelawdb.ttf' if b else 'leelawad.ttf'), n)
HITS = [('c1', 'h174235', 'ตัวสีขาว'), ('c2', 'h007936', 'ตัวสีแดงส้ม'), ('c3', 'h348453', 'ตัวสีเข้ม')]
L = [('0w', 'ของเดิม', ''), ('1w', 'A1 ฟันใหญ่ + ประกาย', 'C1 ขาว เงาเข้ม'), ('1r', 'A1 ฟันใหญ่ + ประกาย', 'C2 ขาว ขอบแดง'), ('2w', 'A2 สามเส้นหนา', 'C1 ขาว เงาเข้ม'),
     ('2r', 'A2 สามเส้นหนา', 'C2 ขาว ขอบแดง'), ('3w', 'A3 ประกายอย่างเดียว', 'C1 ขาว เงาเข้ม'), ('3r', 'A3 ประกายอย่างเดียว', 'C2 ขาว ขอบแดง')]
BG, YE, GR = (22, 22, 26), (255, 214, 90), (205, 205, 210)
op = lambda p: Image.open(p).convert('RGB')
cut = lambda im, c: im.crop((170 - c // 2, 170 - c // 2, 170 + c // 2, 170 + c // 2))

# 1. all looks, true size
C, G, X = 264, 4, 96
im = Image.new('RGB', (X + 7 * (C + G), 74 + 6 * (C + G) + 2 * 14), BG); d = ImageDraw.Draw(im)
for i, (_, a, b) in enumerate(L):
    d.text((X + i * (C + G) + 4, 8), a, font=F(22, True), fill=YE if i else GR); d.text((X + i * (C + G) + 4, 38), b, font=F(20), fill=GR)
for r, (t, s, n) in enumerate(HITS):
    for k, i_ in enumerate((1, 2)):
        y = 74 + (r * 2 + k) * (C + G) + r * 14
        d.text((6, y + 6), n if k == 0 else '', font=F(17, True), fill=YE); d.text((6, y + 34), ('0.07 วิ', '0.14 วิ')[k], font=F(18), fill=GR)
        d.text((6, y + 58), ('ก่อนเลขขึ้น', 'เลขขึ้นแล้ว')[k], font=F(16), fill=GR)
        for i, (l, _, _) in enumerate(L): im.paste(cut(op(f'{W}/{t}/{s}_{i_}_{l}_s1.png'), C), (X + i * (C + G), y))
im.save(OUT + '/r72-hit-looks.jpg', quality=92); print(im.size)

# 2. picture by picture, white look + red look of every shape on the red creature
C = 250; t, s, _ = HITS[1]; AT = ['0.04', '0.07', '0.14', '0.19', '0.24', '0.31']
im = Image.new('RGB', (190 + 6 * (C + G), 40 + 7 * (C + G)), BG); d = ImageDraw.Draw(im)
for i, a in enumerate(AT): d.text((190 + i * (C + G) + 4, 8), a + ' วิ', font=F(21, True), fill=YE)
for r, (l, a, b) in enumerate(L):
    y = 40 + r * (C + G); p = a.split(' + ')
    for j, x in enumerate([p[0]] + (['+ ' + p[1]] if len(p) > 1 else []) + [b]): d.text((6, y + 8 + j * 28), x, font=F(20, j == 0), fill=YE if j == 0 else GR)
    for i in range(6): im.paste(cut(op(f'{W}/{t}/{s}_{i}_{l}_s1.png'), C), (190 + i * (C + G), y))
im.save(OUT + '/r73-hit-times.jpg', quality=91); print(im.size)

# 3. three sizes (D1), shape A1
C = 300; im = Image.new('RGB', (150 + 3 * (C + G), 72 + 2 * (C + G)), BG); d = ImageDraw.Draw(im)
for z, (a, b) in enumerate((('เบา', 'ต่ำกว่า 5% ของเลือดเต็ม'), ('กลาง', '5-15%'), ('แรง', '15% ขึ้นไป'))):
    d.text((150 + z * (C + G) + 4, 6), a, font=F(24, True), fill=YE); d.text((150 + z * (C + G) + 4, 38), b, font=F(20), fill=GR)
    for r, l in enumerate(('1w', '1r')):
        im.paste(cut(op(f'{W}/{t}/{s}_1_{l}_s{z}.png'), C), (150 + z * (C + G), 72 + r * (C + G)))
        d.text((6, 80 + r * (C + G)), ('C1 เงาเข้ม', 'C2 ขอบแดง')[r], font=F(20), fill=GR)
im.save(OUT + '/r74-hit-sizes.jpg', quality=92); print(im.size)

# numbers: how much of the look stands out from the scene (0.07 s, numbers hidden), how much the number covers then
lum = lambda x: (x * [.299, .587, .114]).sum(2)
for t, s, n in HITS:
    none = np.asarray(op(f'{W}/{t}/{s}_1_none.png')).astype(int); row = []
    for l, _, _ in L:
        b = np.asarray(op(f'{W}/{t}/{s}_1_{l}_nonum.png')).astype(int); a = np.asarray(op(f'{W}/{t}/{s}_1_{l}_s1.png')).astype(int)
        m = np.abs(b - none).max(2) > 30; c = np.abs(a - b).max(2) > 30
        row.append(f'{l}: {m.sum()} px, step lum {np.median(np.abs(lum(b) - lum(none))[m]):.0f} rgb {np.median(np.abs(b - none).max(2)[m]):.0f}, covered {100 * (m & c).sum() / m.sum():.0f}%')
    print(t, ' | '.join(row))
