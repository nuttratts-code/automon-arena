# 411zzg mock (PIL): how other games do it. W1 = gains at the stat tag / HP bar, W2 = gains as a floating tag. Damage = digits only in both.
# run: python zzg_ways.py <out.jpg>   (helper = zzf_sym.py; its base picture lives in the 411zzf chat's scratchpad)
import sys
exec(open('D:/GitHub/automon-arena/claude/preview-set411/files/zzf_sym.py', encoding='utf-8').read().split("def scene(")[0])
ICON = 'D:/GitHub/automon-scratch/s411fx/g/data/ui_icons/px12s_%s.png'
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
TAGC = {'atk': (178, 44, 52), 'burn': (196, 92, 30), 'shock': (176, 132, 20), 'heal': (44, 128, 62), 'hp': (44, 128, 62), 'armor': (38, 98, 168), 'multi': (98, 70, 170)}
WHITE = (255, 255, 255)

def num(im, s, cx, cy, c, dot, white=False, edge=2):
    plus = s.startswith('+')
    rows = join([PLUS, digits(s[1:])], [1]) if plus else digits(s)
    if edge == 2: draw(im, rows, cx, cy, c, dot, white)
    else:
        w = len(rows[0]); d = ImageDraw.Draw(im); x0 = round(cx - w * dot / 2); y0 = round(cy - 4 * dot)
        on = lambda x, y: 0 <= y < 8 and 0 <= x < w and rows[y][x] != '.'
        for f, col in ((1, LINE), (0, WHITE)):
            for y in range(-1, 9):
                for x in range(-1, w + 1):
                    if (on(x, y) if f == 0 else any(on(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1))):
                        d.rectangle([x0 + x * dot, y0 + y * dot, x0 + x * dot + dot - 1, y0 + y * dot + dot - 1], fill=col)
    return len(rows[0]) * dot

def tag(im, kind, s, cx, cy, dot, lit):
    """the game's own stat tag: icon + white digits on a cut plate. lit = bright edge of the moment it changes"""
    plus = s.startswith('+')
    wn = len((join([PLUS, digits(s[1:])], [1]) if plus else digits(s))[0])
    W = 2 + 12 + 1 + wn + 3; H = 13
    x0 = round(cx - W * dot / 2); y0 = round(cy - H * dot / 2); d = ImageDraw.Draw(im); c = TAGC[kind]
    def box(g, fill):
        k = 2 * dot
        a, b, e, f = x0 - g * dot, y0 - g * dot, x0 + (W + g) * dot - 1, y0 + (H + g) * dot - 1
        d.rectangle([a + k, b, e, f - k], fill=fill); d.rectangle([a, b + k, e - k, f], fill=fill)
        d.rectangle([a + dot, b + dot, e - dot, f - dot], fill=fill)
    if lit: box(2, mix(c, WHITE, 0.72))
    box(1, LINE); box(0, c)
    d.rectangle([x0 + 2 * dot, y0, x0 + W * dot - 1, y0 + dot - 1], fill=mix(c, WHITE, 0.38))
    ic = Image.open(ICON % kind).convert('RGBA'); ic = ic.resize((ic.width * dot, ic.height * dot), 0)
    im.paste(ic, (x0 + 2 * dot, y0 + round((H * dot - ic.height) / 2)), ic)
    num(im, s, x0 + (15 + wn / 2) * dot, y0 + H * dot / 2, WHITE, dot, True, 1)

# middle of the HP bar (x, y), where the next free tag stands (x), y of the tags
BAR = [(49, 110), (186, 110), (324, 110), (161, 238), (333, 238)]
BODY = [(55, 52), (184, 54), (312, 44), (176, 183), (336, 178)]
def bar_lit(im, i, c):
    x, y = BAR[i]; ImageDraw.Draw(im).rectangle([x - 39, y - 7, x + 39, y + 6], outline=mix(c, WHITE, 0.45), width=2)

def left(way):
    im = base.copy()
    num(im, '12', *BODY[0], WHITE, 2, True); num(im, '5', *BODY[1], COL['shock'], 2); num(im, '36', *BODY[3], COL['burn'], 2)
    if way == 1:
        for i, s, c in ((2, '+8', COL['heal']), (4, '+20', COL['armor'])):
            bar_lit(im, i, c); num(im, s, BAR[i][0], BAR[i][1] - 30, c, 2)
    else:
        tag(im, 'heal', '+8', *BODY[2], 2, False); tag(im, 'armor', '+20', *BODY[4], 2, False)
    return im

def right(way):
    im = base.copy()
    if way == 1:
        ty = lambda i: BAR[i][1] - 13
        for i, k, new, up, x in ((0, 'atk', '8', '+4', 49), (1, 'shock', '5', '+5', 238), (2, 'heal', '6', '+6', 379), (3, 'burn', '3', '+3', 192)):
            tag(im, k, new, x, ty(i), 1, True); num(im, up, x, ty(i) - 20, COL[{'atk': 'atkUp', 'shock': 'shockUp', 'heal': 'healUp', 'burn': 'burnUp'}[k]], 2)
        bar_lit(im, 4, COL['hp']); num(im, '+30', BAR[4][0], BAR[4][1] - 30, COL['hp'], 2)
    else:
        for i, k, s in ((0, 'atk', '+4'), (1, 'shock', '+5'), (2, 'heal', '+6'), (3, 'burn', '+3'), (4, 'hp', '+30')):
            tag(im, k, s, *BODY[i], 2, False)
    return im

im = Image.new('RGB', (1648, 2 * 566), (22, 22, 27)); d = ImageDraw.Draw(im)
for j, (w, l) in enumerate([(1, 'W1  บัฟขึ้นที่ป้ายค่า / แถบ HP'), (2, 'W2  บัฟเป็นป้ายเล็กลอยบนตัว')]):
    y = j * 566
    d.text((8, y + 6), l, font=F(24), fill=(255, 214, 90)); d.text((836, y + 6), 'บัฟ: ตี / ช็อต / ฮีล / ไฟ / Max HP', font=F(24), fill=WHITE)
    d.text((440, y + 6), 'ดาเมจ / ฮีล / เกราะ', font=F(24), fill=WHITE)
    im.paste(left(w).resize((820, 520), 0), (0, y + 42)); im.paste(right(w).resize((820, 520), 0), (828, y + 42))
im.save(sys.argv[1], quality=93)
