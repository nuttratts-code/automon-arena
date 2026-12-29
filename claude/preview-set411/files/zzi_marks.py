# 411zzi mock (PIL): damage = digits only; what tells a gain from a hit? the symbol itself (X1), symbol + place over the head (X2), symbol + new up mark over the head (X3)
# run: python zzi_marks.py <out.jpg>   (helper = zzf_sym.py; its base picture lives in the 411zzf chat's scratchpad)
import sys
exec(open('D:/GitHub/automon-arena/claude/preview-set411/files/zzf_sym.py', encoding='utf-8').read().split("def scene(")[0])
ICON = 'D:/GitHub/automon-scratch/s411fx/g/data/ui_icons/px12s_%s.png'
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
UPLIFT = 26
base = Image.open(S + 'o/2200/n2/before.png').convert('RGB').crop((770, 390 - UPLIFT, 1180, 650))
WHITE = (255, 255, 255)
# up mark: as tall and as heavy as a digit (strokes of 2-3 dots, light top, dark foot)
UP = ["...LL...", "..LLLL..", ".LLMMLL.", "LLMMMMLL", "..MMMM..", "..MMMM..", "..DDDD..", "........"]
def edge(d, on, x0, y0, w, h, dot, r):
    for y in range(-r, h + r):
        for x in range(-r, w + r):
            if any(on(x + i, y + j) for i in range(-r, r + 1) for j in range(-r, r + 1) if abs(i) + abs(j) <= r):
                d.rectangle([x0 + x * dot, y0 + y * dot, x0 + x * dot + dot - 1, y0 + y * dot + dot - 1], fill=LINE)
def gain(im, kind, s, cx, cy, c, mark, dot=2):
    """icon of the stat tag (12 dots) + digits (8 dots), one height, one common edge"""
    ic = Image.open(ICON % kind).convert('RGBA'); bb = ic.getbbox(); ic = ic.crop(bb); iw, ih = ic.size
    rows = digits(s) if not mark else join([digits(s), UP], [2])
    w = len(rows[0]); gap = 2; W = iw + gap + w
    x0 = round(cx - W * dot / 2); yi = round(cy - ih * dot / 2); xd = x0 + (iw + gap) * dot; yd = round(cy - 4 * dot)
    d = ImageDraw.Draw(im); a = ic.load()
    edge(d, lambda x, y: 0 <= x < iw and 0 <= y < ih and a[x, y][3] > 127, x0, yi, iw, ih, dot, 1)
    draw(im, rows, xd + w * dot / 2, cy, c, dot)
    big = ic.resize((iw * dot, ih * dot), 0); im.paste(big, (x0, yi), big)
BODY = [(55, 52), (184, 54), (312, 44), (176, 183), (336, 178)]
HEAD = [(62, 6), (178, 2), (300, -4), (152, 129), (316, 117)]
HIT = [(0, '12', 'hit'), (1, '5', 'shock'), (3, '3', 'burn')]
GOT = [(2, 'heal', '8', 'heal'), (4, 'armor', '20', 'armor')]
BUF = [(0, 'atk', '4', 'atkUp'), (1, 'shock', '5', 'shockUp'), (2, 'heal', '6', 'healUp'), (3, 'burn', '3', 'burnUp'), (4, 'hp', '30', 'hp')]
def scene2(way, buffs):
    im = base.copy(); P = BODY if way == 1 else HEAD
    if not buffs:
        for i, s, c in HIT: draw(im, digits(s), BODY[i][0], BODY[i][1] + UPLIFT, COL[c], 2, c == 'hit')
    for i, k, s, c in (BUF if buffs else GOT): gain(im, k, s, P[i][0], P[i][1] + UPLIFT, COL[c], way == 3 and buffs)
    return im
if __name__ == '__main__':
    H = base.height * 2; R = H + 42
    im = Image.new('RGB', (1648, 3 * R), (22, 22, 27)); d = ImageDraw.Draw(im)
    for j, l in enumerate(['X1  มีสัญลักษณ์ = ได้ · เลขล้วน = โดน', 'X2  เหมือน X1 แต่ของที่ได้ ขึ้นเหนือหัว', 'X3  เหมือน X2 + ลูกศรขึ้นเฉพาะบัฟ']):
        y = j * R
        d.text((8, y + 5), l, font=F(24), fill=(255, 214, 90)); d.text((836, y + 5), 'บัฟ: ตี / ช็อต / ฮีล / ไฟ / Max HP', font=F(24), fill=WHITE)
        t = 'โดน + ฮีล 8 + เกราะ 20'; d.text((812 - d.textlength(t, font=F(20)), y + 9), t, font=F(20), fill=WHITE)
        im.paste(scene2(j + 1, False).resize((820, H), 0), (0, y + 42)); im.paste(scene2(j + 1, True).resize((820, H), 0), (828, y + 42))
    im.save(sys.argv[1], quality=93)
