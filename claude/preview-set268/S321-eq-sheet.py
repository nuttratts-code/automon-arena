# set 321 note 310c: after-sheet of the equal-spacing fit. Numbers = S321-measure-tools/gaps.py on the flat-black shot
# (S321FLAT=black), drawn on the real shot. Usage: python S321-eq-sheet.py <out.png>
import sys
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, 'D:/GitHub/automon-scratch/wt268/claude/preview-set268/S321-measure-tools')
OUT = sys.argv[1]
RE = 'D:/GitHub/automon-scratch/out/s302_s321eq11_pc/8_prepH_hybrid.png'
BK = 'D:/GitHub/automon-scratch/out/s302_s321eq11_black/8_prepH_hybrid.png'
SPEC = 'D:/GitHub/automon-scratch/wt268/claude/preview-set268/S321-measure-tools/eq-spec.txt'
S = 1920 / 868
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', n)
FB = lambda n: ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', n)
GRN, YEL, WHT, CYA = (90, 230, 120), (255, 210, 60), (240, 240, 240), (90, 220, 255)
sys.argv = ['gaps', BK, SPEC]
import io, contextlib
buf = io.StringIO()
with contextlib.redirect_stdout(buf):
    exec(open('D:/GitHub/automon-scratch/wt268/claude/preview-set268/S321-measure-tools/gaps.py', encoding='utf-8').read())
M = {}
for l, sp in zip([x for x in buf.getvalue().splitlines() if '->' in x], [x.split() for x in open(SPEC, encoding='utf-8') if x.strip()]):
    p = l.split()
    M[p[0]] = (sp[1], float(sp[2]), float(p[1]), float(p[3]), float(p[5]))   # ax, at, a, b, d
re_ = Image.open(RE).convert('RGB')
def panel(box, Z):
    x0, y0, x1, y1 = box
    im = re_.crop((round(x0 * S), round(y0 * S), round(x1 * S), round(y1 * S)))
    im = im.resize((round((x1 - x0) * Z), round((y1 - y0) * Z)), Image.LANCZOS)
    return im, ImageDraw.Draw(im), (lambda x, y: ((x - x0) * Z, (y - y0) * Z))
def dim(d, T, key, size=14, side=0, label=None):
    ax, at, a, b, dv = M[key]
    col = GRN if abs(dv - (6 if key.startswith('S6') else 8)) <= 0.5 else YEL
    if ax == 'y':
        p, q = T(a, at), T(b, at)
        d.line([p, q], fill=col, width=2)
        for e in (p, q): d.line([(e[0], e[1] - 5), (e[0], e[1] + 5)], fill=col, width=2)
        tx, ty = (p[0] + q[0]) / 2, p[1] + (7 if side else -size - 8)
    else:
        p, q = T(at, a), T(at, b)
        d.line([p, q], fill=col, width=2)
        for e in (p, q): d.line([(e[0] - 5, e[1]), (e[0] + 5, e[1])], fill=col, width=2)
        tx, ty = p[0] + (8 if not side else -8), (p[1] + q[1]) / 2 - size / 2
    t = label or f'{dv:.1f}'
    f = FB(size); w = d.textlength(t, font=f)
    if ax == 'y': tx -= w / 2
    elif side: tx -= w
    d.rectangle([tx - 3, ty - 1, tx + w + 3, ty + size + 3], fill=(0, 0, 0)); d.text((tx, ty), t, fill=col, font=f)
P = []
im, d, T = panel((55, 6, 300, 132), 4.0)
for k in ('P8:plate-gold', 'S6:gold-rr', 'S6:rr-lock', 'P8:lock-plate'): dim(d, T, k)
for k in ('P8:plate-rr', 'P8:rr-text'): dim(d, T, k, side=1)
dim(d, T, 'P8:plate-lock', side=1); dim(d, T, 'P8:rr-icon'); dim(d, T, 'P8:lock-icon'); dim(d, T, 'P8:rr-gut', side=1)
dim(d, T, 'P8:gut-card1', side=1); dim(d, T, 'P8:lvL', side=1, size=12); dim(d, T, 'P8:lvR', side=1, size=12)
P.append((im, '1 · แผงร้าน กลุ่มซ้าย', ['ขอบแผง→แถวทอง 8.2 · แถวทอง→สุ่มใหม่ 5.5 · สุ่มใหม่↔ล็อก 5.8 · ล็อก→ขอบแผง 8.2',
  'ขอบแผงซ้าย→ปุ่ม 8.0 · ตัวหนังสือ 8.0 · ไอคอนสุ่ม 7.9 / กุญแจ 7.8 (E1) · ปุ่ม→เส้นแบ่ง 8.0 → การ์ด 8.1 · ป้าย Lv 8.1 / 8.1',
  'ปุ่มสูงขึ้น (D1): สุ่มใหม่ 34→35.1 · ล็อก 25→25.7']))
