# set 339b r2 - tribe tracker rows (owner ref: emblem + count box + name + steps, flush left)
# owner picks: E1 cut-corner emblem (TL+BR) · F2 tier colour bronze/silver/gold · G1 dark see-through row, no gold frame · H1 Thai names
# glyph = shop card glyph (glyphol_<tribe>.png). Old coin badges dropped.
# run: python s339t_tribes2.py <gui327 dir> <full shot png> <out dir>
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageOps

G, SHOT, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
D = os.path.join(G, 'data')
SS = 4.5                    # bake px per unit
PX = 1920 / 868             # shot px per unit
U = lambda u: int(round(u * SS))
F_B = os.path.join(D, 'fonts', 'Mitr-SemiBold.ttf'); F_M = os.path.join(D, 'fonts', 'Mitr-Medium.ttf')
STEPS = [2, 4, 6]
COMPACT = False
TIER = {1: ((214, 150, 96), (122, 70, 38)), 2: ((222, 230, 238), (120, 132, 148)), 3: ((255, 222, 120), (168, 116, 30))}
OFF = ((62, 68, 76), (34, 38, 44))
# r11 (owner: show every tier on the full screen): wind 6 gold · fiend 4 silver · steel 2 bronze · rest off (mock counts)
TRIBES = [('wind', 'วายุ', 6), ('fiend', 'อสูร', 4), ('steel', 'เหล็กกล้า', 2),
          ('fire', 'เพลิงเผา', 1), ('bolt', 'สายฟ้า', 1), ('spirit', 'ภูติ', 1)]

# sizes (units) - every value written once, rows share them
# r7 (owner L1 L3 L4): row height = emblem; one gap G everywhere (between emblems, strip pad, strip to the neighbours)
# strip spans the free height between the level tag bottom (shot y 283) and the round box top (y 940)
EMB, CUT, BOX, DIV = 20, 4.5, 11, 4
ROW_H = EMB
Y_TAG, Y_ROUND = 283, 940
# r8 (owner: size as r6, fix only the spacing): strip only as long as its content, top at the r6 spot (shot y 300);
# one gap G = 7 units (the r6 emblem-to-emblem gap) between emblems, around the divider and as the strip's top/bottom pad
ROW_GAP = 7
ROW_W = 86; PAD_L = 3

def nine(src, w, h, m):
    sw, sh = src.size; out = Image.new('RGBA', (w, h))
    xs = [(0, m, 0, m), (m, sw - m, m, w - m), (sw - m, sw, w - m, w)]
    ys = [(0, m, 0, m), (m, sh - m, m, h - m), (sh - m, sh, h - m, h)]
    for a, b, c, d in xs:
        for e, f, g, k in ys:
            if d - c > 0 and k - g > 0:
                out.paste(src.crop((a, e, b, f)).resize((d - c, k - g), Image.LANCZOS), (c, g))
    return out

def cutpoly(w, h, c, inset=0):
    i = inset
    return [(c + i * 0.414, i), (w - i, i), (w - i, h - c - i * 0.414), (w - c - i * 0.414, h - i), (i, h - i), (i, c + i * 0.414)]

def font(p, u): return ImageFont.truetype(p, U(u))

