# set 321: bench socket sample sheet — target crop vs ours now (PIL only)
import sys
from PIL import Image, ImageDraw, ImageFont
T = Image.open('D:/GitHub/automon-arena/claude/preview-set301/S301-owner-target.webp').convert('RGB')
O = Image.open('D:/GitHub/automon-scratch/out/s302_s307z3_pc/8_prepH_hybrid.png').convert('RGB')
sx, sy = T.size[0] / 1400, T.size[1] / 788
tb = T.crop((int(440 * sx), int(640 * sy), int(1122 * sx), int(758 * sy)))
ox = O.size[0] / 1400
ob = O.crop((int(415 * ox), int(633 * ox), int(1108 * ox), int(765 * ox)))
tz = T.crop((int(440 * sx), int(640 * sy), int(668 * sx), int(758 * sy)))
oz = O.crop((int(415 * ox), int(633 * ox), int(650 * ox), int(765 * ox)))
W = 1500
def fitw(im, w): return im.resize((w, int(im.size[1] * w / im.size[0])), Image.LANCZOS)
rows = [("เป้า (ภาพของเจ้าของ) — ม้านั่งทั้งแถว", fitw(tb, W - 40)), ("ของเราตอนนี้ (r47 วาดด้วยโค้ด)", fitw(ob, W - 40)),
        ("ซูม 2 ช่องแรก: เป้า | ของเรา", None)]
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
zt, zo = fitw(tz, 720), fitw(oz, 720)
H = 20 + sum(r[1].size[1] + 50 for r in rows[:2]) + 50 + max(zt.size[1], zo.size[1]) + 20
S = Image.new('RGB', (W, H), (24, 26, 30)); d = ImageDraw.Draw(S); y = 20
for t, im in rows[:2]:
    d.text((20, y), t, font=f, fill=(240, 230, 200)); y += 40; S.paste(im, (20, y)); y += im.size[1] + 10
d.text((20, y), rows[2][0], font=f, fill=(240, 230, 200)); y += 40
S.paste(zt, (20, y)); S.paste(zo, (W - 20 - zo.size[0], y))
S.save(sys.argv[1] if len(sys.argv) > 1 else 'S321-bench-sample.png')
