# set 418x: the painted pieces of design 2 (item list + item window), from the mock he picked (w-mock.py). Run: python x-bake.py <game folder>
# 2 px per screen px of a 1920 x 1080 screen, mipmaps on (as u-bake.py). Out: data/ui_shop/s418/
#   row_*  620 x 97 px: light behind the picture of a row, its edge already cut to the inside of the gold frame
#   head_* 1150 x 196 px: the same light for the head of the window · line_* the thin line under the head
import importlib.util, os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('smock', HERE + 's-mock.py'); S = importlib.util.module_from_spec(sp); sp.loader.exec_module(S)
G = sys.argv[1].rstrip('/\\') + '/'
D = G + 'data/ui_shop/s418/'
TEMPL = open(D + 'ground_mute.png.import', encoding='utf8').read()

def save(im, name):
    im.save(D + name, optimize=True)
    p = D + name + '.import'
    if not os.path.exists(p):
        t = TEMPL[TEMPL.index('[params]'):]
        assert 'mipmaps/generate=true' in t
        open(p, 'w', encoding='utf8', newline='\n').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://data/ui_shop/s418/%s"\n\n%s' % (name, t))
    print(name, im.size, os.path.getsize(D + name) // 1024, 'KB')

def fade(w, h, r, cx, cy, rx, ry, x0, x1, full, cut, inset):   # v-mock.fade, every number x2; full = size of the whole plate for the mask
    g = S.glow(w, h, 2 * cx, 2 * cy, 2 * rx, 2 * ry, S.LIT[r], S.MID[r], S.DARK[r], 0.55)
    t = ((np.arange(w) / 2 - x0) / (x1 - x0)).clip(0, 1)
    a = np.repeat(((1 - t * t * (3 - 2 * t)) * 255)[None, :], h, 0)
    m = np.asarray(S.shape(2 * full[0], 2 * full[1], 2 * cut, 2 * inset))[:h, :w]
    g.putalpha(Image.fromarray(np.minimum(a, m).astype('uint8')))
    return g

for r, k in enumerate(S.RAR):
    save(fade(1240, 194, r, 50, 46, 74, 84, 70, 600, (1172, 97), 14, 3), 'row_%s.png' % k)
    save(fade(2300, 392, r, 130, 100, 158, 190, 200, 1150, (1238, 596), 25, 4), 'head_%s.png' % k)
    t = ((np.arange(1232) - 300) / 930).clip(0, 1)
    l = np.zeros((8, 1232, 4), 'uint8'); l[..., :3] = S.LINE[r]; l[..., 3] = ((1 - t * t * (3 - 2 * t)) * 255)[None, :]; l[:, :4, 3] = 0
    save(Image.fromarray(l), 'line_%s.png' % k)
