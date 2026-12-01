# set 329 K1/L2: thicken the card frame edge + band top line INWARD (picture hole only) by N 3x3 steps; new pixels take the brightest neighbour (= edge/line colour)
import sys, numpy as np
from PIL import Image, ImageFilter
from collections import deque
SRC, OUT, N = sys.argv[1].rstrip('/') + '/', sys.argv[2].rstrip('/') + '/', int(sys.argv[3])
for n in ["mute", "r-unc", "r-rare", "r-epic", "r-legend"]:
    im = Image.open(SRC + 'card_frame_%s.png' % n).convert('RGBA')
    a = np.array(im); h, w = a.shape[:2]
    hole = np.zeros((h, w), bool); q = deque([(h // 3, w // 2)])
    while q:
        y, x = q.popleft()
        if 0 <= y < h and 0 <= x < w and not hole[y, x] and a[y, x, 3] < 128:
            hole[y, x] = True; q.extend([(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)])
    ring = np.zeros((h, w), bool)  # original opaque pixels right next to the hole (GPT's dark inner line) → recoloured too
    hb = Image.fromarray((hole * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))
    ring = (np.array(hb) > 0) & ~hole & (a[..., 3] >= 128)
    strip = a[h // 4:h // 2, 0:8].reshape(-1, 4); strip = strip[strip[:, 3] >= 250]; col = strip[np.argmax(strip[:, :3].astype(int).sum(1)), :3]  # brightest left-edge colour
    for _ in range(N):
        img = Image.fromarray(a)
        rgbm = [np.array(img.getchannel(c).filter(ImageFilter.MaxFilter(3))) for c in "RGB"]
        alm = np.array(img.getchannel('A').filter(ImageFilter.MaxFilter(3)))
        grow = hole & (a[..., 3] < 128) & (alm >= 128)
        # colour from opaque neighbours only: brightest opaque neighbour approximated by max over masked rgb
        op = Image.fromarray(np.where(a[..., 3:4] >= 128, a[..., :3], 0).astype(np.uint8))
        mx = np.array(op.filter(ImageFilter.MaxFilter(3)))
        a[grow, :3] = mx[grow]; a[grow, 3] = 255
        hole &= ~grow
    grown = (a[..., 3] == 255) & ~(np.array(Image.open(SRC + 'card_frame_%s.png' % n).convert('RGBA'))[..., 3] >= 128)
    a[(grown | ring), :3] = col
    Image.fromarray(a).save(OUT + 'card_frame_%s.png' % n)
print('ok', N)
