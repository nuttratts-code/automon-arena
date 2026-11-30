# set 321 note 310: before (s321hud5) / after (s321space, pattern A2) sheet. Usage: python S321-space-compare.py <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
O = 'D:/GitHub/automon-scratch/out/s302_'
SH = '/8_prepH_hybrid.png'
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', n)
FB = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
img = {k: Image.open(O + k + SH).convert('RGB') for k in ('s321hud5_pc', 's321space_pc', 's321hud5_ph', 's321space_ph')}
SPC = 1920 / 868
W, pad = 2000, 24
rows = []
regions = [  # PC crops in UI units
    ('แผงร้าน ซ้าย + การ์ดแรก', (20, 4, 400, 150)),
    ('การ์ด + ขอบขวาแผง', (480, 4, 868, 150)),
    ('แถบเผ่า + กล่องรอบ', (0, 130, 230, 480)),
    ('ม้านั่ง + ปุ่มเริ่มสู้', (230, 370, 868, 480)),
]
for nm, (x0, y0, x1, y1) in regions:
    pair = []
    for k in ('s321hud5_pc', 's321space_pc'):
        pair.append(img[k].crop((round(x0 * SPC), round(y0 * SPC), round(x1 * SPC), round(y1 * SPC))))
    rows.append((nm, pair))
for nm, k in (('ทั้งจอ PC', 'pc'), ('ทั้งจอมือถือ', 'ph')):
    rows.append((nm, [img['s321hud5_' + k], img['s321space_' + k]]))
cw = (W - 3 * pad) // 2
blocks = []
for nm, pair in rows:
    sc = min(cw / pair[0].width, 1.0 if 'ทั้งจอ' not in nm else 1.0)
    ims = [p.resize((round(p.width * sc), round(p.height * sc)), Image.LANCZOS) for p in pair]
    blocks.append((nm, ims))
notes = [
    'แพทเทิร์น A2: M ขอบจอ 12 · G ระหว่างกลุ่ม 12 · S ในกลุ่ม 6 · P ขอบในกรอบ 8 (หน่วย UI · วัดซ้ำหลังแก้ คลาด ±1)',
    'แผงร้าน: บนจอ 12 · การ์ดบน/ล่าง 7.7/7.7 · การ์ดห่าง 5.8 · เส้นแบ่ง 7.6/8.2 · การ์ดท้าย→ขอบ 8.2 · แผงอยู่กลางจอ (B2) แคบลง ~47',
    'กลุ่มซ้าย: แถวทอง บน 8.2 ล่าง 6.3 · สุ่ม↔ล็อก 6.3 · ล็อก→ขอบล่าง 7.7 · เหรียญตรงแนวตัวหนังสือปุ่ม · ไอคอนชิดขวา (คอลัมน์ไอคอนเดียวกัน)',
    'ป้าย Lv ตามขอบล่างแผง · แถบเผ่า: ชิดขอบจอ 12 · ใต้ป้าย 12 · ในแถว ซ้าย 8 ขวา 8.5 · ห่างแถว ~6.5',
    'กล่องรอบ: ซ้าย/ล่าง 12 · ของกลางกรอบ (คลาด 0.5) · ขอบใน 7.9/7.7 · ช่องรอบเส้นคั่น 5.8|5.5 · ถ้วย→หัวใจ 11.8',
    'ม้านั่ง: กลางระหว่างกล่องรอบกับเริ่มสู้ (C2: 36.1 | 36.6) · ถาด→ช่อง ~8 · ช่องห่าง 6.4 · ล่าง 11.6 · เริ่มสู้: ขวา 12 ล่าง 11.6 · ดาบ+คำอยู่กลาง (37.3 | 35.5)',
    'ยังไม่แตะ: ข้างในการ์ด (ป้ายค่า ชื่อ = ภาพวาด) · แถวปุ่มรูน/ความยาก/เมนู',
]
H = 80 + sum(34 + max(i.height for i in ims) + 16 for _, ims in blocks) + 30 * len(notes) + 30
sheet = Image.new('RGB', (W, H), (14, 16, 20))
d = ImageDraw.Draw(sheet)
d.text((pad, 16), 'set 321 · note 310 · ก่อน (ซ้าย, s321hud5) / หลัง (ขวา, แพทเทิร์น A2)', fill=(240, 240, 240), font=FB(30))
y = 70
for nm, ims in blocks:
    d.text((pad, y), nm + ' — ก่อน', fill=(255, 210, 60), font=FB(20))
    d.text((pad * 2 + cw, y), nm + ' — หลัง', fill=(90, 230, 120), font=FB(20))
    sheet.paste(ims[0], (pad, y + 30))
    sheet.paste(ims[1], (pad * 2 + cw, y + 30))
    y += 34 + max(i.height for i in ims) + 16
for i, n in enumerate(notes):
    d.text((pad, y + 30 * i), '• ' + n, fill=(240, 240, 240), font=F(19))
sheet.save(sys.argv[1])
print(sheet.size)
