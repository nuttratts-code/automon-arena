# set 339u fiend e (owner: GPT v2 · F1 tint dark violet + pink rim · G "float + swirl like smoke" · H1 keep sparks)
# base = GPT v2A fitted to the card body shape (old body alpha, rows >= 344 cleared) · smoke = v2B keyed on green,
# tinted, cut into one piece per streak group (connected parts) with padding for the swirl.
import json, numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage
R21 = 'D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r21/'
OD = 'D:/GitHub/automon-scratch/r38port/godot/tools/card3d_test/fiend_rig/'
OLD = 'D:/GitHub/automon-scratch/r38port/godot/data/ui_shop/card_body_fiend.png'
W, H = 460, 364
old = np.asarray(Image.open(OLD).convert('RGBA').resize((W, H), Image.LANCZOS)).astype(np.float32)
A = np.asarray(Image.open(R21 + 's339u-fiend-gpt-v2A.png').convert('RGB').resize((W, H), Image.LANCZOS)).astype(np.float32)
base = np.dstack([A, old[..., 3]]); base[344:, :, 3] = 0
Image.fromarray(base.clip(0, 255).astype(np.uint8), 'RGBA').save(OD + 'card_body_fiend_base.png')
# smoke: key at full size, then downscale premultiplied
B = np.asarray(Image.open(R21 + 's339u-fiend-gpt-v2B.png').convert('RGB')).astype(np.float32)
ge = B[..., 1] - np.maximum(B[..., 0], B[..., 2])
al = np.clip(1 - (ge - 20) / 120, 0, 1)
L = (np.maximum(B[..., 0], B[..., 2]) / 255) ** 1.2  # brightness without the green
dark = np.array([46, 14, 58], np.float32); pink = np.array([255, 120, 190], np.float32)
k = np.clip((L - 0.25) / 0.6, 0, 1)[..., None]
rgb = dark * (1 - k) + pink * k
pm = np.dstack([rgb * al[..., None], al * 255])
small = np.asarray(Image.fromarray(pm.clip(0, 255).astype(np.uint8), 'RGBA').resize((W, H), Image.LANCZOS)).astype(np.float32)
a = small[..., 3] / 255
col = np.where(a[..., None] > 0.004, small[..., :3] / np.maximum(a[..., None], 1e-3), 0)
sm = np.dstack([col.clip(0, 255), small[..., 3]])
sm[a < 0.03, 3] = 0
# fiend f (owner I1 J1: "too sharp, make it hazy"): per streak group: soft edge (blur 1.2) at 0.6 opacity + wide faint
# haze (blur 7, 0.45) in dark violet; groups found on the sharp alpha so the 6 streaks still move on their own
def gb(x, r): return np.asarray(Image.fromarray((x.clip(0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r))).astype(np.float32) / 255
def soften(rgbp, a0):
    a_s = gb(a0, 1.2) * 0.6
    af = 1 - (1 - a_s) * (1 - gb(a0, 7) * 0.45)
    cs = np.stack([gb(rgbp[..., c] / 255 * a0, 1.2) for c in range(3)], -1) / np.maximum(gb(a0, 1.2)[..., None], 1e-3) * 255
    mw = (a_s / np.maximum(af, 1e-3))[..., None]
    return np.dstack([(cs * mw + np.array([70, 22, 80], np.float32) * (1 - mw)).clip(0, 255), af * 255])
# streak groups = connected parts of the (slightly grown) alpha
lab, n = ndimage.label(ndimage.binary_dilation(a > 0.05, iterations=3))
pieces = []; P = 24
for i, sl in enumerate(ndimage.find_objects(lab), 1):
    ys, xs = sl
    if (ys.stop - ys.start) * (xs.stop - xs.start) < 300: continue
    y0, y1 = max(ys.start - P, 0), min(ys.stop + P, H); x0, x1 = max(xs.start - P, 0), min(xs.stop + P, W)
    m = (lab[y0:y1, x0:x1] == i)
    cut = soften(sm[y0:y1, x0:x1, :3], np.where(m, sm[y0:y1, x0:x1, 3] / 255, 0))
    f = 'fiend_streak_%d.png' % len(pieces)
    Image.fromarray(cut.clip(0, 255).astype(np.uint8), 'RGBA').save(OD + f)
    pieces.append({'file': f, 'x': int(x0), 'y': int(y0), 'w': int(x1 - x0), 'h': int(y1 - y0), 'kind': 'streak'})
json.dump({'size': [W, H], 'source': 'GPT v2 (r21, set 339u fiend d)', 'base': 'card_body_fiend_base.png', 'pieces': pieces}, open(OD + 'fiend_rig.json', 'w'), indent=1)
# check sheet: base · base + streaks
c = Image.fromarray(base.clip(0, 255).astype(np.uint8), 'RGBA'); c2 = c.copy()
for p in pieces: c2.alpha_composite(Image.open(OD + p['file']), (p['x'], p['y']))
S = Image.new('RGBA', (W * 2 + 10, H), (24, 24, 30, 255)); S.alpha_composite(c, (0, 0)); S.alpha_composite(c2, (W + 10, 0))
S.save('D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r22/s339u-fiend-f-cut.png')
print(len(pieces), [(p['x'], p['y'], p['w'], p['h']) for p in pieces])
