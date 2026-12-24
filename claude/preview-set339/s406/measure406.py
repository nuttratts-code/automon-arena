# set 406: how much shadow lies on the creatures? python -I measure406.py <out folder of shadow406.gd> [<older out folder>]
# with an older folder: also checks that the creatures themselves look the same (shots without shadow)
import json, os, sys
import numpy as np
from PIL import Image

out, old = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None


def load(folder, pose, n, x):
    return np.asarray(Image.open(os.path.join(folder, f"{pose}_{n}_{x}.png")).convert("RGB")).astype(int)


for pose in ("battle", "prep1", "prep3", "prep"):
    if not os.path.exists(os.path.join(out, pose + ".json")):
        continue
    info = json.load(open(os.path.join(out, pose + ".json")))
    rows, ground, look, on = [], [], 0, 0
    for n in sorted({i[0] for i in info}):
        a, b, c = (load(out, pose, n, x) for x in "ABC")
        body = np.abs(b - c).sum(2) > 24
        shade = np.abs(a - b).sum(2) > 12
        on += int((body & shade).sum())
        if old:
            d = np.abs(b - load(old, pose, n, "B")).sum(2)
            solid = body.copy()
            for ax in (0, 1):  # inside the body only: grass behind the edge moves between runs
                solid &= np.roll(body, 2, ax) & np.roll(body, -2, ax)
            look = max(look, int(np.percentile(d[solid], 99.9)))
        for _, cid, form, x, y in (i for i in info if i[0] == n):
            x0, x1, y0, y1 = int(x - 95), int(x + 95), int(y - 190), int(y + 60)
            sl = (slice(max(0, y0), y1), slice(max(0, x0), x1))
            legs = body[sl].copy()
            ys = np.where(legs.any(1))[0]
            legs[: ys[-1] - int((ys[-1] - ys[0] + 1) * 0.25)] = False
            rows.append((100 * (legs & shade[sl]).sum() / legs.sum(), cid, form))
            ground.append(((shade[sl] & ~body[sl]).sum(), cid, form))
    rows.sort(reverse=True)
    print(f"{pose}: {len(rows)} pictures · creature pixels under shadow: {on} · shadow on the leg zone >= 5 %: {sum(r[0] >= 5 for r in rows)} · worst "
          + ", ".join(f"{c} f{f} {p:.1f}%" for p, c, f in rows[:3])
          + f" · least shadow on the ground: {min(ground)[0]} px ({min(ground)[1]} f{min(ground)[2]})"
          + (f" · creature look, 99.9 % of pixels differ by <= {look} of 765" if old else ""))
