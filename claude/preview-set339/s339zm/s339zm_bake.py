# set 339zm: bake the agreed shop-look plates (339zf–zl) as game textures for r38port (step 8x-a of claude/plan-set339.md).
# python s339zm_bake.py <preview-set339 dir> <r38port godot dir> <out dir>
# Writes <out>/s339zm_*.png (+ a .import with mipmaps on) at D = 4.5 texture px per UI unit (~2x the 1920 size).
# Recipes: s339zb_mock.plate() · s339zc DS/BODYC/LINE · s339ze panel (P1 body + shadow SHP) · s339zf edge (B4) · s339zh bake4 (S1)
#          · s339zk strip L1 + popup frames (fade) + inner buttons (L1). No shot log needed: sizes come from the r38port nodes.
import sys, os
PS, G, OUT = sys.argv[1:4]
sys.path[:0] = [os.path.join(PS, 's339zc'), os.path.join(PS, 's339zb')]
sys.argv = [sys.argv[0], OUT, G, OUT]  # s339zb_mock reads R, G, O from argv
from s339zc_mock import *
os.makedirs(OUT, exist_ok=True)
D, U = 4.5, 2.2110  # texture px per UI · 1920 screen px per UI
K = D / U  # plate() output scale (plate sizes are in 1920 px)
IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\nmipmaps/limit=-1\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=1\n'
def save(im, n):
    im.save(f'{OUT}/s339zm_{n}.png'); open(f'{OUT}/s339zm_{n}.png.import', 'w').write(IMPORT); print(n, im.size)
def shadow(pl, pad, sh):  # soft drop shadow baked into the texture (SH tuples are 1920 px: ox, oy, blur, alpha)
    ox, oy, bl, al = sh
    a = np.asarray(pl.getchannel('A'), float) / 255
    lay = Image.new('L', (pl.width + 2 * pad, pl.height + 2 * pad), 0)
    lay.paste(Image.fromarray((a * al * 255).astype('uint8')), (pad + round(ox * K), pad + round(oy * K)))
    lay = lay.filter(ImageFilter.GaussianBlur(bl * K / 2))
    out = Image.new('RGBA', lay.size, (4, 8, 12, 0)); out.putalpha(lay); out.alpha_composite(pl, (pad, pad))
    return out
WIN = DS['win']
EVEN = 0.8  # L1: dim side lifted to 80 % of lit (339zj r1b)
def l1(st):
    st = dict(st); st['dim'] = '#%02x%02x%02x' % tuple(np.round(H(st['dim']) + (H(st['lit']) - H(st['dim'])) * EVEN).astype(int)); return st
def cut_for(hp): return 24 if hp > 300 else 17 if hp > 100 else 15  # 1920 px, as 339zj/zk

# 1. shop panel C1 = P1 body + the give-up window's line (339zf), shadow SHP (339ze). Rect = old ShopPlate drawn rect inset by the
#    old border picture's alpha box × corner_scale (3 2 2 2 px × .22128), so the new plate edge sits where the old one did.
r = (-364.29 - 9.08, 3.0 - 5.2, 370.21 + 2.87, 99.0 + 5.0)  # ShopPlate offsets + grow (prep_layout.tscn)
q = .22128; pr = (r[0] + 3 * q, r[1] + 2 * q, r[2] - 2 * q, r[3] - 2 * q)
w, h, cut = (pr[2] - pr[0]) * U, (pr[3] - pr[1]) * U, 54 * q * U
PANEL = dict(BODYC, **{k: WIN[k] for k in ('out', 'line', 'lit', 'dim')})
pl = plate(w, h, cut, K, PANEL); SHP = (0, 5, 16, .55); pad = round(40 * K)
pan = shadow(pl, pad, SHP); save(pan, 'panel')
pu = pad / D
print(f'  panel {w:.1f}x{h:.1f}px cut {cut:.1f} · ShopPlate WHOLE grow L {-364.29 - (pr[0] - pu):.2f} T {3.0 - (pr[1] - pu):.2f} R {(pr[2] + pu) - 370.21:.2f} B {(pr[3] + pu) - 99.0:.2f}')

