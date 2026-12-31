# set 418h: X10 lighter iron, F3 fire orange -> metal yellow, D4 tail 37 -> 35 rows. Dots stay where they are. From v1-*.png / the raw cut
import numpy as np
from PIL import Image
def ramp(src, dst, stops, pick):
    v = np.asarray(Image.open(src).convert("RGBA")).copy(); m = (v[..., 3] > 0) & pick(v.astype(int)); L = v[..., :3] @ np.array([.3, .59, .11])
    u = np.unique(L[m].round()); pos = np.interp(L[m], (u.min(), u.max()), (0, len(stops) - 1)).round().astype(int)
    v[m, :3] = np.array([list(bytes.fromhex(s)) for s in stops])[pos]; Image.fromarray(v).save(dst); print(dst, "dots recoloured", int(m.sum()))
ramp("v1-X10.png", "px-X10.png", ["2b2f3d", "4f586b", "6d788c", "8f9bad", "b9c4d0", "eef3f7"], lambda v: v[..., 0] >= 0)
ramp("v1-F3.png", "px-F3.png", ["6b4a12", "a87a14", "e0b81c", "f7e02e", "fdf27a", "fffbd6"], lambda v: v[..., 0] > v[..., 2] + 30)
im = Image.open("px-D4.png")
if im.height > 35: im = im.crop((0, 0, im.width, 35)); im.crop(im.getbbox()).save("px-D4.png")
