# python z8_same.py <on folder> <off folder> : pictures of both runs compared (creatures + shadows are not in them)
import sys, glob, os, hashlib
import numpy as np
from PIL import Image
a, b = sys.argv[1:3]
fa = sorted(glob.glob(a + '/f_*.jpg')); bad = []; lean = {}
for l in open(a + '/log.txt', encoding='utf-8'):
    if ' lean ' in l: lean[int(l.split()[0])] = l.split(' lean ')[1].strip()
for f in fa:
    g = b + '/' + os.path.basename(f)
    if not os.path.exists(g): bad.append((f, 'missing')); continue
    if open(f, 'rb').read() == open(g, 'rb').read(): continue
    d = np.abs(np.asarray(Image.open(f)).astype(int) - np.asarray(Image.open(g))).sum(2) > 40
    if d.any():
        y, x = np.where(d); n = int(os.path.basename(f)[2:7])
        bad.append((n, int(d.sum()), (int(x.min()), int(y.min()), int(x.max()), int(y.max())), lean.get(n)))
print(os.path.basename(a), 'pictures', len(fa), 'with someone leaning', sum(1 for k, v in lean.items() if v != '[]'), 'different', len(bad), bad[:6])
