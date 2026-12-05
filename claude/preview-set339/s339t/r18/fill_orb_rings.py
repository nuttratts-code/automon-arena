# Set 339u f (owner: orbs float around their spot → the faint orb rings left in the base must go). Claude's own script.
# Fills an ellipse (orb box + 5 px) per orb in card_body_spirit_base.png with a multi-scale normalised blur of the pixels
# around it (holes only; the rest of the base is untouched). Usage: python fill_orb_rings.py <spirit_rig dir>
import json, sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
d = sys.argv[1]
rig = json.load(open(f"{d}/spirit_rig.json", encoding="utf-8"))
im = Image.open(f"{d}/card_body_spirit_base.png").convert("RGBA")
a = np.asarray(im).astype(np.float64) / 255.0
H, W = a.shape[:2]
hole = np.zeros((H, W), bool)
yy, xx = np.mgrid[0:H, 0:W]
for p in rig["pieces"]:
    if p["kind"] != "orb":
        continue
    cx, cy = p["x"] + p["w"] / 2, p["y"] + p["h"] / 2
    rx, ry = p["w"] / 2 + 5, p["h"] / 2 + 5
    hole |= ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2 <= 1.0
known = (~hole) & (a[..., 3] > 0.99)
def blur(arr, r):
    return gaussian_filter(arr, r)
out = a.copy()
filled = np.zeros((H, W), bool)
for r in (3, 6, 12, 24):
    wsum = blur(known.astype(np.float64), r)
    ok = hole & ~filled & (wsum > 0.05)
    for c in range(3):
        v = blur(a[..., c] * known, r) / np.maximum(wsum, 1e-6)
        out[..., c][ok] = v[ok]
    filled |= ok
print("hole px", hole.sum(), "filled", filled.sum())
Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(f"{d}/card_body_spirit_base.png")
