# set 339z spot 2b: steel tribe emblems of the left column re-baked with shield A.
# Run: python s339z_emb.py <gui327> <s342h/g> <glyphol_A.png> <out dir>
# The game's emblems = emblem() of ../s339k_emb_border.py, line 0.55, with the OLD glyphs of gui327 (checked here: 0 difference).
import sys, os, shutil, tempfile
import numpy as np
from PIL import Image
old, g, glyph, out = sys.argv[1:5]
sys.argv = ['x', old, '']
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')); sys.dont_write_bytecode = True
import s339k_emb_border as S
LINE = 0.55
for l in range(4):
    b = np.asarray(Image.open(f'{g}/data/ui_shop/tribe_emb_steel_{l}.png').convert('RGBA')).astype(int)
    d = np.abs(np.asarray(S.emblem('steel', l, LINE)).astype(int) - b).max()
    print('tier', l, 'recipe vs game: max diff', d); assert d == 0
t = tempfile.mkdtemp(); os.makedirs(t + '/ui_shop'); shutil.copy(glyph, t + '/ui_shop/glyphol_steel.png'); S.D = t
for l in range(4): S.emblem('steel', l, LINE).save(f'{out}/tribe_emb_steel_{l}_A.png')