def emblem(key, lvl):
    k = 4; w = U(EMB) * k; c = U(CUT) * k
    top, bot = TIER[lvl] if lvl else OFF
    im = Image.new('RGBA', (w, w)); dr = ImageDraw.Draw(im)
    dr.polygon(cutpoly(w, w, c), fill=(12, 12, 14, 255))                     # outer dark line
    grad = Image.new('RGBA', (w, w))
    for y in range(w):
        t = y / w; col = tuple(int(top[j] * (1 - t) + bot[j] * t) for j in range(3))
        ImageDraw.Draw(grad).line([(0, y), (w, y)], fill=col + (255,))
    m = Image.new('L', (w, w)); ImageDraw.Draw(m).polygon(cutpoly(w, w, c, inset=U(1.1) * k), fill=255)
    im.paste(grad, (0, 0), m)
    # r4: ONE diagonal like the Reroll button: upper-left part lit, brightening toward a single sharp "/" edge, dark after it
    sh = Image.new('L', (w, w)); px = sh.load(); EDGE = 1.0 * w
    for yy in range(w):
        for xx in range(w):
            d = xx + yy
            if d < EDGE: px[xx, yy] = int(20 + 95 * (d / EDGE) ** 2)
    sh = Image.composite(sh, Image.new('L', (w, w)), m)
    if not lvl: sh = sh.point(lambda v: int(v * 0.4))
    im.paste(Image.new('RGBA', (w, w), (255, 255, 255, 255)), (0, 0), sh)
    hl =Image.new('L', (w, w)); ImageDraw.Draw(hl).polygon(cutpoly(w, w, c, inset=U(1.1) * k), outline=255, width=max(1, int(U(0.45) * k)))
    lite = tuple(min(255, int(v * 1.15 + 25)) for v in top)
    im.paste(Image.new('RGBA', (w, w), lite + (200,)), (0, 0), hl)
    g = Image.open(os.path.join(D, 'ui_shop', 'glyphol_%s.png' % key)).convert('RGBA')
    gd = int(w * 0.70); g = g.resize((gd, gd), Image.LANCZOS)
    if False:   # r13 (owner B1): every tier keeps the original white glyph (off was greyed x0.62)
        a = g.split()[3]; g = ImageEnhance.Brightness(ImageOps.grayscale(g.convert('RGB'))).enhance(0.62).convert('RGBA'); g.putalpha(a)
    im.alpha_composite(g, ((w - gd) // 2, (w - gd) // 2))
    return im.resize((U(EMB), U(EMB)), Image.LANCZOS)

def row(key, name, n):
    lvl = sum(1 for s in STEPS if n >= s); on = lvl > 0
    if COMPACT:
        im = Image.new('RGBA', (U(PAD_L + EMB + 1), U(ROW_H)))
        im.alpha_composite(emblem(key, lvl), (U(PAD_L), (U(ROW_H) - U(EMB)) // 2)); return im
    w, h = U(ROW_W), U(ROW_H); k = 3
    im = Image.new('RGBA', (w * k, h * k)); dr = ImageDraw.Draw(im)
    x0 = U(PAD_L + EMB / 2) * k   # r9: plate starts behind the emblem centre, never in front of (left of) the emblem
    dr.polygon([(x0, 0)] + cutpoly(w * k, h * k, U(4) * k)[1:4] + [(x0, h * k)], fill=(10, 12, 16, 105 if on else 75))   # BR cut only · r12 (owner A2): more see-through (was 150/110)
    im = im.resize((w, h), Image.LANCZOS); dr = ImageDraw.Draw(im)
    ey = (h - U(EMB)) // 2
    im.alpha_composite(emblem(key, lvl), (U(PAD_L), ey))
    x = U(PAD_L + EMB + 2.5)
    if on:   # count box (white number on dark square), same height centre as the emblem
        b = U(BOX); by = (h - b) // 2
        dr.rectangle([x, by, x + b, by + b], fill=(20, 22, 26, 235), outline=(90, 96, 104, 255), width=max(1, U(0.35)))
        dr.text((x + b / 2, by + b / 2), str(n), font=font(F_B, 8.5), fill=(250, 248, 240), anchor='mm')
        x += b + U(3)
    fn = font(F_M, 7.4); fs = font(F_M, 6.2)
    dr.text((x, h / 2 - U(0.6)), name, font=fn, fill=(238, 234, 222) if on else (150, 154, 160), anchor='ls')
    # steps line: current/next step bright, others dim (ref: "2 / 4 / 6", inactive "1 / 2")
    sx, sy = x, h / 2 + U(1.2)
    if on:
        parts = []
        for i, s in enumerate(STEPS):
            parts.append((str(s), (250, 248, 240) if s == STEPS[lvl - 1] else (128, 132, 138)))
            if i < 2: parts.append((' / ', (96, 100, 106)))
    else:
        parts = [('%d / %d' % (n, STEPS[0]), (150, 154, 160))]
    for s, c in parts:
        dr.text((sx, sy), s, font=fs, fill=c, anchor='lt'); sx += dr.textlength(s, font=fs)
    return im

# r12 (owner A1): rows only as wide as the widest content (name / steps line) + 3-unit pad + the 4-unit BR cut; one width for all rows
def _content_end(name, n):
    lvl = sum(1 for s in STEPS if n >= s); x = U(PAD_L + EMB + 2.5) + ((U(BOX) + U(3)) if lvl else 0)
    d = ImageDraw.Draw(Image.new('RGBA', (1, 1)))
    st = ' / '.join(str(v) for v in STEPS) if lvl else '%d / %d' % (n, STEPS[0])
    return x + max(d.textlength(name, font=font(F_M, 7.4)), d.textlength(st, font=font(F_M, 6.2)))
ROW_W = int(-(-max(_content_end(nm, n) for _, nm, n in TRIBES) / SS // 1)) + 3 + 4
print('ROW_W', ROW_W)

def divider(w):
    h = U(DIV); im = Image.new('RGBA', (w, h)); dr = ImageDraw.Draw(im)
    # r9: diamond removed; line only, kept inside the base strip (x 0 .. strip inner edge), both states
    cy = h // 2
    # r10: same as the shop gutter line Gut (gold 0.788,0.643,0.361 · alpha 0.5 · width 1 unit); 3-unit inset from the screen edge and the strip edge
    dr.line([(U(3), cy), (U(PAD_L + EMB / 2) - U(3), cy)], fill=(201, 164, 92, 128), width=U(1))
    return im

def build(tag):
    global COMPACT
    COMPACT = tag == 'closed'
    # ---- column (bake size) ----
    rows = [row(*t) for t in TRIBES]
    act = [r for r, t in zip(rows, TRIBES) if t[2] >= STEPS[0]]; off = [r for r, t in zip(rows, TRIBES) if t[2] < STEPS[0]]
    parts = act + [divider(U(ROW_W))] + off
    colh = sum(p.height for p in parts) + U(ROW_GAP) * (len(parts) - 1)
    col = Image.new('RGBA', (U(ROW_W), colh)); y = 0
    for p in parts:
        col.alpha_composite(p, (0, y)); y += p.height + U(ROW_GAP)

    # ---- in place: old chips covered with the clean arena bg, column flush to x=0 at the old chip top ----
    shot = Image.open(SHOT).convert('RGBA')
    bg = Image.open(os.path.join(D, 'ui_shop', 's333', 's333_bg.png')).convert('RGBA').resize(shot.size)
    OLD = (0, 290, 160, 935)                      # old chip column area in the 1920 shot
    shot.paste(bg.crop(OLD), OLD[:2])
    # r5 base strip (owner I2): dark strip flush left, right edge through the emblem centres, thin gold edge line
    SW = int((PAD_L + EMB / 2) * PX); SY0 = 300; SY1 = int(SY0 + (colh / SS + 2 * ROW_GAP) * PX)
    # r6: same border + fill as the shop level tag (plate_d1_odds_*, margin 29 px, corner_scale 0.22069 = 0.99 at 4.5 px/unit)
    # left side pushed off-screen (TL cut hidden, flush left); BR cut kept = 'cut the bottom corner'
    bw, bh = U(PAD_L + EMB / 2) + 29, int((SY1 - SY0) / PX * SS)
    ob = Image.open(os.path.join(D, 'ui_shop', 'plate_d1_odds_fill.png')).convert('RGBA')
    pl = nine(ob, bw, bh, 29); pl.alpha_composite(nine(Image.open(os.path.join(D, 'ui_shop', 'plate_d1_odds_border.png')).convert('RGBA'), bw, bh, 29))
    pl = pl.crop((29, 0, bw, bh))
    strip = pl.resize((SW, SY1 - SY0), Image.LANCZOS)
    shot.alpha_composite(strip, (0, SY0))
    TOP = int(SY0 + ROW_GAP * PX)                                     # old first chip top (shot px)
    small = col.resize((int(col.width * PX / SS), int(col.height * PX / SS)), Image.LANCZOS)
    shot.alpha_composite(small, (0, TOP))
    os.makedirs(OUT, exist_ok=True)
    shot.convert('RGB').save(os.path.join(OUT, 's339t-tribes-r13-%s-full.png' % tag))
    z = shot.crop((0, 260, 480, 260 + 560)); z = z.resize((z.width * 2, z.height * 2), Image.LANCZOS)
    z.convert('RGB').save(os.path.join(OUT, 's339t-tribes-r13-%s-zoom.png' % tag))


for t in ('closed', 'open'): build(t)
COMPACT = False

# ---- emblem list: every tribe × off / bronze / silver / gold ----
cell = U(EMB) + U(6); lab = 150
sheet = Image.new('RGB', (lab + cell * 4 + 40, 90 + cell * 6 + 20), (22, 24, 28)); dr = ImageDraw.Draw(sheet)
ft = ImageFont.truetype(F_M, 30)
for i, h in enumerate(['ยังไม่ติด', 'ขั้น 1', 'ขั้น 2', 'ขั้น 3']):
    dr.text((lab + i * cell + cell // 2, 50), h, font=ft, fill=(200, 200, 200), anchor='mm')
for r, (k, name, _) in enumerate(TRIBES):
    dr.text((20, 90 + r * cell + cell // 2), name, font=ft, fill=(220, 220, 220), anchor='lm')
    for lv in range(4):
        sheet.paste(emblem(k, lv), (lab + lv * cell + U(3), 90 + r * cell + U(3)), emblem(k, lv))
sheet.save(os.path.join(OUT, 's339t-tribes-r13-emblems.png'))
print('ok')

# ---- set 339c bake (owner OK r13): pieces for the real shop code, drawn size at SS = 4.5 px/unit ----
BAKE = os.environ.get('BAKE')
if BAKE:
    import json
    os.makedirs(BAKE, exist_ok=True)
    for k, _, _ in TRIBES:
        for lv in range(4):
            emblem(k, lv).save(os.path.join(BAKE, 'tribe_emb_%s_%d.png' % (k, lv)))
    x0u = PAD_L + EMB / 2
    for tag, a in (('on', 105), ('off', 75)):     # row plate only (no emblem/text): starts behind the emblem centre, BR cut 4
        w, h, k = U(ROW_W - x0u), U(ROW_H), 3
        im = Image.new('RGBA', (w * k, h * k))
        ImageDraw.Draw(im).polygon([(0, 0)] + cutpoly(w * k, h * k, U(4) * k)[1:4] + [(0, h * k)], fill=(10, 12, 16, a))
        im.resize((w, h), Image.LANCZOS).save(os.path.join(BAKE, 'tribe_row_%s.png' % tag))
    b = U(BOX); im = Image.new('RGBA', (b + 1, b + 1)); dr = ImageDraw.Draw(im)
    dr.rectangle([0, 0, b, b], fill=(20, 22, 26, 235), outline=(90, 96, 104, 255), width=max(1, U(0.35)))
    im.save(os.path.join(BAKE, 'tribe_count_box.png'))
    divider(U(PAD_L + EMB / 2)).save(os.path.join(BAKE, 'tribe_divider.png'))
    json.dump({'px_per_unit': SS, 'emblem': EMB, 'emblem_cut': CUT, 'row_h': ROW_H, 'row_w': ROW_W, 'row_plate_x': x0u,
               'pad_l': PAD_L, 'gap': ROW_GAP, 'divider_h': DIV, 'count_box': BOX, 'text_x': PAD_L + EMB + 2.5, 'after_box': 3,
               'name_font': ['Mitr-Medium', 7.4], 'steps_font': ['Mitr-Medium', 6.2], 'count_font': ['Mitr-SemiBold', 8.5],
               'name_col_on': [238, 234, 222], 'name_col_off': [150, 154, 160], 'step_now': [250, 248, 240], 'step_dim': [128, 132, 138], 'step_sep': [96, 100, 106],
               'strip': {'width': x0u, 'top_shot_y': 300, 'pictures': 'data/ui_shop/plate_d1_odds_{fill,border}.png', 'margin_px': 29,
                         'corner_scale': 0.22069, 'left_side': 'off-screen (TL cut hidden), BR cut kept', 'pad': ROW_GAP},
               'closed': 'emblems only, no plate/text', 'open': 'tap toggles; emblems stay put', 'hide_zero': True},
              open(os.path.join(BAKE, 'spec.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('baked', len(os.listdir(BAKE)))
