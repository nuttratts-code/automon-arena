# set 339m round 6: bench WITHOUT frames (owner after 5b: "cramped, remove the frame") — 4 ideas x variants, full screen
# on the real prep-late shot (1920x1061), round box + Fight hidden, 6 slots, bench low at the bottom (owner B1).
# I1 floor pads · I2 dark see-through squares (2 cut corners) · I3 stone ledge (mock: floor stone, real = new painted piece) · I4 units only + faint mark
# spacing (1708 units): a pitch 206 (shop card) · b pitch 176 (B) · c pitch 156 (tight)
# Usage: python -I s339m_r6.py <1708 shot> <E4 shot> <outdir> <1920 prep-bought> <1920 prep-late>
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
LATE = sys.argv[5]
exec(open(os.path.join(HERE, 's339m_r5.py'), encoding='utf-8').read().split('rows = []')[0])

L0 = Image.open(LATE).convert('RGB'); LW, LH = L0.size; k = LH / H
fsm = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
fbig = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 34)

def clean_floor():
    """mock only: hide round box, Fight and the old bench with floor stone from the right side (scaled up a bit for perspective)"""
    L = L0.copy()
    def hide(box):
        x0, y0, x1, y1 = box; h = y1 - y0
        L.paste(L.crop((x0, y0 - h, x1, y0)).transpose(Image.FLIP_TOP_BOTTOM), (x0, y0))
    hide((0, 930, 560, LH)); hide((1500, 880, LW, LH))
    patch = L0.crop((1300, 600, 1900, 800)).resize((720, 240), Image.LANCZOS)
    patch = L0.crop((1300, 560, 1900, 800)).resize((720, 288), Image.LANCZOS)
    for x0 in (550, 1000):
        m = Image.new('L', patch.size, 255); mp = np.array(m).astype(float)
        e = np.minimum(np.arange(patch.width), patch.width - 1 - np.arange(patch.width))
        mp *= np.clip(e / 40, 0, 1)[None, :]
        ey = np.arange(patch.height); mp *= np.clip(ey / 30, 0, 1)[:, None]
        L.paste(patch, (x0, 800), Image.fromarray(mp.astype('uint8')))
    return L.convert('RGBA')
FLOOR = clean_floor()

def sc(img, f=k):
    return img.resize((round(img.width * f), round(img.height * f)), Image.LANCZOS)
SP = [sc(units[i][0]) for i in range(2)]
ST = [sc(units[i][1]) for i in range(2)]
CH = [sc(chips[i]) for i in range(2)]
PLUS = sc(plus_img)

def layout(pitch):
    p = pitch * k
    cxs = [LW / 2 + (i - 2.5) * p for i in range(6)]
    chip_bot = LH - 18
    chip_top = chip_bot - CH[0].height
    foot = chip_top + 9 * k
    return p, cxs, chip_top, foot

def bottom_band(im, strength=150, h=250):
    """E4-like soft dark fade at the bottom edge, wide in the middle (no line)"""
    yy = np.arange(h) / h
    xx = np.abs(np.arange(LW) - LW / 2) / (LW / 2)
    a = strength * (yy[:, None] ** 1.6) * np.clip(1 - xx[None, :] ** 4, 0, 1)
    lay = Image.new('RGBA', (LW, h), (8, 12, 16, 0)); lay.putalpha(Image.fromarray(a.astype('uint8')).filter(ImageFilter.GaussianBlur(8)))
    im.alpha_composite(lay, (0, LH - h))

def ellipse_layer(w, h, fill_a, blur, ring_a=0, ring_w=3, col=(0, 0, 0), ring_col=(235, 240, 230)):
    pad = 30; S = 4
    big = Image.new('L', ((w + 2 * pad) * S, (h + 2 * pad) * S), 0)
    d = ImageDraw.Draw(big)
    d.ellipse((pad * S, pad * S, (pad + w) * S, (pad + h) * S), fill=fill_a)
    a = big.resize((w + 2 * pad, h + 2 * pad), Image.LANCZOS).filter(ImageFilter.GaussianBlur(blur))
    lay = Image.new('RGBA', a.size, col + (0,)); lay.putalpha(a)
    if ring_a:
        rb = Image.new('L', big.size, 0); d = ImageDraw.Draw(rb)
        d.ellipse((pad * S, pad * S, (pad + w) * S, (pad + h) * S), outline=ring_a, width=ring_w * S)
        ra = rb.resize(a.size, Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.8))
        r = Image.new('RGBA', a.size, ring_col + (0,)); r.putalpha(ra)
        lay.alpha_composite(r)
    return lay, pad

