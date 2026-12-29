# 415q: the sheets for the owner. usage: python -I q_sheet.py -> q-1-hp.jpg, q-2-slow.jpg, q-3-real.jpg
from PIL import Image, ImageDraw, ImageFont
D = "D:/GitHub/automon-scratch/s415q/"; O = "D:/GitHub/automon-arena/claude/preview-set415/q/"
F = ImageFont.truetype("C:/Windows/Fonts/tahoma.ttf", 24); f2 = ImageFont.truetype("C:/Windows/Fonts/tahoma.ttf", 18)
def strip(rows, at, out):
    w, h, k = 250, 220, 1.32; W, H = int(w * k), int(h * k); T = [1, 2, 3, 4, 5]; ms = [.12, .25, .38, .50, .62, .78]
    s = Image.new("RGB", ((W + 6) * len(T), (H + 42) * len(rows)), (24, 24, 28)); d = ImageDraw.Draw(s)
    for r, (n, txt) in enumerate(rows):
        d.text((8, r * (H + 42) + 6), txt, fill=(240, 240, 240), font=F)
        for c, i in enumerate(T):
            im = Image.open(D + "clean/%s_%d.png" % (n, i)).convert("RGB").crop((at[0] - w // 2, at[1] - 125, at[0] + w // 2, at[1] + 95))
            s.paste(im.resize((W, H), Image.LANCZOS), (c * (W + 6), r * (H + 42) + 40))
            d.text((c * (W + 6) + 6, r * (H + 42) + 40 + H - 24), "%.2f วิ" % ms[i], fill=(255, 255, 255), font=f2, stroke_width=2, stroke_fill=(0, 0, 0))
    s.save(O + out, quality=90); print(s.size)
strip([("heal_0", "ของเดิม: ฮีล (เขียว วงขึ้นจากเท้าไปหัว)"), ("hpcut_0", "B1 ลดเลือดสูงสุด: ย้อนกลับ สีตรงข้ามเป๊ะ (ชมพูม่วง)"), ("hpcut_1", "B2 ลดเลือดสูงสุด: ย้อนกลับ แดงเข้ม")], (1160, 620), "q-1-hp.jpg")
strip([("cool_0", "ของเดิม: คูลดาวน์เร็วขึ้น (ชมพู)"), ("slow_0", "C1 ช้าลง / สตัน / หยุดคูลดาวน์: ย้อนกลับ สีตรงข้ามเป๊ะ (เขียว)"), ("slow_1", "C2 ช้าลง / สตัน / หยุดคูลดาวน์: ย้อนกลับ เทาหม่น")], (771, 610), "q-2-slow.jpg")
a = Image.open(D + "real/hpcut_1_2.png").convert("RGB"); b = Image.open(D + "clean/hpcut_1_2.png").convert("RGB")
s = Image.new("RGB", (1500, 520), (24, 24, 28)); d = ImageDraw.Draw(s)
for i, (im, t) in enumerate([(a, "D1 ขึ้นพร้อมโล่ตอนเริ่มสู้"), (b, "D2 รอโล่จบก่อน (จำลองโดยซ่อนโล่)")]):
    s.paste(im.crop((1000, 520, 1500, 900)).resize((745, 566), Image.LANCZOS).crop((0, 0, 745, 480)), (i * 755, 40)); d.text((i * 755 + 8, 6), t, fill=(240, 240, 240), font=F)
s.save(O + "q-3-real.jpg", quality=90)
