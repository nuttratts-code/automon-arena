# set 339u fiend c (owner B1 C1): test copy only — remove leftover smoke ghosts behind the cut pieces
# (normalised blur of the base) + lift the pink behind each smoke piece so the dark smoke reads.
import json, sys, numpy as np
from PIL import Image, ImageFilter
D = sys.argv[1]  # godot/tools/card3d_test/fiend_rig
rig = json.load(open(f'{D}/fiend_rig.json'))
base = Image.open(f'{D}/card_body_fiend_base.png').convert('RGBA')
a = np.asarray(base).astype(np.float32) / 255
H, W = a.shape[:2]
yy, xx = np.mgrid[0:H, 0:W]
mask = np.zeros((H, W), np.float32)   # 1 = ghost area to refill
glow = np.zeros((H, W), np.float32)
for p in rig['pieces']:
    x0, y0, w, h = p['x'], p['y'], p['w'], p['h']
    m = (xx >= x0 - 8) & (xx < x0 + w + 8) & (yy >= y0 - 8) & (yy < min(y0 + h + 8, 330))
    mask[m] = 1
    cx, cy = x0 + w / 2, y0 + h * 0.55
    rx, ry = w * 0.75 + 20, h * 0.6 + 20
    r2 = ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2
    g = np.exp(-4.6 * r2); g = np.clip((g - np.exp(-4.6)) / (1 - np.exp(-4.6)), 0, 1)  # Gaussian to 0 at edge
    glow = np.maximum(glow, g)
# soft mask edge; refill = heavy blur of the base itself (keeps local brightness, drops the ghost shapes)
mk = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(14))
mask_s = np.asarray(mk).astype(np.float32) / 255
bl = np.asarray(base.filter(ImageFilter.GaussianBlur(22))).astype(np.float32)[..., :3] / 255
rgb = a[..., :3] * (1 - mask_s[..., None]) + bl * mask_s[..., None]
# lift: screen with fiend pink
pink = np.array([0.93, 0.42, 0.68], np.float32)
k = 0.32 * glow[..., None]
rgb = 1 - (1 - rgb) * (1 - pink * k)
out = np.concatenate([rgb, a[..., 3:]], -1)
Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA').save(f'{D}/card_body_fiend_base.png')
print('ok', int(mask.sum()), 'px refilled')
