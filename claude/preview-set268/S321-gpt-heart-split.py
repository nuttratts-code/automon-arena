# set 321 note 305: key GPT pair 1 (trophy left, heart right, magenta) per chatgpt.md §3, split, crop, 128 px tall
# usage (run inside claude/preview-set268): python S321-gpt-heart-split.py <g286>  -> <g286>/ui_r48/icon_trophy.png + icon_heart.png
import sys
import numpy as np
from PIL import Image
g = sys.argv[1]
def key(im):
    a = np.asarray(im.convert('RGB')).astype(np.float32); r, gg, b = a[..., 0], a[..., 1], a[..., 2]
    al = 1 - np.clip(((np.minimum(r, b) - gg) - 60) / 120, 0, 1)
    sp = np.maximum(0, np.minimum(r, b) - gg) * (1 - al)     # despill r/b on the soft edge
    out = np.dstack([np.clip(r - sp, 0, 255), gg, np.clip(b - sp, 0, 255), al * 255]).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')
k = key(Image.open('S321-gpt-heart-1.png')); W, H = k.size
for nm, box in (('trophy', (0, 0, W // 2, H)), ('heart', (W // 2, 0, W, H))):
    p = k.crop(box); p = p.crop(p.getchannel('A').point(lambda v: 255 if v > 20 else 0).getbbox())
    raw = p.size
    p = p.resize((round(p.size[0] * 128 / p.size[1]), 128), Image.LANCZOS)
    p.save(f'{g}/ui_r48/icon_{nm}.png'); p.save(f'S321-icon_{nm}.png'); print(nm, raw, '->', p.size)
