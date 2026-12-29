# 415s: the sheet for the owner. usage: python -I s_sheet.py  -> s-1-opening.jpg (shots: s_run.sh run1 / r0 / r1 / lb1)
from PIL import Image, ImageDraw, ImageFont
D = "D:/GitHub/automon-scratch/s415s/"
F = ImageFont.truetype("C:/Windows/Fonts/tahoma.ttf", 24)
L = [("run1/mix_x1_b0_1", "1 เผ่า: เกราะเหล็กกล้าทั้งสองฝั่ง"), ("run1/mix_x1_b1_1", "2 อาหาร: ตัวที่ได้โล่ขึ้นโล่ก่อน ตัวอื่นโดนดีบัฟเลย"),
     ("run1/mix_x1_b2_1", "2 อาหาร (ต่อ): ดีบัฟของตัวที่ได้โล่"), ("run1/mix_x1_b3_1", "3 สกิลตอนเริ่ม: Spidlood ลดเลือดสูงสุด"),
     ("r1/ruleB2_slow_1", "บอส B2 ห้ามใช้สกิล"), ("r0/ruleB4_slow_1", "บอส B4 มึน"), ("lb1/B5_0_slow_1", "บอส B5 คูลดาวน์หยุดทั้งทีม"), ("run1/bolt_x1_b1_1", "3 สกิลตอนเริ่ม: Pufferbomb ล้มแล้วช็อต")]
W, H = 900, 428
s = Image.new("RGB", (W * 2 + 10, (H + 38) * 4), (24, 24, 28)); d = ImageDraw.Draw(s)
for i, (f, t) in enumerate(L):
    x, y = (i % 2) * (W + 10), (i // 2) * (H + 38)
    s.paste(Image.open(D + f + ".png").convert("RGB").crop((150, 290, 1770, 1061)).resize((W, H), Image.LANCZOS), (x, y + 38))
    d.text((x + 8, y + 4), t, fill=(235, 235, 235), font=F)
s.save("D:/GitHub/automon-arena/claude/preview-set415/s/s-1-opening.jpg", quality=88)