def cut_rect(w, h, cut, alpha, grad=False):
    m = Image.new('L', (w, h), 0)
    ImageDraw.Draw(m).polygon([(cut, 0), (w - 1, 0), (w - 1, h - 1 - cut), (w - 1 - cut, h - 1), (0, h - 1), (0, cut)], fill=255)
    a = np.array(m).astype(float) / 255 * alpha
    if grad:
        a *= np.linspace(0.55, 1.15, h)[:, None]
    lay = Image.new('RGBA', (w, h), (6, 10, 14, 0)); lay.putalpha(Image.fromarray(np.clip(a, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(1.2)))
    return lay

def stone_piece(w, h, face=0, tiles=False):
    R = L0.crop((1290, 520, 1880, 800)); Rm = R.transpose(Image.FLIP_LEFT_RIGHT)
    T = Image.new('RGB', (w, h)); x = 0; j = 0
    while x < w:
        T.paste((R, Rm)[j % 2].crop((0, 0, min(R.width, w - x), h)), (x, 0)); x += R.width; j += 1
    st = np.array(T).astype(float)
    if tiles:
        st *= 0.70
    else:
        g = np.linspace(0.82, 0.52, h)[:, None, None]; st *= g
    if face:
        st[-face:] *= 0.55          # darker front face, lighter top (shading, no line)
        st[:6] *= np.linspace(1.25, 1.0, 6)[:, None, None]
    piece = Image.fromarray(np.clip(st, 0, 255).astype('uint8')).convert('RGBA')
    cut = 18
    m = Image.new('L', (w, h), 0)
    ImageDraw.Draw(m).polygon([(cut, 0), (w - 1, 0), (w - 1, h - 1 - cut), (w - 1 - cut, h - 1), (0, h - 1), (0, cut)], fill=255)
    piece.putalpha(m.filter(ImageFilter.GaussianBlur(1)))
    sh = Image.new('L', (w + 60, h + 60), 0); sh.paste(m.point(lambda v: int(v * 0.55)), (30, 40))
    shl = Image.new('RGBA', sh.size, (0, 0, 0, 0)); shl.putalpha(sh.filter(ImageFilter.GaussianBlur(12)))
    return piece, shl

def put_units(im, cxs, chip_top, empty_mark):
    for i, cx in enumerate(cxs):
        if i < 2:
            sp, st, ch = SP[i], ST[i], CH[i]
            foot = chip_top + 9 * k
            im.alpha_composite(sp, (round(cx - sp.width / 2), round(foot - sp.height)))
            im.alpha_composite(ch, (round(cx - ch.width / 2), round(chip_top)))
            im.alpha_composite(st, (round(cx + sp.width / 2 - st.width), round(foot - sp.height - 4)))
        elif empty_mark:
            empty_mark(im, i, cx)

pitch_now = [176]
def render(idea, var, pitch):
    pitch_now[0] = pitch
    p, cxs, chip_top, foot = layout(pitch)
    im = FLOOR.copy()
    sw = round(p - 10 * k)        # slot box width (I2/I3)
    shh = round(176 * k)          # slot box height
    top = round(LH - 14 - shh)
    mark = None
    def plus_mark(alpha):
        def f(im, i, cx):
            pl = PLUS.copy(); a = np.array(pl); a[..., 3] = (a[..., 3] * alpha).astype('uint8'); pl = Image.fromarray(a)
            im.alpha_composite(pl, (round(cx - pl.width / 2), round(foot - 60 * k - pl.height / 2)))
        return f
    if idea == 'I1':
        bottom_band(im, 140)
        ow, oh = round(p * 0.86), round(p * 0.22)
        for i, cx in enumerate(cxs):
            if var == 'a':   lay, pad = ellipse_layer(ow, oh, 120, 6, ring_a=110, ring_w=2)
            elif var == 'b': lay, pad = ellipse_layer(ow, oh, 160, 9)
            else:            lay, pad = ellipse_layer(ow, oh, 70, 5, ring_a=170, ring_w=3, ring_col=(120, 225, 235))
            im.alpha_composite(lay, (round(cx - ow / 2 - pad), round(foot - oh * 0.75 - pad)))
        def mark(im, i, cx):
            pl = PLUS.copy(); a = np.array(pl); a[..., 3] = (a[..., 3] * 0.6).astype('uint8'); pl = Image.fromarray(a)
            im.alpha_composite(pl, (round(cx - pl.width / 2), round(foot - oh * 0.25 - pl.height / 2)))
    elif idea == 'I2':
        bottom_band(im, 120)
        alpha, grad = {'a': (95, False), 'b': (140, False), 'c': (130, True)}[var]
        for cx in cxs:
            im.alpha_composite(cut_rect(sw, shh, 16, alpha, grad), (round(cx - sw / 2), top))
        mark = plus_mark(0.8)
    elif idea == 'I3':
        if var == 'a':
            w = round(6 * p + 30 * k); h = shh + 22
            piece, shl = stone_piece(w, h, face=0)
            x0 = round(LW / 2 - w / 2); im.alpha_composite(shl, (x0 - 30, top - 22 - 30)); im.alpha_composite(piece, (x0, top - 22))
        elif var == 'b':
            for cx in cxs:
                piece, shl = stone_piece(sw, shh, tiles=True)
                im.alpha_composite(shl, (round(cx - sw / 2) - 30, top - 30)); im.alpha_composite(piece, (round(cx - sw / 2), top))
        else:
            w = round(6 * p + 30 * k); h = shh + 40
            piece, shl = stone_piece(w, h, face=34)
            x0 = round(LW / 2 - w / 2); im.alpha_composite(shl, (x0 - 30, LH - h - 30 + 10)); im.alpha_composite(piece, (x0, LH - h + 10))
        mark = plus_mark(0.8)
    elif idea == 'I4':
        bottom_band(im, 150)
        if var == 'a':
            mark = plus_mark(0.45)
        elif var == 'b':
            def mark(im, i, cx):
                lay, pad = ellipse_layer(round(p * 0.30), round(p * 0.08), 140, 3)
                im.alpha_composite(lay, (round(cx - p * 0.15 - pad), round(foot - p * 0.05 - pad)))
        else:
            def mark(im, i, cx):
                t = Image.new('RGBA', (80, 80), (0, 0, 0, 0)); d = ImageDraw.Draw(t)
                d.text((40, 40), str(i + 1), font=fbig, fill=(236, 238, 240, 150), anchor='mm', stroke_width=2, stroke_fill=(6, 8, 10, 150))
                im.alpha_composite(t, (round(cx - 40), round(foot - 60 * k - 40)))
    put_units(im, cxs, chip_top, mark)
    return im.convert('RGB')

NAMES = {
 ('I1', 'a'): 'I1a แท่นพื้น: เงาวงรีจาง + วงสว่างบาง', ('I1', 'b'): 'I1b แท่นพื้น: เงาวงรีอย่างเดียว (เข้มกว่า)', ('I1', 'c'): 'I1c แท่นพื้น: วงฟ้าแบบวงบนบอร์ดตอนสู้',
 ('I2', 'a'): 'I2a ช่องมืดโปร่ง 37%', ('I2', 'b'): 'I2b ช่องมืดโปร่ง 55%', ('I2', 'c'): 'I2c ช่องมืดไล่เข้มลงล่าง',
 ('I3', 'a'): 'I3a แผ่นหินยาวแผ่นเดียว', ('I3', 'b'): 'I3b แผ่นหินแยกช่อง', ('I3', 'c'): 'I3c ขอบหินมีหน้าข้าง (สูงขึ้นจากพื้น)',
 ('I4', 'a'): 'I4a ตัวอย่างเดียว · ว่าง = + จาง', ('I4', 'b'): 'I4b ตัวอย่างเดียว · ว่าง = จุดเงาเล็ก', ('I4', 'c'): 'I4c ตัวอย่างเดียว · ว่าง = เลขช่องจาง',
}
CROP = 430
def sheet(rows, title, path):
    rh = CROP + 50
    s = Image.new('RGB', (LW, 64 + rh * len(rows)), (18, 20, 24)); d = ImageDraw.Draw(s)
    d.text((16, 16), title, font=fontb, fill=(255, 230, 120))
    for i, (n, im) in enumerate(rows):
        y = 64 + rh * i; d.text((16, y + 10), n, font=fsm, fill=(235, 235, 235)); s.paste(im.crop((0, LH - CROP, LW, LH)), (0, y + 50))
    s.save(path)

SPN = {'a': (206, 'ระยะ a กว้าง (ช่องเท่าการ์ดร้าน)'), 'b': (176, 'ระยะ b กลาง (แบบ B)'), 'c': (156, 'ระยะ c ชิด')}
full = {}
for idea in ('I1', 'I2', 'I3', 'I4'):
    rows = []
    for var in 'abc':
        im = render(idea, var, 176)
        rows.append((NAMES[(idea, var)] + ' · ระยะ b', im))
        if var == 'a': full[idea] = im; im.save(f'{OUT}/s339m-R6-{idea}a-full.png')
    sheet(rows, f'set 339m รอบ 6 · ม้านั่งไม่มีกรอบ · {idea} 3 แบบ (ระยะ b) · ซ่อนกล่องรอบ + ปุ่มเริ่มสู้', f'{OUT}/s339m-R6-{idea}-sheet.png')
rows = [(f'I1a · {SPN[s][1]} pitch {SPN[s][0]}', render('I1', 'a', SPN[s][0])) for s in 'abc']
rows += [(f'I4a · {SPN[s][1]} pitch {SPN[s][0]}', render('I4', 'a', SPN[s][0])) for s in 'ac']
sheet(rows, 'set 339m รอบ 6 · ระยะช่อง a / b / c (ตัวอย่างบน I1a และ I4a)', f'{OUT}/s339m-R6-spacing-sheet.png')
ov = Image.new('RGB', (LW, LH), (18, 20, 24))
for j, idea in enumerate(('I1', 'I2', 'I3', 'I4')):
    t = full[idea].resize((LW // 2, LH // 2), Image.LANCZOS); x, y = (j % 2) * LW // 2, (j // 2) * LH // 2
    ov.paste(t, (x, y)); ImageDraw.Draw(ov).text((x + 14, y + LH // 2 - 44), NAMES[(idea, 'a')], font=fsm, fill=(255, 230, 120), stroke_width=3, stroke_fill=(0, 0, 0))
ov.save(f'{OUT}/s339m-R6-overview.png')
print('r6 ok')
