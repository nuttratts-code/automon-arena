import sys, glob, re, numpy as np
from PIL import Image
from collections import Counter
D, cell = sys.argv[1], int(sys.argv[2]); tot = Counter(); bad = []
for f in sorted(glob.glob(D + '/grid*.png')):
    p, h = map(int, re.search(r'grid(\d)_(\d+)', f).groups()); a = np.asarray(Image.open(f).convert('RGB')).astype(int)
    m = a.min(axis=2) > 184
    for k in range(len(a) // h):
        q = m[k*h:(k+1)*h].copy(); q[[0, -1]] = False; q[:, [0, -1]] = False
        for y, x in np.argwhere(q):
            if not q[y, x]: continue
            st = [(y, x)]; q[y, x] = False; c = []
            while st:
                i, j = st.pop(); c.append((i, j))
                for t in [(i+u, j+v) for u in (-1, 0, 1) for v in (-1, 0, 1)]:  # sides AND corners join (339zzn-3)
                    if q[t]: q[t] = False; st.append(t)
            c = np.array(c); w, hh = int(np.ptp(c[:, 1])) + 1, int(np.ptp(c[:, 0])) + 1
            ok = w == cell and hh == cell and len(c) == cell * cell; tot[ok] += 1
            if not ok: bad.append((p, k, int(x), int(y), w, hh, len(c)))
print(D[-14:], 'one whole grain', tot[True], 'anything else', tot[False], bad[:8])
