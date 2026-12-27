# zza_sheet.py <out.jpg> <ms,..> <zoom> <x0,y0,x1,y1> <dir/case|label> ... : one row per case
import sys
from PIL import Image, ImageDraw, ImageFont
out, ms, z, box = sys.argv[1], sys.argv[2].split(","), float(sys.argv[3]), tuple(map(int, sys.argv[4].split(",")))
f = ImageFont.truetype("C:/Windows/Fonts/tahomabd.ttf", 18)
w, h = int((box[2]-box[0])*z), int((box[3]-box[1])*z)
rows = sys.argv[5:]
S = Image.new("RGB", (len(ms)*(w+4), len(rows)*(h+30)), (24, 24, 28)); d = ImageDraw.Draw(S)
for r, a in enumerate(rows):
    p, t = a.split("|"); d.text((6, r*(h+30)+3), t, font=f, fill="#ffd84a")
    for c, m in enumerate(ms):
        i = Image.open(f"zza/{p}/a_{m}.png").convert("RGB").crop(box).resize((w, h), Image.LANCZOS)
        S.paste(i, (c*(w+4), r*(h+30)+28)); d.text((c*(w+4)+5, r*(h+30)+30), f"{int(m):+d} ms", font=f, fill="white", stroke_width=2, stroke_fill="black")
S.save(out, quality=92); print(S.size)
