"""set 339zt sheets. python sheet.py <dir with before-en, after-en, before-th, after-th> <out dir>"""
from PIL import Image, ImageDraw, ImageFont
import sys
D, O = sys.argv[1], sys.argv[2]
F = lambda s: ImageFont.truetype('D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-Bold.ttf', s)
def crop(v, n, box, z):
    im = Image.open(f'{D}/{v}/{n}.png').convert('RGB').crop(box)
    return im.resize((round(im.width * z), round(im.height * z)), Image.LANCZOS)
def sheet(rows, lang, out):
    W = max(2 * round((b[2] - b[0]) * z) for _, _, b, z in rows) + 60
    s = Image.new('RGB', (W, 6000), (18, 21, 27)); d = ImageDraw.Draw(s); y = 14
    for t, n, b, z in rows:
        a, c = crop('before-' + lang, n, b, z), crop('after-' + lang, n, b, z)
        d.text((20, y), t, font=F(24), fill=(240, 200, 90)); y += 38
        for x, w, im in ((20, 'ก่อน', a), (40 + a.width, 'หลัง', c)):
            d.text((x, y), w, font=F(18), fill=(200, 205, 212)); s.paste(im, (x, y + 28))
        y += 28 + a.height + 20
    s.crop((0, 0, W, y)).save(f'{O}/{out}')
sheet([('1 ชื่อเผ่า', '2-tribes', (0, 250, 170, 490), 1.8), ('2 รอบ → Round · 3 ม้านั่ง → Bench', '1-shop', (0, 770, 900, 900), 1.05),
       ('4 ช่องพัก → Extra', '3-rest', (1080, 400, 1400, 616), 1.5), ('5 ฟรี → Free', '5-free-after', (90, 20, 520, 250), 1.6),
       ('7 หน้าต่างร้านค้า', '7-shop-popup', (260, 0, 1340, 900), .85)], 'en', 's339zt-2-english.png')
sheet([('แถบหลังกดสุ่มฟรี', '5-free-after', (0, 20, 800, 310), 1.1), ('แถบเงินไม่พอ (ปกติไม่ขึ้น ปุ่มดับก่อน)', '6-no-gold', (0, 20, 800, 310), 1.1),
       ('หน้าต่างร้านค้า', '7-shop-popup', (270, 40, 1330, 400), .88)], 'th', 's339zt-3-thai.png')
