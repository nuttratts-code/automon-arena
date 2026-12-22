# set 339zs: bake the agreed small plates of 339zc (message over Fight, wins / lives hover box) + their icons as game textures.
# python s339zs_bake.py <preview-set339 dir> <game root> <out dir>
# D = 4.5 texture px per UI unit (~2x the 1920 size, mipmaps on), same recipe and helpers as ../s339zm/s339zm_bake.py.
import sys, os
PS, G, OUT = sys.argv[1:4]
sys.path[:0] = [os.path.join(PS, 's339zc'), os.path.join(PS, 's339zb')]
sys.argv = [sys.argv[0], OUT, G, OUT]  # s339zb_mock reads R, G, O from argv
from s339zc_mock import *
os.makedirs(OUT, exist_ok=True)
D, U = 4.5, 2.2110
K = D / U
IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\nmipmaps/limit=-1\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=1\n'

def save(im, n):
    im.save(f'{OUT}/s339zs_{n}.png'); open(f'{OUT}/s339zs_{n}.png.import', 'w').write(IMPORT); print(n, im.size)

def shadow(pl, pad, sh):  # = s339zm_bake.shadow
    ox, oy, bl, al = sh
    a = np.asarray(pl.getchannel('A'), float) / 255
    lay = Image.new('L', (pl.width + 2 * pad, pl.height + 2 * pad), 0)
    lay.paste(Image.fromarray((a * al * 255).astype('uint8')), (pad + round(ox * K), pad + round(oy * K)))
    lay = lay.filter(ImageFilter.GaussianBlur(bl * K / 2))
    out = Image.new('RGBA', lay.size, (4, 8, 12, 0)); out.putalpha(lay); out.alpha_composite(pl, (pad, pad))
    return out

# plates: (width, height, cut) at 1920 px; only the plain middle changes its width in the game, the height is always 1:1
for n, w, h, cut, kind in (('msg', 340, 56, 15, 'msg'), ('tip', 316, 136, 17, 'tip')):
    pad = round(2 * SH[kind][2] * K)
    save(shadow(plate(w, h, cut, K, DS[kind]), pad, SH[kind]), n)
    print(f'  pad px {pad} · margin px {pad + round((cut + 4) * K)} · height UI {h / U:.3f}')
save(warn_icon(30, K, RED), 'warn')
for n, f in (('heart', 'icon_heart_s336t.png'), ('trophy', 'icon_trophy_s336t.png')):
    im = Image.open(UI + f).convert('RGBA'); im = im.crop(im.getchannel('A').point(lambda v: 255 * (v > 20)).getbbox())
    if n == 'trophy':  # the picture is white; the screen's own cup gets its gold from the water tint (Mat339_wins) -> the same gold here
        v = np.asarray(im, float).copy(); v[..., :3] *= (.976, .812, .471); im = Image.fromarray(v.round().astype('uint8'), 'RGBA')
    hh = round(44 * K); save(im.resize((round(hh * im.width / im.height), hh), Image.LANCZOS), n)
