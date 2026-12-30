# set 416b: p_cmp.py <before> <after> [part...]: every picture of both folders compared px by px
import sys, os, glob
import numpy as np
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
R = "D:/GitHub/automon-scratch/s416/cmp/"
a, b = sys.argv[1], sys.argv[2]
parts = sys.argv[3:] or sorted(os.listdir(R + b))
def one(p):
    q = p.replace("\\", "/").replace(R + a, R + b)
    if not os.path.exists(q): return (os.path.basename(p), -1, 0, None)
    x = np.asarray(Image.open(p).convert("RGB")).astype(int); y = np.asarray(Image.open(q).convert("RGB")).astype(int)
    d = np.abs(x - y).max(axis=2)
    for m in os.environ.get("MASK", "").split(): # MASK="x0,y0,x1,y1 ...": boxes that differ between two runs of the same game too
        a0, b0, a1, b1 = map(int, m.split(",")); d[b0:b1, a0:a1] = 0
    if d.max() == 0: return (os.path.basename(p), 0, 0, None)
    ys, xs = np.nonzero(d)
    return (os.path.basename(p), int((d > 0).sum()), int(d.max()), (int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())))
for part in parts:
    fs = sorted(glob.glob(R + a + "/" + part + "/*.png"))
    with ThreadPoolExecutor(6) as ex: rs = list(ex.map(one, fs))
    bad = [r for r in rs if r[1] != 0]
    print("%s: %d pictures, %d the same, %d different" % (part, len(rs), len(rs) - len(bad), len(bad)))
    for r in bad[:12]: print("   %s px %d, most %d, box %s" % r)
