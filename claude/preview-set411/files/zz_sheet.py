# set 411zz: old (out411zy) above new (out411zz), hub clips
import glob, sys
from PIL import Image, ImageDraw, ImageFont, ImageChops
B = "D:/GitHub/automon-scratch/vfxhub/"
f = ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", 20)
def fr(o, n, k):
    fs = sorted(glob.glob(f"{B}{o}/{n}/arena_*.webp")); return Image.open(fs[round(k * (len(fs) - 1))]).convert("RGB")
def sheet(cols, out, box, z):
    w, h = int((box[2]-box[0])*z), int((box[3]-box[1])*z)
    S = Image.new("RGB", (len(cols)*(w+6), 2*(h+32)), (24, 24, 28)); d = ImageDraw.Draw(S)
    for c, (n, k, t) in enumerate(cols):
        for r, (o, l) in enumerate((("out411zy", "เก่า"), ("out411zz", "ใหม่"))):
            S.paste(fr(o, n, k).crop(box).resize((w, h), Image.LANCZOS), (c*(w+6), r*(h+32)+30))
            d.text((c*(w+6)+6, r*(h+32)+2), f"{l} · {t}", font=f, fill="white" if r == 0 else "#ffd84a")
    S.save(out, quality=92); print(S.size)
P = "D:/GitHub/automon-scratch/s411fx/zz/"
sheet([("buff_armor", .35, "บัฟเกราะ"), ("buff_burn", .5, "บัฟเผา"), ("shield", .35, "โล่"), ("heal", .65, "ฮีล"), ("revive", .35, "ชุบชีวิต")], P+"r52-one-middle.jpg", (105, 85, 345, 280), 1.7)
b3 = (500, 380, 800, 640)
sheet([("fire3", .1, "ไฟ 3"), ("fire3", .35, "ไฟ 3"), ("fire3", .6, "ไฟ 3"), ("bolt3", .22, "สายฟ้า 3"), ("bolt3", .36, "สายฟ้า 3"), ("bolt3", .6, "สายฟ้า 3")], P+"r52-fire-bolt.jpg", b3, 1.2)
for n in ("hit1", "hit5", "skill_ring", "bolt_tick"):
    a, b = (sorted(glob.glob(f"{B}{o}/{n}/plain_*.webp")) for o in ("out411zy", "out411zz"))
    print(n, "frames that differ", sum(ImageChops.difference(Image.open(x).convert("RGB"), Image.open(y).convert("RGB")).getbbox() is not None for x, y in zip(a, b)), "of", len(a), len(b))
