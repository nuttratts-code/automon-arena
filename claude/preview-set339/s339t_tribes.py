# set 339b - tribe column variants (list sheet, PIL only; ui-preview 3b)
# run: python s339t_tribes.py <gui327 dir> <out png>
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageOps

G = sys.argv[1]; OUT = sys.argv[2]
S = 4.5                      # tex px per UI unit (big view)
REAL = 1920 / 868 / S        # big -> 1920-shot scale
U = lambda u: int(round(u * S))
D = os.path.join(G, 'data')
F_B = os.path.join(D, 'fonts', 'Mitr-SemiBold.ttf')
F_M = os.path.join(D, 'fonts', 'Mitr-Medium.ttf')
GOLD = (236, 200, 96); GOLDL = (201, 164, 92); GREY = (190, 192, 196); DIM = (120, 124, 130)

TRIBES = [  # key, thai, count, colour
    ('wind', 'วายุ', 2, (28, 162, 153)), ('fiend', 'อสูร', 2, (216, 63, 128)),
    ('steel', 'เหล็กกล้า', 1, (116, 128, 144)), ('fire', 'เพลิงเผา', 1, (227, 68, 46)),
    ('bolt', 'สายฟ้า', 1, (189, 139, 18)), ('spirit', 'ภูติ', 1, (144, 96, 239))]
STEPS = [2, 4, 6]

def font(p, u): return ImageFont.truetype(p, U(u))
border = Image.open(os.path.join(D, 'ui_shop', 'm338_chip_border.png')).convert('RGBA')
fill = Image.open(os.path.join(D, 'ui_shop', 'm338_chip_fill.png')).convert('RGBA')

def nine(src, w, h, m=36):
    sw, sh = src.size; out = Image.new('RGBA', (w, h))
    xs = [(0, m, 0, m), (m, sw - m, m, w - m), (sw - m, sw, w - m, w)]
    ys = [(0, m, 0, m), (m, sh - m, m, h - m), (sh - m, sh, h - m, h)]
    for a, b, c, d in xs:
        for e, f, g, k in ys:
            if d - c > 0 and k - g > 0:
                out.paste(src.crop((a, e, b, f)).resize((d - c, k - g), Image.LANCZOS), (c, g))
    return out

def frame(w, h, tint=None, grey=False):
    f = nine(fill, w, h)
    if tint:
        col = Image.new('RGBA', f.size, tint + (255,))
        f = Image.composite(Image.blend(f, col, 0.35), f, f.split()[3])
    b = nine(border, w, h)
    if grey:
        b = ImageOps.grayscale(b.convert('RGB')).convert('RGBA'); b.putalpha(nine(border, w, h).split()[3])
        b = ImageEnhance.Brightness(b).enhance(0.75)
    f.alpha_composite(b); return f

