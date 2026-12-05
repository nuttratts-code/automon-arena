# Set 339t r13: crystal glint masks for the new steel "ore" card body (GPT pick 2). Claude's own script.
# python cut_ore.py  (run from the r38port worktree root)
import json, numpy as np
from PIL import Image, ImageFilter, ImageDraw
D = 'claude/preview-set339/s339t/r13/'
body = Image.open(D + 'card_body_steel_ore.png').convert('RGBA')
g = np.array(body).astype(float)
L = g[:, :, :3].mean(2)
bl = np.array(Image.fromarray(L.astype(np.uint8)).filter(ImageFilter.GaussianBlur(8))).astype(float)
w = np.clip((L - bl - 4) / 22, 0, 1) * np.clip((L - 70) / 50, 0, 1)
# r13b (owner M1: glint spilled past the crystals): no blur · shrink the shape 1 px · drop specks < 6 px (lit rock bits)
import scipy.ndimage as ndi
w = np.minimum(w, ndi.minimum_filter(w, size=3) * 0 + ndi.grey_erosion(w, size=(3, 3)))
lab, n = ndi.label(w > 0.15)
sizes = ndi.sum(np.ones_like(w), lab, range(1, n + 1))
keep = np.isin(lab, [i + 1 for i, z in enumerate(sizes) if z >= 6])
w = w * keep
BOX = [(36, 80, 66, 122), (6, 148, 58, 188), (26, 188, 96, 262), (394, 94, 446, 138),
       (356, 138, 382, 164), (382, 144, 446, 218), (384, 232, 432, 268)]
pieces = []
for i, (x0, y0, x1, y1) in enumerate(BOX):
    m = w[y0:y1, x0:x1].copy()
    # r13b: lit rock ledges under clusters 3 and 6 (not crystal) — cleared by hand-picked box-local areas
    if i == 2: m[48:, :24] = 0
    if i == 5: m[66:, :] = 0
    a = Image.fromarray((m * 255).astype(np.uint8))
    rgba = Image.merge('RGBA', [Image.new('L', a.size, 255)] * 3 + [a])
    f = 'crystal_%d.png' % (i + 1)
    rgba.save(D + f)
    pieces.append({'file': f, 'x': x0, 'y': y0, 'w': x1 - x0, 'h': y1 - y0, 'kind': 'crystal'})
json.dump({'size': [460, 364], 'base': 'card_body_steel_ore.png', 'pieces': pieces}, open(D + 'ore_rig.json', 'w'), indent=1)
# sheet: body | glint mask (all pieces) with boxes
mask = np.zeros(L.shape)
for (x0, y0, x1, y1) in BOX:
    mask[y0:y1, x0:x1] = np.maximum(mask[y0:y1, x0:x1], w[y0:y1, x0:x1])
bg = Image.new('RGBA', body.size, (40, 40, 46, 255)); bg.alpha_composite(body)
lit = np.array(bg.convert('RGB')).astype(float)
lit = np.clip(lit + mask[:, :, None] * np.array([150, 190, 255]), 0, 255).astype(np.uint8)
left = bg.convert('RGB'); right = Image.fromarray(lit); d = ImageDraw.Draw(right)
for i, (x0, y0, x1, y1) in enumerate(BOX):
    d.rectangle([x0, y0, x1, y1], outline=(255, 200, 60)); d.text((x0 + 2, y0 + 1), str(i + 1), fill=(255, 220, 90))
s = Image.new('RGB', (940, 364), (40, 40, 46)); s.paste(left, (0, 0)); s.paste(right, (480, 0))
s.resize((1880, 728), Image.LANCZOS).save(D + 's339t-r13-ore-cut-sheet.png')
