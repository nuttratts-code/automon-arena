# set 339y spot 2: shield variants from glyph_steel.png -> <out>/glyphol_{now,A,B,C}.png (480 px, dark outline like the other icons)
import sys, shutil
import numpy as np
from PIL import Image
from scipy import ndimage as nd
src, out = sys.argv[1:3]
g = np.asarray(Image.open(src + '/glyph_steel.png').convert('RGBA'))[..., 3] > 127
ol = np.asarray(Image.open(src + '/glyphol_steel.png').convert('RGBA'))
dark = tuple(int(v) for v in np.median(ol[(ol[..., 3] > 250) & (ol[..., :3].max(2) < 60)][:, :3], axis=0))
S = nd.binary_fill_holes(g)                      # the whole shield
lab, n = nd.label(~g & S)
sizes = nd.sum(np.ones_like(lab), lab, range(1, n + 1))
print('dark', dark, 'inside parts', [int(s) for s in sizes if s > 200])
dist = nd.distance_transform_edt(S)
near = [i + 1 for i in range(n) if sizes[i] > 200 and dist[lab == i + 1].min() < 14]  # the gap between the two rims
gap = np.isin(lab, near) | (np.isin(lab, [i + 1 for i in range(n) if sizes[i] <= 200]))
A = g | gap
parts, k = nd.label(nd.binary_opening(g, iterations=8))   # only the blade survives (the rims are ~8 px)
blade = nd.binary_dilation(parts == 1 + int(np.argmax(nd.sum(np.ones_like(parts), parts, range(1, k + 1)))), iterations=9) & g & (dist > 40)
B = (S & (dist <= 27)) | blade
C = S & ~nd.binary_dilation(blade, iterations=7)
yy, xx = np.ogrid[-18:19, -18:19]; disk = xx * xx + yy * yy <= 18 * 18
for name, m in (('A', A), ('B', B), ('C', C)):
    aa = lambda x: np.clip(nd.gaussian_filter(x.astype(float), 1.0), 0, 1)
    w, d = aa(m), aa(nd.binary_dilation(m, disk) if name != 'C' else nd.binary_dilation(S, disk))
    a = np.maximum(w, d); c = np.zeros((480, 480, 4), np.uint8)
    for i in range(3): c[..., i] = np.round(dark[i] * (1 - w) + 255 * w)
    c[..., 3] = np.round(a * 255); Image.fromarray(c).save(f'{out}/glyphol_{name}.png')
shutil.copy(src + '/glyphol_steel.png', out + '/glyphol_now.png')
s = Image.new('RGB', (1720, 430), (60, 72, 88))
for i, n in enumerate(('now', 'A', 'B', 'C')):
    k = Image.open(f'{out}/glyphol_{n}.png').convert('RGBA').resize((420, 420), 1); s.paste(k, (5 + 430 * i, 5), k)
s.save(out + '/src.png')
