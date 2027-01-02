# set 418zb: the painted pieces of the box that gives an item (way 11), from the mock he picked (za-mock.py box()). Run: python zb-bake.py <game folder>
# 2 px per screen px of a 1920 wide screen, mipmaps on (as x-bake.py). Out: data/ui_shop/s418/
#   give_box 480 x 480: shop plate + gold line, 9-slice (margin 100) · give_head_<w>_<rarity>: the light at the top, cut to the inside of the line
#   give_main / give_wait 320 x 160: the blue and gold button / the silver one with nothing to press yet, 9-slice (margin 60)
import importlib.util, os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('ymock', HERE + 'y-mock.py'); Y = importlib.util.module_from_spec(sp); sp.loader.exec_module(Y); S, V = Y.S, Y.V
D = sys.argv[1].rstrip('/\\') + '/data/ui_shop/s418/'
TEMPL = open(D + 'ground_mute.png.import', encoding='utf8').read()

def save(im, name):
    im.save(D + name, optimize=True); p = D + name + '.import'
    if not os.path.exists(p):
        t = TEMPL[TEMPL.index('[params]'):]; assert 'mipmaps/generate=true' in t
        open(p, 'w', encoding='utf8', newline='\n').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://data/ui_shop/s418/%s"\n\n%s' % (name, t))
    print(name, im.size, os.path.getsize(D + name) // 1024, 'KB')

def cut(im, c): im = im.copy(); im.putalpha(S.shape(im.width, im.height, c)); return im

o = cut(Y.nine(Y.PLATE, 240, 240, 40).resize((480, 480), 3), 54); save(Y.edge(o, Y.GOLD, 54, 4), 'give_box.png')
for w in (410, 552):
    for r, k in enumerate(('mute', 'r-rare', 'r-legend')):
        h = 140                                            # pad 24 + picture row 116, as in box(): every number x2
        g = V.ground(2 * w, 2 * h, r, w, h, w, 2 * 116 * .75); a = np.asarray(g).copy(); m = np.asarray(S.shape(2 * w, 1164, 54, 6)).astype(int)[:2 * h]
        f = (np.linspace(1, 0, 2 * h)[:, None] * 1.6).clip(0, 1); a[..., 3] = np.minimum(a[..., 3] * f, m); save(Image.fromarray(a.astype('uint8')), 'give_head_%d_%s.png' % (w, k))
n = len(Y.BLUE); a = np.stack([np.interp(np.linspace(0, n - 1, 160), np.arange(n), Y.BLUE[:, c]) for c in range(3)], 1)
save(Y.edge(cut(Image.fromarray(np.repeat(a[:, None, :], 320, 1).astype('uint8')).convert('RGBA'), 28), Y.GOLD, 28, 8), 'give_main.png')
save(Y.edge(cut(Image.new('RGBA', (320, 160), (14, 19, 26, 255)), 28), Y.SILVER, 28, 4), 'give_wait.png')
