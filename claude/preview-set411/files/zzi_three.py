# 411zzi mock 2 (PIL), the owner's own rule: damage = symbol + WHITE number, got back = coloured number only, buff = symbol + number in the stat's colour
# run: python zzi_three.py <out.jpg>
import sys
exec(open('D:/GitHub/automon-arena/claude/preview-set411/files/zzi_marks.py', encoding='utf-8').read().split("if __name__")[0])
def sym(im, kind, s, cx, cy, c, dot=2, white=False):
    ic = Image.open(ICON % kind).convert('RGBA'); ic = ic.crop(ic.getbbox()); iw, ih = ic.size
    rows = digits(s); w = len(rows[0]); gap = 2; x0 = round(cx - (iw + gap + w) * dot / 2); yi = round(cy - ih * dot / 2)
    a = ic.load(); d = ImageDraw.Draw(im)
    edge(d, lambda x, y: 0 <= x < iw and 0 <= y < ih and a[x, y][3] > 127, x0, yi, iw, ih, dot, 1)
    draw(im, rows, x0 + (iw + gap + w / 2) * dot, cy, c, dot, white)
    big = ic.resize((iw * dot, ih * dot), 0); im.paste(big, (x0, yi), big)
def one(im, it, cx, cy, dot=2):
    sort, kind, s, c = it
    if sort == 'got': draw(im, digits(s), cx, cy, COL[c], dot)
    else: sym(im, kind, s, cx, cy, COL[c], dot, sort == 'dmg')
A = [('dmg', 'atk', '12', 'hit'), ('dmg', 'shock', '5', 'hit'), ('got', '', '8', 'heal'), ('dmg', 'burn', '36', 'hit'), ('got', '', '20', 'armor')]
B = [('buf', 'atk', '4', 'atkUp'), ('buf', 'shock', '5', 'shockUp'), ('buf', 'heal', '6', 'healUp'), ('buf', 'burn', '3', 'burnUp'), ('buf', 'armor', '2', 'armUp')]
H = base.height * 2
im = Image.new('RGB', (1648, 42 + H + 330), (22, 22, 27)); d = ImageDraw.Draw(im)
for k, (l, t) in enumerate([(A, 'ดาเมจ (ตี ช็อต ไฟ) + ได้คืน (HP 8, เกราะ 20)'), (B, 'บัฟ: ตี / ช็อต / ฮีล / ไฟ / เกราะ')]):
    p = base.copy()
    for it, (x, y) in zip(l, BODY): one(p, it, x, y + UPLIFT)
    im.paste(p.resize((820, H), 0), (k * 828, 42)); d.text((k * 828 + 8, 5), t, font=F(24), fill=(255, 214, 90))
ground = base.crop((0, 165, 114, 185)).resize((1648, 290), 0); y0 = 42 + H + 40; im.paste(ground, (0, y0)); d.text((8, y0 - 35), 'ซูมคู่ที่เคยซ้ำกัน', font=F(24), fill=(255, 214, 90))
PAIR = [('ตี', ('dmg', 'atk', '4', 'hit'), ('buf', 'atk', '4', 'atkUp')), ('ไฟ', ('dmg', 'burn', '3', 'hit'), ('buf', 'burn', '3', 'burnUp')), ('ช็อต', ('dmg', 'shock', '5', 'hit'), ('buf', 'shock', '5', 'shockUp')), ('HP', ('got', '', '6', 'heal'), ('buf', 'heal', '6', 'healUp')), ('เกราะ', ('got', '', '2', 'armor'), ('buf', 'armor', '2', 'armUp'))]
for i, (n, a, b) in enumerate(PAIR):
    x = 240 + i * 292
    one(im, a, x, y0 + 90, 5); one(im, b, x, y0 + 215, 5)
for t, y in (('โดน / ได้คืน', 78), ('บัฟ', 203)):
    d.rectangle([0, y0 + y - 8, 134, y0 + y + 34], fill=(22, 22, 27)); d.text((8, y0 + y), t, font=F(19), fill=WHITE)
im.save(sys.argv[1], quality=93)
