# set 339m round 7: more frameless bench ideas from other games (owner "do them all"), spacing b, bench low, N5 button bottom-left
# N1 floor row in front of the board (Auto Chess / Underlords) · N2 painted sideline + 6 ticks (Legends of Runeterra)
# N3 card hand in a shallow arc (Hearthstone) · N4 round icon row (XCOM 2 roster / Clash Mini) · N5 bench behind a "2/6" button (FE Heroes reserve)
# N6 stat chips only, empty = short dash (Pokemon TCG Pocket)
# Usage: python -I s339m_r7.py <1708 slots5> <E4> <outdir> <1920 prep-bought> <1920 prep-late> <godot/data/units_icon>
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
ICONS = sys.argv[6]
exec(open(os.path.join(HERE, 's339m_r6.py'), encoding='utf-8').read().split('SPN = {')[0])
PITCH = 176
fth = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 30)

def alpha_mul(img, f):
    a = np.array(img); a[..., 3] = (a[..., 3] * f).astype('uint8'); return Image.fromarray(a)

def shade_poly(im, pts, amount, blur=2):
    """brighten (amount>0) or darken (amount<0) the floor inside a polygon, soft edge (shading, no drawn line)"""
    m = Image.new('L', (LW, LH), 0); ImageDraw.Draw(m).polygon(pts, fill=255)
    m = m.filter(ImageFilter.GaussianBlur(blur))
    col = (255, 248, 225) if amount > 0 else (0, 0, 0)
    lay = Image.new('RGBA', (LW, LH), col + (0,)); lay.putalpha(m.point(lambda v: int(v * abs(amount))))
    im.alpha_composite(lay)

def unit_shadow(im, cx, foot, w):
    lay, pad = ellipse_layer(round(w), round(w * 0.22), 120, 6)
    im.alpha_composite(lay, (round(cx - w / 2 - pad), round(foot - w * 0.13 - pad)))

def n1():
    im = FLOOR.copy(); p, cxs, chip_top, foot = layout(PITCH)
    y0, y1 = foot - 150, LH - 6
    for cx in cxs:
        wt, wb = p * 0.86, p * 0.94
        pts = [(cx - wt / 2, y0), (cx + wt / 2, y0), (cx + wb / 2, y1), (cx - wb / 2, y1)]
        shade_poly(im, pts, -0.30, 3)
        ins = [(cx - wt / 2 + 8, y0 + 7), (cx + wt / 2 - 8, y0 + 7), (cx + wb / 2 - 9, y1 - 6), (cx - wb / 2 + 9, y1 - 6)]
        shade_poly(im, ins, 0.16, 4)
    for i, cx in enumerate(cxs):
        if i < 2: unit_shadow(im, cx, foot, p * 0.6)
    put_units(im, cxs, chip_top, lambda im, i, cx: im.alpha_composite(alpha_mul(PLUS, 0.6), (round(cx - PLUS.width / 2), round(foot - 60 * k - PLUS.height / 2))))
    return im.convert('RGB')

def n2():
    im = FLOOR.copy(); p, cxs, chip_top, foot = layout(PITCH)
    yl = foot - 172
    x0, x1 = cxs[0] - p * 0.6, cxs[-1] + p * 0.6
    w = round(x1 - x0); band = np.zeros((14, w))
    xx = np.arange(w) / w; fade = np.clip(np.minimum(xx, 1 - xx) / 0.12, 0, 1)
    band[5:9] = 120 * fade
    L = Image.fromarray(band.astype('uint8')).filter(ImageFilter.GaussianBlur(1.2))
    lay = Image.new('RGBA', (w, 14), (250, 240, 205, 0)); lay.putalpha(L); im.alpha_composite(lay, (round(x0), round(yl - 7)))
    for cx in cxs:
        t = Image.new('L', (12, 30), 0); ImageDraw.Draw(t).rectangle((4, 0, 7, 22), fill=110)
        t = t.filter(ImageFilter.GaussianBlur(1)); tl = Image.new('RGBA', t.size, (250, 240, 205, 0)); tl.putalpha(t)
        im.alpha_composite(tl, (round(cx - 6), round(yl + 4)))
    for i, cx in enumerate(cxs):
        if i < 2: unit_shadow(im, cx, foot, p * 0.6)
    put_units(im, cxs, chip_top, lambda im, i, cx: im.alpha_composite(alpha_mul(PLUS, 0.5), (round(cx - PLUS.width / 2), round(foot - 60 * k - PLUS.height / 2))))
    return im.convert('RGB')

CARDS = [orig.crop((558, 42, 756, 212)), orig.crop((763, 42, 961, 212))]
def n3():
    im = FLOOR.copy(); bottom_band(im, 150)
    p, cxs, chip_top, foot = layout(PITCH)
    f = 0.78 * k
    cards = [sc(c.convert('RGBA'), f) for c in CARDS]
    cw, ch = cards[0].size
    pitch = cw + 10
    for i in range(6):
        cx = LW / 2 + (i - 2.5) * pitch
        arc = 7 * (i - 2.5) ** 2
        y = LH - ch - 14 - 44 + arc - (22 if i == 0 else 0)      # card 1 = picked, raised
        x = round(cx - cw / 2)
        if i < 2:
            sh, pad = ellipse_layer(cw, 26, 110, 8)
            im.alpha_composite(sh, (x - pad, round(y + ch - 14 - pad)))
            im.alpha_composite(cards[i], (x, round(y)))
        else:
            im.alpha_composite(cut_rect(cw, ch, 14, 110), (x, round(y)))
            im.alpha_composite(alpha_mul(PLUS, 0.7), (round(cx - PLUS.width / 2), round(y + ch / 2 - PLUS.height / 2)))
    return im.convert('RGB')

