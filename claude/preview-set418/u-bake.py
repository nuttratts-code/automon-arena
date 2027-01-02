# set 418u: the painted pieces of the item card, from the mock he picked (t-mock.py A1). Run: python u-bake.py <game folder>
# Everything with a line is baked at 2 px per screen px of a 1920 x 1080 screen (mipmap 1 = the exact size there, sharp on 4K too).
# Out: data/ui_shop/s418/ ground_* (light behind the picture), band_* (name band with its two lines), frame_*, plate_* (rarity word), body.png
import importlib.util, os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
sp = importlib.util.spec_from_file_location('smock', HERE + 's-mock.py'); S = importlib.util.module_from_spec(sp); sp.loader.exec_module(S)
G = sys.argv[1].rstrip('/\\') + '/'
D = G + 'data/ui_shop/s418/'
os.makedirs(D, exist_ok=True)
TEMPL = open(G + 'data/ui_shop/s339u4/frame_noband_mute.png.import', encoding='utf8').read()

def save(im, name):
    im.save(D + name)
    p = D + name + '.import'
    if not os.path.exists(p):                     # mipmaps on; Godot fills in its own uid and paths
        t = TEMPL[TEMPL.index('[params]'):].replace('mipmaps/generate=false', 'mipmaps/generate=true')
        assert 'mipmaps/generate=true' in t
        open(p, 'w', encoding='utf8', newline='\n').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://data/ui_shop/s418/%s"\n\n%s' % (name, t))
    print(name, im.size, os.path.getsize(D + name) // 1024, 'KB')

for r, k in enumerate(S.RAR):
    save(S.glow(S.CW, 214, S.CW / 2, 118, 262, 178, S.LIT[r], S.MID[r], S.DARK[r], 0.55).convert('RGB'), 'ground_%s.png' % k)
    b = np.zeros((122, 256, 3), 'uint8')          # 61 px high: line 4, band 53, line 4
    t = np.linspace(0, 1, 256)[None, :, None]
    b[:] = np.array(S.DARK[r]) * (1 - t) + np.array(S.MID[r]) * t
    b[:8] = S.LINE[r]; b[-8:] = S.LINE[r]
    save(Image.fromarray(b), 'band_%s.png' % k)
    save(S.frame(k, 176, 176, 1.2), 'frame_%s.png' % k)      # corner 72 px = 36 on the screen
    p = Image.new('RGBA', (96, 84), S.LINE[r] + (255,)); p.putalpha(S.shape(96, 84, 22))
    p.paste(Image.new('RGBA', (96, 84), tuple(round(v * 0.72) for v in S.DARK[r]) + (255,)), (0, 0), S.shape(96, 84, 22, 6))
    save(p, 'plate_%s.png' % k)                  # corner 32 px = 16 on the screen
save(Image.fromarray(np.repeat(S.col[:, None, :], 8, 1).clip(0, 255).astype('uint8')), 'body.png')
