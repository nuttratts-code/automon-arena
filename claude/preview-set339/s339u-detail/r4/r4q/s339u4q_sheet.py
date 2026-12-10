# s339u-detail r4q (owner C1): B1 badge — PIL mock (r4p, panel still at the r4o rise) | real Godot (r4q, panel up 6.13 UI)
# whole panel ×1 side by side + the badge ×4 (nearest) side by side, per screen size and state.
import re, sys
from PIL import Image, ImageDraw, ImageFont
S = 'D:/GitHub/automon-scratch/s342h/'
P = 'D:/GitHub/automon-scratch/main/claude/preview-set339/s339u-detail/r4/r4p/'
OUT = sys.argv[1]
F = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 16)
def geo(log, case):
    for ln in open(log, encoding='utf-8', errors='ignore'):
        if ln.startswith(f'S339U4O_GEO {case} '):
            po = [float(v) for v in re.search(r'panel_px_origin=\(([^)]*)\)', ln).group(1).split(',')]
            ps = [float(v) for v in re.search(r'panel_px_scale=\(([^)]*)\)', ln).group(1).split(',')]
            sz = [float(v) for v in re.search(r'panel_ui=\[P: \([^)]*\), S: \(([^)]*)\)\]', ln).group(1).split(',')]
            s = float(re.search(r'"s": ([0-9.e-]+)', ln).group(1)); t = float(re.search(r'"t": ([0-9.e-]+)', ln).group(1))
            return po, ps, sz, s, t
for R in ['1920x1061', '1600x900']:
    for case in ['1_board1', '3_hl5']:
        mk = Image.open(f'{P}s339u4p-{R}-{case}-B1.png').convert('RGB')
        rl = Image.open(f'{S}out_s339u4q_b/c{R}_{case}.png').convert('RGB')
        po0, ps, sz0, s, t = geo(f'{S}s339u4o_check_{R}.log', case)
        po1, _, sz1, _, _ = geo(f'{S}s339u4q_check_{R}.log', case)
        def bxy(po, sz): return round(po[0] + (sz[0] / 2 - s / 2) * ps[0]), round(po[1] + (t / 2 - s / 2) * ps[1])
        b0, b1 = bxy(po0, sz0), bxy(po1, sz1)
        x0 = int(po1[0]) - 12; x1 = int(po1[0] + sz1[0] * ps[0]) + 12
        y0 = b1[1] - 14; y1 = int(po1[1] + sz1[1] * ps[1]) + 12
        pw, ph = x1 - x0, y1 - y0
        bw = int(s * ps[0]) + 24; Z = 4
        W = 2 * pw + 30; H = 30 + ph + 40 + bw * Z + 20
        sh = Image.new('RGB', (W, H), (24, 26, 30)); d = ImageDraw.Draw(sh)
        d.text((10, 6), f'{R} · {case} · ซ้าย = ภาพจำลอง B1 (r4p, แผงยังอยู่ระดับ r4o) · ขวา = ของจริงใน Godot (r4q, แผงขึ้น 6.13 UI)', fill=(230, 230, 230), font=F)
        sh.paste(mk.crop((x0, y0, x1, y1)), (10, 30)); sh.paste(rl.crop((x0, y0, x1, y1)), (20 + pw, 30))
        y = 30 + ph + 10
        d.text((10, y), f'ป้าย ×{Z} (ตัดรอบป้ายของแต่ละภาพ)', fill=(255, 220, 120), font=F)
        for i, (im, b) in enumerate([(mk, b0), (rl, b1)]):
            c = im.crop((b[0] - 12, b[1] - 12, b[0] - 12 + bw, b[1] - 12 + bw)).resize((bw * Z, bw * Z), Image.NEAREST)
            sh.paste(c, (10 + i * (pw + 10), y + 26))
        sh.save(f'{OUT}/s339u4q-{R}-{case}-mock-vs-real.png'); print(R, case, sh.size, 'badge mock', b0, 'real', b1)
