# s339u-detail r4 (D4): panel frame = our card frame (card_frame_<rarity>.png) WITHOUT the name band.
# Bottom 100 rows = the top 100 rows turned 180° (top-left cut corner -> bottom-right cut corner), so the
# silver line runs round the whole panel with the card's own two cut corners. Sample only (s342h/g).
import os, sys
from PIL import Image
src = sys.argv[1] if len(sys.argv) > 1 else "data/ui_shop"
dst = os.path.join(src, "s339u4")
os.makedirs(dst, exist_ok=True)
for rk in ["mute", "r-unc", "r-rare", "r-epic", "r-legend"]:
    im = Image.open(os.path.join(src, "card_frame_%s.png" % rk)).convert("RGBA")
    w, h = im.size
    out = im.copy()
    top = im.crop((0, 0, w, 100)).rotate(180)
    out.paste(top, (0, h - 100))
    out.save(os.path.join(dst, "frame_noband_%s.png" % rk))
    band = im.crop((0, 330, w, h))   # separator + band + bottom line (name band of the card)
    band.save(os.path.join(dst, "band_%s.png" % rk))
    print(rk, im.size)