def coin(key, d, on=True):
    c = Image.open(os.path.join(D, 'ui_shop', 'badge_coin_%s.png' % key)).convert('RGBA').resize((d, d), Image.LANCZOS)
    g = Image.open(os.path.join(D, 'ui_shop', 'glyph_%s.png' % key)).convert('RGBA')
    gd = int(d * 0.74); g = g.resize((gd, gd), Image.LANCZOS)
    c.alpha_composite(g, ((d - gd) // 2, (d - gd) // 2))
    if not on:
        a = c.split()[3]; c = ImageEnhance.Brightness(ImageOps.grayscale(c.convert('RGB'))).enhance(0.8).convert('RGBA'); c.putalpha(a)
    return c

def txt(dr, xy, s, f, col, anchor='lm', sh=True):
    if sh: dr.text((xy[0] + 3, xy[1] + 4), s, font=f, fill=(0, 0, 0, 170), anchor=anchor)
    dr.text(xy, s, font=f, fill=col, anchor=anchor)

def nxt(n): return next((s for s in STEPS if s > n), STEPS[-1])
def lvl(n): return sum(1 for s in STEPS if n >= s)

# ---------- variants: each returns an RGBA chip for one tribe ----------
def v_now(t):
    k, name, n, col = t; on = n >= 2; w, h = U(51), U(30)
    im = frame(w, h); dr = ImageDraw.Draw(im); d = U(21.84)
    im.alpha_composite(coin(k, d, on), (U(9), (h - d) // 2))
    txt(dr, (U(9) + d + U(5), h // 2), str(n), font(F_B, 14), GOLD if on else GREY); return im

def v_frac(t):  # A: n/next
    k, name, n, col = t; on = n >= 2; w, h = U(51), U(30)
    im = frame(w, h, grey=not on); dr = ImageDraw.Draw(im); d = U(21.84)
    im.alpha_composite(coin(k, d, on), (U(6), (h - d) // 2))
    x = U(6) + d + U(3)
    f1 = font(F_B, 13); txt(dr, (x, h // 2), str(n), f1, GOLD if on else GREY)
    x += dr.textlength(str(n), font=f1)
    txt(dr, (x, h // 2 + U(1.5)), '/%d' % nxt(n), font(F_M, 9), GOLDL if on else DIM); return im

def pips(dr, x, y, n, on, r=U(2.2), gap=U(6)):
    for i, s in enumerate(STEPS):
        cx = x + i * gap; got = n >= s
        pts = [(cx, y - r), (cx + r, y), (cx, y + r), (cx - r, y)]
        dr.polygon(pts, fill=GOLD if got else (40, 46, 52), outline=GOLDL if (got or on) else DIM)

def v_pips(t):  # B: count + 3 step diamonds
    k, name, n, col = t; on = n >= 2; w, h = U(51), U(30)
    im = frame(w, h, grey=not on); dr = ImageDraw.Draw(im); d = U(21.84)
    im.alpha_composite(coin(k, d, on), (U(6), (h - d) // 2))
    x = U(6) + d + U(5)
    txt(dr, (x + U(6), h // 2 - U(3)), str(n), font(F_B, 12), GOLD if on else GREY, anchor='mm')
    pips(dr, x, h // 2 + U(7.5), n, on); return im

def v_bar(t):  # C: segmented bar 2|4|6 under the count
    k, name, n, col = t; on = n >= 2; w, h = U(51), U(30)
    im = frame(w, h, grey=not on); dr = ImageDraw.Draw(im); d = U(21.84)
    im.alpha_composite(coin(k, d, on), (U(6), (h - d) // 2 - U(1)))
    x0 = U(6) + d + U(3); x1 = w - U(6)
    txt(dr, (x0, h // 2 - U(3)), str(n), font(F_B, 12), GOLD if on else GREY)
    txt(dr, (x1, h // 2 - U(2)), '/%d' % nxt(n), font(F_M, 8), GOLDL if on else DIM, anchor='rm')
    by = h - U(7); bw = x1 - x0; seg = bw / 6
    for i in range(6):
        a = x0 + i * seg + (U(0.6) if i in (2, 4) else 0)
        dr.rectangle([a, by, x0 + (i + 1) * seg - U(0.4), by + U(2)], fill=(col if i < n else (36, 40, 46)))
    return im

def v_name(t):  # D: wider chip, tribe name + n/next
    k, name, n, col = t; on = n >= 2; w, h = U(74), U(30)
    im = frame(w, h, grey=not on); dr = ImageDraw.Draw(im); d = U(21.84)
    im.alpha_composite(coin(k, d, on), (U(6), (h - d) // 2))
    x = U(6) + d + U(4)
    txt(dr, (x, h // 2 - U(5)), name, font(F_M, 8), (235, 230, 215) if on else DIM)
    f1 = font(F_B, 10); txt(dr, (x, h // 2 + U(6)), str(n), f1, GOLD if on else GREY)
    txt(dr, (x + dr.textlength(str(n), font=f1), h // 2 + U(7)), ' / %d' % nxt(n), font(F_M, 7.5), GOLDL if on else DIM)
    return im

def v_tint(t):  # E: active chip filled with the tribe colour, inactive dark + grey line
    k, name, n, col = t; on = n >= 2; w, h = U(51), U(30)
    im = frame(w, h, tint=col if on else None, grey=not on); dr = ImageDraw.Draw(im); d = U(21.84)
    if not on:
        im = Image.composite(ImageEnhance.Brightness(im).enhance(0.8), im, im.split()[3]); dr = ImageDraw.Draw(im)
    im.alpha_composite(coin(k, d, on), (U(6), (h - d) // 2))
    x = U(6) + d + U(3); f1 = font(F_B, 13)
    txt(dr, (x, h // 2), str(n), f1, (255, 246, 220) if on else GREY)
    txt(dr, (x + dr.textlength(str(n), font=f1), h // 2 + U(1.5)), '/%d' % nxt(n), font(F_M, 9), (235, 225, 200) if on else DIM)
    return im

def v_mini(t):  # F: no frame, coin + count badge on the coin
    k, name, n, col = t; on = n >= 2; d = U(26); im = Image.new('RGBA', (U(32), U(30)))
    im.alpha_composite(coin(k, d, on), (0, U(2)))
    dr = ImageDraw.Draw(im); r = U(6.5); cx, cy = d - U(1), d - U(2)
    dr.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(24, 28, 34), outline=GOLD if on else DIM, width=U(1))
    txt(dr, (cx, cy), str(n), font(F_B, 8.5), GOLD if on else GREY, anchor='mm', sh=False); return im

VARIANTS = [
    ('ตอนนี้', v_now, 'แบบเดิม'),
    ('A เลข/เป้า', v_frac, '2/4 · ยังไม่ติด = กรอบเทา'),
    ('B จุดขั้น', v_pips, 'เพชร 3 เม็ด = ขั้น 2·4·6'),
    ('C แถบนับ', v_bar, 'แถบ 6 ช่องสีเผ่า'),
    ('D มีชื่อเผ่า', v_name, 'ป้ายกว้างขึ้น'),
    ('E สีเผ่า', v_tint, 'ติดแล้ว = พื้นสีเผ่า'),
    ('F วงกลมเล็ก', v_mini, 'ไม่มีกรอบ · เลขบนเหรียญ'),
]

# ---------- sheet ----------
bg = Image.open(os.path.join(D, 'ui_shop', 's333', 's333_bg.png')).convert('RGBA')
GAP = U(3); TOP = U(14)
cols = []
for title, fn, note in VARIANTS:
    chips = [fn(t) for t in TRIBES]
    cw = max(c.width for c in chips) + U(10)
    ch = TOP + sum(c.height for c in chips) + GAP * 5 + U(6) + U(8)
    # equal gaps; a gold divider line between active and inactive groups
    col = bg.crop((0, 140, int(cw / S * 2.21) + 1, 140 + int(ch / S * 2.21) + 1)).resize((cw, ch), Image.LANCZOS)
    y = TOP
    for i, c in enumerate(chips):
        if i == 2:
            ImageDraw.Draw(col).line([(U(8), y + U(2)), (cw - U(8), y + U(2))], fill=GOLDL + (150,), width=max(2, U(0.5)))
            y += U(6)
        col.alpha_composite(c, (U(5), y)); y += c.height + GAP
    cols.append((title, note, col))

PAD = 60; HEAD = 120
big_w = sum(c.width for _, _, c in cols) + PAD * (len(cols) + 1) + 160
big_h = max(c.height for _, _, c in cols)
small = [c.resize((int(c.width * REAL), int(c.height * REAL)), Image.LANCZOS) for _, _, c in cols]
sh = Image.new('RGB', (big_w, HEAD + big_h + 90 + max(s.height for s in small) + 40), (22, 24, 28))
dr = ImageDraw.Draw(sh); ft = ImageFont.truetype(F_B, 44); fn_ = ImageFont.truetype(F_M, 28)
x = PAD
for (title, note, col), sm in zip(cols, small):
    dr.text((x, 20), title, font=ft, fill=(240, 236, 225)); dr.text((x, 74), note, font=fn_, fill=(170, 170, 170))
    sh.paste(col, (x, HEAD))
    dr.text((x, HEAD + big_h + 20), 'ขนาดจริง', font=fn_, fill=(150, 150, 150))
    sh.paste(sm, (x, HEAD + big_h + 60)); x += col.width + PAD
sh.save(OUT); print('saved', OUT, sh.size)
