# set 339m round 4: B + stat chips + tribe emblem placed as on the shop card, star top-right; 5 slots (1.35) and 6 slots (fit, 1.10)
# Usage: python -I s339m_b6.py <orig 1708 shot> <E4 shot> <outdir> <1920 prep-bought shot>
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_big.py'), encoding='utf-8').read().split('rows = [')[0])
oa = np.array(orig).astype(int)
# clean tray: old sockets painted over with the tray fill (row colour from the left margin column x 540)
_t = np.array(orig.crop(TRAY))
_col = _t[:, 540 - TRAY[0]].copy()
_t[14:-14, 20:-20] = _col[14:-14, None, :]
CLEAN_TRAY = Image.fromarray(_t).convert('RGBA')
def base_v5(tray_box=None):
    im = erase_tray(base.copy()).convert('RGBA')
    x0, y0, x1, y1 = tray_box
    im.alpha_composite(nine(CLEAN_TRAY, x1 - x0, y1 - y0, 22), (x0, y0))
    return im

# chips + emblem cut from the shop cards (same screen scale): card 1 Pangofan, card 2 Firasheep (measured on a 3x zoom)
CHIPS = [(607, 161, 706, 183), (797, 161, 929, 183)]
EMB = [(565, 58, 583, 77), (770, 57, 790, 78)]
def chip_img(box):
    c = orig.crop(box).convert('RGBA'); a = np.array(c)
    dark = a[..., :3].max(axis=2) < 70
    m = np.zeros(dark.shape, bool)
    for y in range(dark.shape[0]):
        xs = np.nonzero(dark[y])[0]
        if len(xs) > 1: m[y, xs.min():xs.max() + 1] = True
    a[..., 3] = m * 255
    return Image.fromarray(a)
def emb_img(box):
    c = orig.crop(box); a = np.array(c)
    white = a.min(axis=2) > 190
    gl = Image.fromarray((white * 255).astype('uint8'))
    ol = gl.filter(ImageFilter.MaxFilter(3))
    out = Image.new('RGBA', c.size, BLACK + (0,)); out.putalpha(ol)
    g = Image.new('RGBA', c.size, (240, 240, 240, 0)); g.putalpha(gl)
    out.alpha_composite(g)
    return out
chips = [chip_img(b) for b in CHIPS]
embs = [emb_img(b) for b in EMB]

def dress(im, k, x, y, sw, sh):
    """unit k in a socket at (x, y) size (sw, sh): emblem top-left, chips bottom centre, sprite feet on the chips, star top-right"""
    sp, st, bcx, bbot, sc_ = units[k]
    ch = chips[k]; em = embs[k]
    cx = x + sw / 2
    chy = y + sh - 8 - ch.height
    im.alpha_composite(sp, (round(cx - sp.width / 2), round(chy + 9 - sp.height)))
    im.alpha_composite(ch, (round(cx - ch.width / 2), chy))
    im.alpha_composite(em, (x + 7, y + 7))
    im.alpha_composite(st, (x + sw - 9 - st.width, y + 9))

def bench(n, K):
    sw, sh = round(SW * K), round(SH * K)
    gap = STEP - SW; mx, my = 25, 23
    tw = n * sw + (n - 1) * gap + 2 * mx; th = sh + 2 * my
    left, right = 386, 1369
    tx0 = round(left + (right - left - tw) / 2); ty1 = TRAY[3]; ty0 = ty1 - th
    im = base_v5((tx0, ty0, tx0 + tw, ty1))
    sb = nine(sock_black, sw, sh)
    se = nine(sock_gold.copy(), sw, sh)
    fb = np.array(se); g = golden(fb[..., :3]); fb[..., :3][g] = BLACK; se = Image.fromarray(fb)
    for i in range(n):
        x = tx0 + mx + i * (sw + gap); y = ty0 + my
        if i < 2:
            im.alpha_composite(sb, (x, y)); dress(im, i, x, y, sw, sh)
        else:
            im.alpha_composite(se, (x, y))
            im.alpha_composite(plus_img, (round(x + sw / 2 - plus_img.width / 2), round(y + sh / 2 - plus_img.height / 2)))
    print(n, 'slots K', K, 'socket', sw, sh, 'tray', tx0, ty0, tx0 + tw, ty1, 'gaps', tx0 - left, right - (tx0 + tw))
    return im.convert('RGB')

# 6 slots: socket width that fits 983 px with the same 34 px side gaps as B
K6 = ((1369 - 386 - 2 * 34) - 5 * (STEP - SW) - 2 * 25) / 6 / SW
rows = [('B 5 ช่อง (1.35 เท่า) · ชิปค่าพลัง + ตราเผ่าแบบการ์ดร้าน · ดาวขวาบน', bench(5, 1.35)),
        (f'B 6 ช่อง (ย่อให้พอดี {K6:.2f} เท่า) · ระยะซ้าย/ขวาเท่า B 5 ช่อง', bench(6, K6))]
rh = 300 + 44
sheet = Image.new('RGB', (W, 60 + rh * len(rows)), (18, 20, 24))
dr = ImageDraw.Draw(sheet)
dr.text((16, 14), 'set 339m รอบ 4 · B + ค่าพลัง + เผ่า + ดาวขวาบน · 5 vs 6 ช่อง', font=fontb, fill=(255, 230, 120))
for i, (n, im) in enumerate(rows):
    im.save(f'{OUT}/s339m-R4-{5 + i}slots.png')
    y = 60 + rh * i
    dr.text((16, y + 8), n, font=font, fill=(235, 235, 235))
    sheet.paste(im.crop((0, H - 300, W, H)), (0, y + 44))
sheet.save(f'{OUT}/s339m-sheet4-B-5vs6.png')
print('ok')
