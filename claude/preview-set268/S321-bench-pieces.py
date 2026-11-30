# set 321: key the GPT bench pieces (chatgpt.md step 3) -> S321-socket-a/b.png, S321-tray-a/b.png
import numpy as np
from PIL import Image
def key(src, dst):
    a = np.asarray(Image.open(src).convert('RGB')).astype(float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    al = 1 - np.clip(((np.minimum(r, b) - g) - 60) / 120, 0, 1)
    sp = np.clip(np.minimum(r, b) - g, 0, None) * (1 - al)      # despill r/b
    a[..., 0] -= sp; a[..., 2] -= sp
    out = np.dstack([np.clip(a, 0, 255), al * 255]).astype(np.uint8)
    im = Image.fromarray(out, 'RGBA')
    im = im.crop(Image.fromarray((al > 0.5).astype(np.uint8) * 255).getbbox())
    im.save(dst); print(dst, im.size)
for i, n in ((1, 'tray-a'), (2, 'tray-b'), (3, 'socket-a'), (4, 'socket-b')):
    key(f'S321-gpt-bench-{i}.png', f'S321-{n}.png')
