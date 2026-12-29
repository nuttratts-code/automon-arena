"""set 339zu sheets. python sheet.py <shots dir> <out dir>"""
import sys

from PIL import Image, ImageDraw, ImageFont
D, O = sys.argv[1:3]
F = lambda s: ImageFont.truetype('D:/GitHub/automon-scratch/s342h/g/data/fonts/IBMPlexSansThai-Bold.ttf', s)
Q = 2.2110                                                   # 1920 px per UI
RX, RY, LY = 69.71 * Q, 36.35 * Q, 77.46 * Q                 # button left, Reroll top, Lock top on the shot
K, B = -0.634, 609.28 / 4.5 * Q                              # the Reroll's streak line: x = K * y + B (px, from the Reroll's corner)


def crop(n, box, z, f=Image.NEAREST):
    im = Image.open(f'{D}/1920-{n}.png').convert('RGB').crop(box)
    return im.resize((round(im.width * z), round(im.height * z)), f)


def line(im, box, z, kl, bl):                                 # red = the Reroll's streak, blue = the Lock's (kl, bl in texture px)
    d = ImageDraw.Draw(im)
    for top, h, k, b, c in ((RY, 38.4 * Q, K, B, (255, 80, 80)), (LY, 29.1 * Q, kl, bl / 4.5 * Q, (90, 210, 255))):
        d.line([((RX + k * y + b - box[0]) * z, (top + y - box[1]) * z) for y in (0, h)], fill=c, width=2)
    return im


def sheet(rows, out):
    W = max(sum(i.width for _, i in r) + 20 * (len(r) + 1) for r in rows); s = Image.new('RGB', (W, 5000), (18, 21, 27)); d = ImageDraw.Draw(s); y = 14
    for r in rows:
        x = 20
        for t, i in r:
            d.text((x, y), t, font=F(22), fill=(240, 200, 90)); s.paste(i, (x, y + 34)); x += i.width + 20
        y += 34 + max(i.height for _, i in r) + 18
    s.crop((0, 0, W, y)).save(f'{O}/{out}')


big = (145, 72, 612, 244)
wide = (60, 24, 760, 262)
sheet([[('ตอนนี้', crop('now', big, 2)), ('ใหม่ A2 + B1', crop('new', big, 2))],
       [('ตอนนี้: แดง 57.6° · ฟ้า 50.0° (ไม่ขนาน)', line(crop('now', big, 2), big, 2, -0.838, 609.35)), ('ใหม่: แดง 57.6° · ฟ้า 57.6° (ขนาน)', line(crop('new', big, 2), big, 2, K, 609.35 + (-0.838 - K) * 9))],
       [('ตอนนี้ (ทั้งมุมร้าน)', crop('now', wide, 1.334, Image.LANCZOS)), ('ใหม่ (ทั้งมุมร้าน)', crop('new', wide, 1.334, Image.LANCZOS))]], 's339zu-3-parallel.png')
ic = (145, 72, 320, 244)
sheet([[('กดล็อกค้าง', crop('new-lockpick', big, 1.5, Image.LANCZOS)), ('เงินไม่พอ', crop('new-nogold', big, 1.5, Image.LANCZOS))],
       [('ปุ่มแบบแคบ (ร้าน 6 ช่องขึ้นไป) ตอนนี้', crop('icon-now', ic, 3)), ('ปุ่มแบบแคบ ใหม่', crop('icon-new', ic, 3))]], 's339zu-4-states.png')
z = (145, 72, 300, 190)
sheet([[('ขอบ ตอนนี้ ×5', crop('now', z, 5)), ('ขอบ ใหม่ ×5', crop('new', z, 5))],
       [('ขอบแสงปุ่มล็อก ตอนนี้ ×5', crop('now', (330, 165, 485, 240), 5)), ('ขอบแสงปุ่มล็อก ใหม่ ×5', crop('new', (330, 165, 485, 240), 5))]], 'zoom.png')
