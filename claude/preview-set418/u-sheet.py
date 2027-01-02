# set 418u: the sheets for the owner, cut from the real shots at real pixels (u-shot.sh th + en first). python u-sheet.py
import importlib.util, os
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('smock', HERE + 's-mock.py'); S = importlib.util.module_from_spec(sp); sp.loader.exec_module(S)
O = 'D:/GitHub/automon-scratch/s418-food/u/out/u-%s.png'
def sheet(name, cells, W, H):
    o = Image.new('RGBA', (2 * W + 60, (len(cells) + 1) // 2 * (H + 84) + 20), (18, 23, 30, 255))
    for n, (f, box, a, b) in enumerate(cells):
        x, y = 20 + n % 2 * (W + 20), 20 + n // 2 * (H + 84)
        S.text(o, x + 4, y + 30, a, S.F_LAB, S.INK); S.text(o, x + 4 + S.F_LAB.getlength(a) + 22, y + 32, b, S.F_SUB, S.MUTE)
        o.paste(Image.open(O % f).convert('RGB').crop(box), (x, y + 62))
    o.convert('RGB').save(HERE + name); print(name, o.size)
B = (270, 130, 1650, 950)
def four(L, t): return [(L + '-' + f, B, a, b) for f, a, b in t]
sheet('u-th.png', four('th', (('win-X10-D6-X9', 'ชนะ', 'สามระดับ'), ('boss-X9-T10', 'ชนะบอส', 'สองใบอยู่กลาง'), ('sc-T10-X7-F1', 'โอกาสสุดท้าย', 'ตำนานสามใบ'), ('win-T8-X8-C4', 'ข้อความยาวที่สุด', 'ธงเผ่ามีแล้ว 1 ชิ้น'))), B[2] - B[0], B[3] - B[1])
sheet('u-en.png', four('en', (('win-X10-D6-X9', 'ชนะ', 'อังกฤษ'), ('boss-X9-T10', 'ชนะบอส', 'อังกฤษ'))), B[2] - B[0], B[3] - B[1])
c = (310, 225, 770, 790)
o = Image.new('RGBA', (3 * 460 + 80 + 20 + 1380, 565 + 104), (18, 23, 30, 255))
for i, (f, a) in enumerate((('win-T8-X8-C4', 'ปกติ'), ('hover', 'ชี้เมาส์'), ('down', 'กดค้าง'))):
    S.text(o, 24 + i * 480, 50, a, S.F_LAB, S.INK); o.paste(Image.open(O % ('th-' + f)).convert('RGB').crop(c), (20 + i * 480, 82))
S.text(o, 1484, 50, 'กดธงเผ่าแล้ว', S.F_LAB, S.INK); o.paste(Image.open(O % 'th-flag').convert('RGB').crop((270, 258, 1650, 823)), (1480, 82))
o.convert('RGB').save(HERE + 'u-press.png'); print('u-press.png', o.size)
