# set 416d: reads the csv of p_all.gd: python p_all.py [min ms] <csv> [csv ...] ; several runs of one part = the middle of their worst pictures
# per thing done: pictures a second, how many pictures missed one refresh (> 16.7 ms, V-Sync off) or more (> 33 ms), the worst, and when it came
import sys, os, statistics as st
V = "V" in os.environ # V=1: a run with V-Sync on: missed one refresh = > 25 ms, two or more = > 42 ms
LO, HI = (25, 42) if V else (16.7, 33.3)
from collections import OrderedDict
mn = float(sys.argv[1]); runs = []
for f in sys.argv[2:]:
    d = OrderedDict()
    for l in open(f, encoding="utf-8"):
        p = l.rstrip("\n").split(";")
        d.setdefault(p[0], []).append([float(x) for x in p[1:]])
    runs.append(d)
names = list(OrderedDict((k, 0) for d in runs for k in d))
print("%-46s %4s %5s %5s %s" % ("what", "fps", ">%d" % LO, ">%d" % HI, "worst of each run: ms (scr/draw/rest) @ms after the start of it"))
for n in names:
    ds = [d[n] for d in runs if n in d]
    w = [max(d, key=lambda r: r[0]) for d in ds]
    if st.median([x[0] for x in w]) < mn: continue
    al = [r for d in ds for r in d]
    print("%-46s %4.0f %5.1f %5.1f %s" % (n[:46], 1000 * len(al) / sum(r[0] for r in al), sum(r[0] > LO for r in al) / len(ds), sum(r[0] > HI for r in al) / len(ds),
          "  ".join("%.0f (%.0f/%.0f/%.0f) @%.0f" % (x[0], x[1], x[2], x[3], x[4]) for x in w)))
