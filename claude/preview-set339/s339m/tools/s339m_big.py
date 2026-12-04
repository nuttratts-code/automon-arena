# set 339m round 3: bench units at SHOP size (art pixel 4 px at 1708x960, measured on the shop card; bench 1920 shot = 3 px)
# Variants: A overflow · B bigger sockets + tray · C clipped inside the socket. All rims black.
# Usage: python -I s339m_big.py <orig 1708 shot> <E4 shot> <outdir> <1920 prep-bought shot>
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_bench.py'), encoding='utf-8').read().split('NAMES = {')[0])
big = Image.open(sys.argv[4]).convert('RGB')
bA = np.array(big).astype(int)
BX0, BY0, BW, BH, BSTEP = 627, 874, 121, 140, 148
empty = bA[BY0:BY0 + BH, BX0 + 2 * BSTEP:BX0 + 2 * BSTEP + BW]
S_OLD = 960 / 1061

def parts(i):
    cell = bA[BY0:BY0 + BH, BX0 + i * BSTEP:BX0 + i * BSTEP + BW]
    m = np.abs(cell - empty).max(axis=2) > 18
    m[:6, :] = m[-6:, :] = False; m[:, :6] = m[:, -6:] = False
    yy, xx = np.mgrid[0:BH, 0:BW]
    m &= ((xx + yy) > 34) & (((BW - 1 - xx) + (BH - 1 - yy)) > 34)
    ys = np.nonzero(m.any(axis=1))[0]
    yel = (cell[..., 0] > 190) & (cell[..., 1] > 150) & (cell[..., 2] < 120)
    sy = np.nonzero((m & yel & (yy > ys.max() - 16)).any(axis=1))[0]
    sx = np.nonzero((m & yel & (yy > ys.max() - 16)).any(axis=0))[0]
    star = m & (yy >= sy.min() - 2) & (xx >= sx.min() - 3) & (xx <= sx.max() + 3)
    # star rows = rows below the last non-star sprite row
    body = m & ~star
    return cell, body, star

def to_rgba(cell, m):
    im = Image.fromarray(np.dstack([cell, m * 255]).astype('uint8'))
    return im, im.getbbox()

def art_upscale(im):
    # 3-px art blocks -> 4-px blocks, crisp: pick the grid offset with the least error, then nearest x4
    best = None
    for ox in range(3):
        for oy in range(3):
            c = im.crop((ox, oy, im.width, im.height))
            small = c.resize((c.width // 3, c.height // 3), Image.NEAREST, box=(0, 0, c.width // 3 * 3, c.height // 3 * 3))
            back = small.resize((small.width * 3, small.height * 3), Image.NEAREST)
            err = np.abs(np.array(back).astype(int) - np.array(c.crop((0, 0, back.width, back.height))).astype(int)).sum()
            if best is None or err < best[0]:
                best = (err, small)
    s = best[1]
    return s.resize((s.width * 4, s.height * 4), Image.NEAREST)

units = []
for i in range(2):
    cell, body, star = parts(i)
    bim, bb = to_rgba(cell, body)
    sim, sb = to_rgba(cell, star)
    sp = art_upscale(bim.crop(bb))
    st = sim.crop(sb); st = st.resize((round(st.width * S_OLD), round(st.height * S_OLD)), Image.LANCZOS)
    # old positions relative to the cell centre (scaled to 1708)
    body_bottom = (bb[3] - BH / 2) * S_OLD
    body_cx = ((bb[0] + bb[2]) / 2 - BW / 2) * S_OLD
    star_c = (((sb[0] + sb[2]) / 2 - BW / 2) * S_OLD, ((sb[1] + sb[3]) / 2 - BH / 2) * S_OLD)
    units.append((sp, st, body_cx, body_bottom, star_c))
    print('unit', i, 'old body', bb[2] - bb[0], 'x', bb[3] - bb[1], '-> shop size', sp.size)

def nine(img, w, h, c=26):
    """9-slice: corners kept, edges/centre stretched (mock of the painted socket/tray pieces)"""
    W0, H0 = img.size
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    xs = [(0, c, 0, c), (c, W0 - c, c, w - c), (W0 - c, W0, w - c, w)]
    ys = [(0, c, 0, c), (c, H0 - c, c, h - c), (H0 - c, H0, h - c, h)]
    for sx0, sx1, dx0, dx1 in xs:
        for sy0, sy1, dy0, dy1 in ys:
            p = img.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS)
            out.alpha_composite(p, (dx0, dy0))
    return out

def put_unit(im, k, ccx, ccy, clip=None):
    sp, st, bcx, bbot, sc_ = units[k]
    x = round(ccx + bcx - sp.width / 2); y = round(ccy + sc_[1] - st.height / 2) - 2 - sp.height   # feet just above the star
    if clip is not None:
        lay = Image.new('RGBA', im.size, (0, 0, 0, 0)); lay.alpha_composite(sp, (x, y))
        a = np.array(lay.split()[3]).astype(float) * (np.array(clip).astype(float) / 255)
        lay.putalpha(Image.fromarray(a.astype('uint8')))
        im.alpha_composite(lay)
    else:
        im.alpha_composite(sp, (x, y))
    im.alpha_composite(st, (round(ccx + sc_[0] - st.width / 2), round(ccy + sc_[1] - st.height / 2)))

def base_v5(tray_box=None):
    im = erase_tray(base.copy()).convert('RGBA')
    if tray_box is None:
        im.paste(orig.crop(TRAY), (TRAY[0], TRAY[1]))
    else:
        x0, y0, x1, y1 = tray_box
        t = orig.crop(TRAY).convert('RGBA')
        im.alpha_composite(nine(t, x1 - x0, y1 - y0, 22), (x0, y0))
    return im

# ---- A overflow ----
def var_A():
    im = base_v5()
    for i in range(5):
        x, y = SX0 + STEP * i, SY0
        im.alpha_composite(sock_black if i < 2 else socket('black'), (x, y))
    for i in range(2):
        put_unit(im, i, SX0 + STEP * i + 2 + 58, SY0 + 2 + 61)
    return im.convert('RGB')

# ---- C clipped inside the socket ----
def var_C():
    im = base_v5()
    for i in range(5):
        im.alpha_composite(sock_black if i < 2 else socket('black'), (SX0 + STEP * i, SY0))
    inner = Image.fromarray(alpha).filter(ImageFilter.MinFilter(9))   # inside the rim
    for i in range(2):
        clip = Image.new('L', (W, H), 0); clip.paste(inner, (SX0 + STEP * i, SY0))
        put_unit(im, i, SX0 + STEP * i + 2 + 58, SY0 + 2 + 61, clip)
    return im.convert('RGB')

# ---- B bigger sockets + tray (scale 1.35, same margins/gaps, centred between round box ink end 386 and Fight 1369) ----
K = 1.35
def var_B():
    sw, sh = round(SW * K), round(SH * K)
    gap = STEP - SW                       # 14 between crops (= 19 between gold rims), kept
    mx, my = 25, 23                       # tray margin to the sockets, kept
    tw = 5 * sw + 4 * gap + 2 * mx; th = sh + 2 * my
    left, right = 386, 1369
    tx0 = round(left + (right - left - tw) / 2); ty1 = TRAY[3]; ty0 = ty1 - th
    im = base_v5((tx0, ty0, tx0 + tw, ty1))
    sb = nine(sock_black, sw, sh)
    se = nine(sock_gold.copy(), sw, sh)
    fb = np.array(se); g = golden(fb[..., :3]); fb[..., :3][g] = BLACK; se = Image.fromarray(fb)
    pl = plus_img
    for i in range(5):
        x = tx0 + mx + i * (sw + gap); y = ty0 + my
        if i < 2:
            im.alpha_composite(sb, (x, y))
            put_unit(im, i, x + sw / 2, y + sh / 2 + 4)
        else:
            im.alpha_composite(se, (x, y))
            im.alpha_composite(pl, (round(x + sw / 2 - pl.width / 2), round(y + sh / 2 - pl.height / 2)))
    print('B tray', tx0, ty0, tx0 + tw, ty1, 'gaps', tx0 - left, right - (tx0 + tw))
    return im.convert('RGB')

rows = [('A ตัวขนาดเท่าร้าน · ล้นขอบช่องได้ (ช่องขนาดเดิม)', var_A()),
        ('B ตัวขนาดเท่าร้าน · ขยายช่อง + ถาด 1.35 เท่า (ระยะซ้าย/ขวาเท่ากัน)', var_B()),
        ('C ตัวขนาดเท่าร้าน · ตัดภาพในช่อง (แบบการ์ดร้าน)', var_C())]
rh = 290 + 44
sheet = Image.new('RGB', (W, 60 + rh * len(rows)), (18, 20, 24))
dr = ImageDraw.Draw(sheet)
dr.text((16, 14), 'set 339m รอบ 3 · ตัวบนม้านั่งขนาดเท่าในร้าน (พิกเซลภาพ 4 px) · ขอบช่องดำ', font=fontb, fill=(255, 230, 120))
for i, (n, im) in enumerate(rows):
    im.save(f'{OUT}/s339m-R3{n[0]}.png')
    y = 60 + rh * i
    dr.text((16, y + 8), n, font=font, fill=(235, 235, 235))
    sheet.paste(im.crop((0, H - 290, W, H)), (0, y + 44))
sheet.save(f'{OUT}/s339m-sheet3-shopsize.png')
print('ok')