# 2. odds strip: B4 line colour = the panel's bottom edge where the strip hangs (column 270 px@1920 from the plate's left), then
#    S1 = gold .55 at its own bottom-right cut, fading left over 30 % of the width and up the right edge (339zh bake4).
p = np.asarray(pan, float); col = p[-pad - round(12 * K):-pad, pad + round(270 * K), :3]; c = col[col.sum(1).argmax()]
a = np.asarray(Image.open(UI + 'plate_d1_odds_border.png').convert('RGBA'), float); al = a[..., 3] > 120
lum = a[..., :3].max(-1, keepdims=True) / 255; n = np.clip(lum / np.median(lum[al]), 0, 1)
e = a.copy(); e[..., :3] = np.round(c * n)
ys, xs = np.where(al); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max(); xc = xs[ys >= y1 - 1].max(); yc = ys[xs >= x1 - 1].max()
yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]]
u = np.maximum((xc - xx) / ((x1 - x0) * .30), (yc - yy) / max(yc - y0, 1)); f = np.clip(1 - np.clip(u, 0, 1), 0, 1)[..., None] ** 2
lit, dim = H(WIN['lit']), H(WIN['dim']); k = e[..., :3][al].max() / dim.max()
e[..., :3] = np.clip(e[..., :3] + (lit - dim) * .55 * k * n * f, 0, 255)
save(Image.fromarray(np.round(e).astype('uint8'), 'RGBA'), 'odds'); print('  odds edge colour', c, 'k', round(k, 2))

# 3. tribe strip ข = L1 gold + shadow SH['msg'] baked (pad 16 UI), 9-slice. Width = Strip node (-6.4..13 UI); reference height 120 UI
#    (the real height follows the tribe count: NINE stretches only the plain middle).
sw, sh_ = 19.4 * U, 120 * U
st = l1(dict(WIN, shade_w=min(WIN.get('shade_w', 12), sh_ * .2)))
spl = plate(sw, sh_, cut_for(sh_), K, st); save(shadow(spl, round(16 * D), SH['msg']), 'strip')

# 4. popup frames: pop.gd widths 560 / 780 UI, reference height 400 UI, gold fade line (frames keep the fade, 339zl B1),
#    shadow SH['win'] baked. Pad = 2 × blur. 9-slice margin must cover pad + cut + line.
for pw in (560, 780):
    ph = 400 * U; st = dict(WIN, shade_w=min(WIN.get('shade_w', 12), ph * .2))
    fpl = plate(pw * U, ph, cut_for(ph), K, st); save(shadow(fpl, round(2 * SH['win'][2] * K), SH['win']), f'pop_{pw}')
print('  pop pad UI', round(round(2 * SH['win'][2] * K) / D, 2), 'cut UI', round(24 / U, 2))

# 5. buttons inside popups: L1 gold, no shadow (they sit on the frame). Reference 120 x 40 UI; cut 15 px@1920 (rune rows 102 px → 17).
bw, bh = 120 * U, 40 * U
save(plate(bw, bh, 15, K, l1(dict(WIN, shade_w=min(WIN.get('shade_w', 12), bh * .2)))), 'btn')

# 6. Q1 band: #080d12 at 66 %, soft 12 px@1920 top + bottom, fades to 0 over its right end (THREE: left end plain, right end = fade).
bh2 = round((2 * (16 + 12)) * K + 36.1 * D); bw2 = round(bh2 * 3)  # 339zn B1: divider = round_box.gd icon_h 29.1 + div_extra 7 = 36.1 UI (was 40 px@1920 = half)
yy, xx = np.mgrid[0:bh2, 0:bw2].astype(float) + .5
sm = lambda v: np.clip(v, 0, 1) ** 2 * (3 - 2 * np.clip(v, 0, 1))
FADE = 14.93 * D  # 339zn A1: fade = heart rect end -> tightest first bench card's painted edge (bench gap 10.86 + card art inset 9 px@1920 = 4.07 UI)
fe = 12 * K; alb = .66 * sm(np.minimum(yy, bh2 - yy) / (2 * fe)) * sm((bw2 - xx) / FADE)
print('  band', bw2, 'x', bh2, 'THREE end_frac', round(FADE / bh2, 4))
alb = alb * 255 + np.random.default_rng(1).uniform(-.5, .5, alb.shape)
im = np.zeros((bh2, bw2, 4)); im[..., :3] = H('#080d12'); im[..., 3] = np.clip(alb, 0, 255)
save(Image.fromarray(np.round(im).astype('uint8'), 'RGBA'), 'band')