im, d, T = panel((270, 6, 816, 124), 2.4)
for k in ('S6:card12', 'S6:card23', 'S6:card34', 'S6:card45'): dim(d, T, k, size=13, side=1)
dim(d, T, 'P8:card5-plate', size=13, side=1); dim(d, T, 'P8:card1-top', size=13); dim(d, T, 'P8:card1-bot', size=13); dim(d, T, 'P8:card4-top', size=13); dim(d, T, 'P8:card4-bot', size=13)
P.append((im, '2 · การ์ดร้าน', ['การ์ดห่างกัน 6.1 / 6.2 / 6.1 / 6.1 · การ์ด→ขอบแผง บน 7.9 ล่าง 7.9–8.3 · การ์ดท้าย→ขอบ 7.9', 'แผงอยู่กลางจอ (คลาด 0.2)']))
im, d, T = panel((4, 120, 80, 322), 3.4)
for k in ('S6:tribe12', 'S6:div-above', 'S6:div-below', 'S6:tribe34', 'S6:tribe45'): dim(d, T, k, size=12)
dim(d, T, 'P8:trOnL', size=12, side=1); dim(d, T, 'P8:trOnR', size=12, side=1); dim(d, T, 'P8:trOffR', size=12, side=1)
P.append((im, '3 · แถบเผ่า', ['แถวห่างกัน 5.9 / 6.0 / 6.0 · เพชรคั่น 6.1 / 6.2', 'ในแถว ซ้าย 8.2 · ขวา 8.1 (เลข 2) / 7.9 (เลข 1)', 'ใต้ป้าย Lv 11.7 · ชิดจอซ้าย 12.3']))
im, d, T = panel((4, 418, 206, 476), 3.4)
dim(d, T, 'P8:rbL', side=1); dim(d, T, 'P8:rbR', side=1)
P.append((im, '4 · กล่องรอบ', ['ขอบใน ซ้าย 8.0 · ขวา 8.0 (เดิม 9.0 / 9.3)', 'ชิดจอซ้าย 12.3 · ล่าง 11.7']))
im, d, T = panel((228, 376, 670, 476), 2.0)
for k in ('S6:sock12', 'S6:sock23', 'S6:sock34', 'S6:sock45', 'S6:sock56'): dim(d, T, k, size=13, side=1)
dim(d, T, 'P8:tray-s1', size=13); dim(d, T, 'P8:s6-tray', size=13); dim(d, T, 'P8:tray-top', size=13); dim(d, T, 'P8:tray-bot', size=13)
P.append((im, '5 · ม้านั่ง', ['ช่องห่างกัน 6.1 / 6.1 / 6.0 / 6.1 / 6.1 · ถาด→ช่อง 8.1 / 8.1 / 8.3 / 8.1', 'ถาดลงมาชิดขอบล่าง 12.5 (เดิม 13.9) · อยู่กลางระหว่างกล่องรอบกับปุ่มเริ่มสู้']))
im = re_.resize((868 * 1, 480 * 1), Image.LANCZOS); d = ImageDraw.Draw(im)
P.append((im, '6 · ทั้งจอ PC', ['ขอบจอ: บน 12.2 · ซ้าย 12.3 · ขวา 12.5 · ล่าง 11.6–12.5', 'ทุกจุด 41 จุด ตรงแพทเทิร์น A2 (คลาดไม่เกิน 0.5)']))
W = 1500; GAP = 24
fh = FB(26); fs = FB(17); fb = F(15)
rows = []; cur = []; cw = 0
for pi in P:
    w = pi[0].width
    if cur and cw + w + GAP > W - 32: rows.append(cur); cur = []; cw = 0
    cur.append(pi); cw += w + GAP
rows.append(cur)
H = 70 + sum(max(p[0].height for p in r) + 40 + 22 * max(len(p[2]) for p in r) + 30 for r in rows) + 60
out = Image.new('RGB', (W, H), (14, 16, 20)); d = ImageDraw.Draw(out)
d.text((20, 18), 'set 321 · note 310c · ระยะเท่ากันทุกจุด (A2: ขอบจอ 12 · ในกลุ่ม 6 · ขอบใน 8) · หน่วย UI', fill=WHT, font=fh)
y = 70
for r in rows:
    x = 20; rh = 0
    for im, title, lines in r:
        d.text((x, y), title, fill=YEL, font=fs)
        out.paste(im, (x, y + 26))
        ty = y + 32 + im.height
        for ln in lines:
            d.text((x, ty), '• ' + ln, fill=WHT, font=fb); ty += 22
        x += im.width + GAP; rh = max(rh, ty - y)
    y += rh + 30
d.text((20, y), 'วิธีวัดใหม่: ถ่าย UI บนพื้นดำเรียบ (ไม่มีฉากหลังหลอกตา) · ขอบ = เส้นกรอบสีอ่อนเส้นหลัก ไม่นับเงาดำรอบนอก · เลขเขียว = ตรงแพทเทิร์น', fill=CYA, font=fb)
out.save(OUT); print(OUT, out.size)