def n4():
    im = FLOOR.copy(); bottom_band(im, 150)
    D = 112; gap = 18; pitch = D + gap
    cy = LH - 22 - D / 2
    for i in range(6):
        cx = LW / 2 + (i - 2.5) * pitch
        disc, pad = ellipse_layer(D, D, 170 if i < 2 else 105, 1.2, col=(6, 10, 14))
        im.alpha_composite(disc, (round(cx - D / 2 - pad), round(cy - D / 2 - pad)))
        if i < 2:
            ic = Image.open(os.path.join(ICONS, ('WY-2', 'PL-1')[i] + '.png')).convert('RGBA')
            s = max(1, round(D * 0.78 / ic.width)); ic = ic.resize((ic.width * s, ic.height * s), Image.NEAREST)
            im.alpha_composite(ic, (round(cx - ic.width / 2), round(cy - ic.height / 2 - 4)))
            chp = sc(chips[i], k * 0.8); im.alpha_composite(chp, (round(cx - chp.width / 2), round(cy + D / 2 - chp.height + 6)))
            im.alpha_composite(ST[i], (round(cx + D / 2 - ST[i].width - 2), round(cy - D / 2 + 2)))
        else:
            im.alpha_composite(alpha_mul(PLUS, 0.7), (round(cx - PLUS.width / 2), round(cy - PLUS.height / 2)))
    return im.convert('RGB')

def button(im, open_):
    w, h = 250, 84; x, y = 30, LH - h - 24
    im.alpha_composite(cut_rect(w, h, 14, 215 if not open_ else 235), (x, y))
    if open_:
        m = Image.new('L', (w + 8, h + 8), 0)
        ImageDraw.Draw(m).polygon([(18, 0), (w + 7, 0), (w + 7, h + 7 - 18), (w + 7 - 18, h + 7), (0, h + 7), (0, 18)], fill=150)
        g = Image.new('RGBA', m.size, (110, 220, 235, 0)); g.putalpha(m.filter(ImageFilter.GaussianBlur(5))); im.alpha_composite(g, (x - 4, y - 4))
        im.alpha_composite(cut_rect(w, h, 14, 235), (x, y))
    d = ImageDraw.Draw(im)
    d.text((x + w / 2, y + h / 2), 'ม้านั่ง  2/6', font=fth, fill=(240, 236, 220), anchor='mm', stroke_width=2, stroke_fill=(6, 8, 10))

def n5(open_):
    if open_:
        im = Image.fromarray(np.array(render('I1', 'a', PITCH))).convert('RGBA')
    else:
        im = FLOOR.copy(); bottom_band(im, 110)
    button(im, open_)
    return im.convert('RGB')

def n6():
    im = FLOOR.copy(); bottom_band(im, 120)
    p, cxs, chip_top, foot = layout(PITCH)
    for i, cx in enumerate(cxs):
        if i < 2: unit_shadow(im, cx, foot, p * 0.6)
    def dash(im, i, cx):
        t = Image.new('L', (90, 16), 0); ImageDraw.Draw(t).rounded_rectangle((8, 4, 82, 11), 3, fill=150)
        tl = Image.new('RGBA', t.size, (236, 238, 240, 0)); tl.putalpha(t.filter(ImageFilter.GaussianBlur(1)))
        im.alpha_composite(tl, (round(cx - 45), round(chip_top + CH[0].height / 2 - 8)))
    put_units(im, cxs, chip_top, dash)
    return im.convert('RGB')

R7 = [('N1 แถวพื้นต่อจากบอร์ด (แนว Auto Chess / Underlords): ช่องพื้นเข้มขอบนุ่ม ตัวมีเงาแบบบนบอร์ด', n1()),
      ('N2 เส้นขอบสนาม (แนว Legends of Runeterra): เส้นจางพาดพื้น + ขีด 6 จุด', n2()),
      ('N3 การ์ดในมือ (แนว Hearthstone): การ์ดเล็กแบบร้าน เรียงโค้งตื้น ใบที่เลือกยกขึ้น', n3()),
      ('N4 ไอคอนกลมแถวเตี้ย (แนว XCOM 2 / Clash Mini): ไอคอนจาก hub + ชิปค่าพลัง', n4()),
      ('N5 ปุ่ม "ม้านั่ง 2/6" ล่างซ้าย (แนว Fire Emblem Heroes) · ปิดอยู่', n5(False)),
      ('N5 ปุ่ม "ม้านั่ง 2/6" · กดเปิด = แถวแบบ I1a', n5(True)),
      ('N6 ชิปค่าพลังอย่างเดียว (แนว Pokémon TCG Pocket): ช่องว่าง = ขีดสั้นจาง', n6())]
tags = ['N1', 'N2', 'N3', 'N4', 'N5closed', 'N5open', 'N6']
for t, (n, im) in zip(tags, R7):
    im.save(f'{OUT}/s339m-R7-{t}-full.png')
sheet(R7[:4], 'set 339m รอบ 7 · ไอเดียจากเกมอื่น N1–N4 · ระยะ b · ซ่อนกล่องรอบ + ปุ่มเริ่มสู้', f'{OUT}/s339m-R7-sheet1.png')
sheet(R7[4:], 'set 339m รอบ 7 · ไอเดียจากเกมอื่น N5–N6', f'{OUT}/s339m-R7-sheet2.png')
print('r7 ok')
