# set 339zo sheets for the owner. python s339zo_sheet.py <shots dir> <out dir> <font .ttf>
import sys
from PIL import Image, ImageDraw, ImageFont
O, D, F = sys.argv[1:4]
f = ImageFont.truetype(F, 24)
g = lambda n: Image.open(f'{O}/{n}.png').convert('RGB')
def sheet(rows, name, gap=14):  # rows = [[(label, shot, box, zoom)]]
    cells = [[(t, (lambda c: c.resize((round(c.width * z), round(c.height * z)), Image.LANCZOS))(g(n).crop(b))) for t, n, b, z in r] for r in rows]
    W = max(sum(c.width + gap for _, c in r) for r in cells) + gap
    H = sum(max(c.height for _, c in r) + 44 + gap for r in cells) + gap
    S = Image.new('RGB', (W, H), '#14181d'); d = ImageDraw.Draw(S); y = gap
    for r in cells:
        x = gap
        for t, c in r:
            d.text((x, y + 4), t, font=f, fill='#f0c860'); S.paste(c, (x, y + 44)); x += c.width + gap
        y += max(c.height for _, c in r) + 44 + gap
    S.save(f'{D}/{name}.png'); print(name, S.size)
L = [('a1', 'A1 แผ่นเข้ม ตัวหนังสือสว่าง'), ('a2', 'A2 แผ่นสีอ่อนขอบทอง (ทำใหม่)'), ('a3', 'A3 แบบเดิม หน้าต่างขาว')]
B = (230, 0, 1370, 900)
sheet([[(f'{t} · ธีมสว่าง', f'light-pop-runes-{k}', B, .72) for k, t in L],
       [(f'{t} · ธีมสว่าง', f'light-pop-shop-{k}', (230, 180, 1370, 720), .72) for k, t in L]], 's339zo-1-light-theme')
sheet([[(t, f'dark-offer-{k}', B, .72) for k, t in (('now', 'ตอนนี้ (การ์ดสว่างทะลุ)'), ('b1', 'B1 กรอบ + ปุ่มใหม่ + แก้การ์ดทะลุ'), ('b2', 'B2 แก้การ์ดทะลุอย่างเดียว'))]], 's339zo-2-rune-offer')
P = [('หน้าใส่ชื่อ', 'light-name', (440, 30, 1160, 330), 1), ('หน้าเล่นต่อ', 'light-resume', (440, 0, 1160, 290), 1),
     ('หน้าต่างเผ่าในทีม', 'dark-pop-tribes', (260, 180, 1340, 620), .68), ('หน้าต่างเผ่าเดียว', 'dark-pop-tribe', (260, 240, 1340, 560), .68),
     ('ธงเผ่า (รูน)', 'dark-flag', (220, 210, 1340, 500), .65), ('กระดานเล็กศัตรู ×1.8', 'dark-pop-diff', (290, 395, 690, 555), 1.8),
     ('หน้าจบ ตัวเด่น ×2.6', 'light-runend', (55, 340, 335, 480), 2.6)]
sheet([[(f'{t} · ตอนนี้', n + '-now', b, z), (f'{t} · C ไอคอนจริง', n + '-ic', b, z)] for t, n, b, z in P], 's339zo-3-tribe-icons')
