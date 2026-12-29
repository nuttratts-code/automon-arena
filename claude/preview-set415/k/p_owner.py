# 415p: the two sheets for the owner. usage: python p_owner.py  -> p-1-new.jpg (what is new), p-2-missing.jpg (what still has no picture)
import os
from PIL import Image, ImageDraw, ImageFont
D = "D:/GitHub/automon-scratch/s411fx/"
F = ImageFont.truetype("C:/Windows/Fonts/tahoma.ttf", 22)
def pic(n, ds):
    for d in ds:
        if os.path.exists(D + d + "/" + n): return Image.open(D + d + "/" + n).convert("RGB")
def sheet(rows, ds, out):
    W, H = 760, 428
    s = Image.new("RGB", (W * 2 + 10, (H + 34) * len(rows)), (24, 24, 28)); d = ImageDraw.Draw(s)
    for r, (c, i, txt) in enumerate(rows):
        for side in (0, 1):
            im = pic("%s_%d_x1_%d.png" % (c, side, i), ds)
            if im is None: print("missing", c, side); continue
            w, h = im.size
            s.paste(im.crop((int(w * .12), int(h * .28), int(w * .88), int(h * .88))).resize((W, H), Image.LANCZOS), (side * (W + 10), r * (H + 34) + 34))
            d.text((side * (W + 10) + 8, r * (H + 34) + 4), txt + ("  ฝั่งเรา" if side == 0 else "  ฝั่งศัตรู"), fill=(235, 235, 235), font=F)
    s.save("D:/GitHub/automon-arena/claude/preview-set415/k/" + out, quality=88)
sheet([("WY-4", 3, "A1 Swaerow: ดาเมจแถวหลัง"), ("PL-4", 2, "A1 Metehawk: ไฟแถวหลัง"), ("PL-6", 2, "A1 Crowash: ไฟทั้งเลน"), ("SF-2", 3, "B1 Fhock: ช็อตกลับไปหาผู้ตี"), ("HL-5", 3, "B1 Hedguard: ไฟกลับไปหาผู้ตี"), ("SF-6", 3, "C1 Pufferbomb: ล้มแล้วช็อตทุกตัว"), ("WY-2", 3, "D1 Pangofan: โดนตีแล้วทำดาเมจแถวกลาง")], ["ps0", "ps1"], "p-1-new.jpg")
sheet([("WN-7", 3, "Spidlood: ลดเลือดสูงสุดแถวหน้า"), ("SF-8", 3, "Onithunda: ขโมยช็อต"), ("WY-7", 3, "Ducool: ตัวเองช้าลง")], ["pg0", "pg1"], "p-2-missing.jpg")
