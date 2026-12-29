# set 339zz: paw samples on fresh shots of the shop (s339zz_base). python -I sheet_samples.py <preview dir> <work dir>
import sys
from PIL import Image, ImageDraw, ImageFont
PS, W = sys.argv[1:3]
sys.path.insert(0, PS)
from paw import icon
SH = W + '/s339zz_base/'
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/LeelUIsl.ttf' if False else 'C:/Windows/Fonts/LeelawUI.ttf', n)
FB = lambda n: ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', n)
SLOT = {'dth': ((860.93, 45.31), (1088.76, 45.31), (218.99, 187.89)), 'lth': ((611.36, 32.8), (776.11, 32.8), (158.35, 136.0))}
PAW_H = .44  # of the slot height; placed on the slot's own centre, both ways
def shop(tag, k):  # left slot = nothing behind, right slot = the dark floor kept
    a = Image.open(f'{SH}{tag}-bare.png').convert('RGB'); b = Image.open(f'{SH}{tag}-floor.png').convert('RGB')
    s1, s2, (w, h) = SLOT[tag]
    box = tuple(round(v) for v in (s2[0] - 2, s2[1] - 2, s2[0] + w + 2, s2[1] + h + 2)); a.paste(b.crop(box), box[:2])
    if k:
        p = icon(k); ph = round(h * PAW_H); p = p.resize((round(p.width * ph / p.height), ph), Image.LANCZOS)
        for s in (s1, s2): a.paste(p, (round(s[0] + w / 2 - p.width / 2), round(s[1] + h / 2 - ph / 2)), p)
    return a
NAMES = {'1': ('1', 'ทรงมน 2 โทน · สีจาง', 'ทรงเดียวกับแม่กุญแจ / หัวใจ / ถ้วย'), '2': ('2', 'ทรงมน 2 โทน · สีงาช้าง', 'สีเดียวกับแม่กุญแจและปุ่มรีโรล'),
         '3': ('3', 'ทรงมีเล็บ ขอบดำ · สีจาง', 'ทรงเดียวกับตราเผ่าบนการ์ด'), '4': ('4', 'ทรงมีเล็บ ขอบดำ · สีขาว', 'เหมือนตราเผ่าบนการ์ดทุกอย่าง')}
if __name__ == '__main__':
    CX = (520, 12, 1800, 248); rw, rh = CX[2] - CX[0], CX[3] - CX[1]; L = 330
    im = Image.new('RGB', (L + rw + 20, 70 + 4 * (rh + 16) + 10), (24, 26, 30)); d = ImageDraw.Draw(im)
    d.text((20, 20), 'ช่องที่ซื้อแล้ว: เลขแถว = แบบรอยเท้า', font=FB(24), fill=(240, 240, 240))
    for s, t in ((SLOT['dth'][0], 'ก  ไม่มีพื้น'), (SLOT['dth'][1], 'ข  เหลือพื้นมืด')):
        x = L + s[0] - CX[0] + SLOT['dth'][2][0] / 2; d.text((x, 34), t, font=FB(24), fill=(255, 214, 120), anchor='mm')
    for i, k in enumerate('1234'):
        y = 70 + i * (rh + 16); im.paste(shop('dth', k).crop(CX), (L, y))
        n, a, b = NAMES[k]; d.text((20, y + 40), n, font=FB(64), fill=(255, 214, 120)); d.text((20, y + 128), a, font=FB(21), fill=(240, 240, 240)); d.text((20, y + 162), b, font=F(18), fill=(170, 178, 186))
    im.save(W + '/s339zz-1-samples.png'); print(im.size)
    # icons next to the game's own icons, x big
    U = sys.argv[3] + '/data/ui_shop/'
    fam = [U + 'icon_lock_s336t.png', U + 's339zs_heart.png', U + 's339zs_trophy.png', None, '1', '2', None, U + 'glyphol_steel.png', U + 'glyphol_fiend.png', U + 'glyphol_wind.png', None, '3', '4']
    im2 = Image.new('RGB', (1660, 210), (18, 28, 36)); x = 20; d = ImageDraw.Draw(im2)
    for f in fam:
        if f is None: x += 26; d.line((x - 18, 30, x - 18, 180), fill=(60, 74, 84), width=2); continue
        p = icon(f) if len(f) == 1 else Image.open(f).convert('RGBA'); p = p.crop(p.getchannel('A').getbbox()); h = 130; p = p.resize((round(p.width * h / p.height), h), Image.LANCZOS)
        im2.paste(p, (x, 25), p)
        if len(f) == 1: d.text((x + p.width / 2, 182), f, font=FB(24), fill=(255, 214, 120), anchor='mm')
        x += p.width + 22
    im2.crop((0, 0, x, 210)).save(W + '/s339zz-2-icons.png'); print(x)
