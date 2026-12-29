# r4r cont. 3: mock (s339u4r_tribe_base_mock.py, I / Jb) | real (k<R> shots, detail_panel.gd) | diff ×4, 1920 + 1600.
# Extra real-only rows: HL-5 ★2 tab (skill text rebuilt by _switch_vl), WN-6 (อสูร + ภูติ: C1), PL-2 (fire + bolt).
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageChops
src = open('s339u4r_tribe_base_mock.py', encoding='utf-8').read().split('for R, c in CFG.items():')[0]
exec(src)
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
for R, c in CFG.items():
    rows = [('2_hl5', 'TH', 'HL-5 ไทย', 'Jb'), ('2_hl5', 'EN', 'HL-5 อังกฤษ', 'Jb'), ('1_board1', 'TH', 'วายุ ไทย', 'I'),
            ('1_board1', 'EN', 'วายุ อังกฤษ', 'I'), ('3_shop', 'TH', 'ภูติ ไทย', 'I'), ('3_shop', 'EN', 'ภูติ อังกฤษ', 'I'),
            ('2_hl5', 'TH_s2', 'HL-5 ดาว 2 (ของจริงเท่านั้น)', None), ('4_wn6', 'TH', 'WN-6 อสูร+ภูติ ไทย (ของจริงเท่านั้น)', None),
            ('4_wn6', 'EN', 'WN-6 อังกฤษ', None), ('5_pl2', 'TH', 'PL-2 ไฟ+สายฟ้า ไทย (ของจริงเท่านั้น)', None), ('5_pl2', 'EN', 'PL-2 อังกฤษ', None)]
    vx0, vy0, vx1, vy1 = c['view']; Z = 2
    cw, ch = (vx1 - vx0) * Z, (vy1 - vy0) * Z
    sheet = Image.new('RGB', (10 + 3 * (cw + 12), 10 + len(rows) * (ch + 30)), (24, 26, 30)); dr = ImageDraw.Draw(sheet)
    for ri, (st, L, rl, v) in enumerate(rows):
        y = 10 + ri * (ch + 30)
        real = Image.open(f'{SRC}/k{R}_{st}_real_{L}.png').convert('RGB')
        rc = real.crop(c['view'])
        cells = [('ตัวอย่าง', None), ('ของจริง (detail_panel.gd)', rc), ('ต่าง ×4', None)]
        if v:
            mk, _ = variant(R, st, L, v); mc = mk.crop(c['view'])
            d = np.asarray(ImageChops.difference(mc, rc)).astype(int) * 4
            cells = [('ตัวอย่าง', mc), ('ของจริง (detail_panel.gd)', rc), (f'ต่าง ×4 · {int((np.asarray(ImageChops.difference(mc, rc)).sum(axis=2) > 24).sum())} px', Image.fromarray(np.clip(d, 0, 255).astype(np.uint8)))]
        for ci, (lab, im) in enumerate(cells):
            x = 10 + ci * (cw + 12)
            dr.text((x, y), f'{R} · {rl} · {lab}' if ci == 0 else lab, fill=(255, 220, 120), font=T)
            if im is not None: sheet.paste(im.resize((cw, ch), Image.NEAREST), (x, y + 24))
    sheet.save(f'{OUT}/s339u4r-{R}-tribe-base-mock-vs-real.png'); print(R, sheet.size)
