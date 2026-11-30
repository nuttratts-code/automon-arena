# set 321 round b: open padlock = variant 1 (shackle raised straight), owner: open state clearer (A1 = raise more, 3 levels)
# + the free right-leg end rounded (was a flat cut). Uses the same pieces as S321-lock-open.py.
# usage: python S321-lock-open-b.py <g286>  -> S321-lock1-<a|b|c>.png + sheet S321-lock-open-b-sheet.png
import sys, math
from PIL import Image, ImageDraw, ImageFont
g = sys.argv[1]; here = __file__.rsplit('/', 1)[0] if '/' in __file__ else '.'
im = Image.open(f'{g}/ui_r48/icon_lock.png').convert('RGBA'); W, H = im.size
BT = 51
sh = im.crop((0, 0, W, BT)); body = im.crop((0, BT, W, H)); a = im.split()[3]
def legs(row):
    xs = [x for x in range(W) if a.getpixel((x, row)) > 128]; mid = W // 2
    return [x for x in xs if x < mid], [x for x in xs if x >= mid]
LL, RL = legs(BT - 2)
for y in range(44, BT):
    for x in range(W):
        if max(LL) < x < min(RL) or (not (min(LL) <= x <= max(LL) or min(RL) <= x <= max(RL)) and a.getpixel((x, y)) < 200): sh.putpixel((x, y), (0, 0, 0, 0))
def strip(xr, n):
    x0, x1 = min(xr) - 1, max(xr) + 2
    row = im.crop((x0, BT - 2, x1, BT - 1)); s = Image.new('RGBA', (x1 - x0, n))
    for y in range(n): s.paste(row, (0, y))
    return s, x0
def cap(xr):                               # rounded end, drawn 4x and scaled down: leg row shading + lower half-ellipse mask + dark rim
    x0, x1 = min(xr), max(xr) + 1; w = x1 - x0; hc = round(w * 0.5); U = 4   # opaque leg width only (no fringe) -> no bulge at the join
    row = im.crop((x0, BT - 2, x1, BT - 1)).resize((w * U, 1), Image.LANCZOS)
    base = Image.new('RGBA', (w * U, hc * U))
    for y in range(hc * U):
        d = 1.0 - 0.25 * (y / (hc * U))   # a little darker towards the tip (round)
        base.paste(Image.eval(row, lambda v, d=d: int(v * d)), (0, y))
    base.putalpha(255)
    rim = row.getpixel((1 * U, 0)); rim = (rim[0], rim[1], rim[2], 255) if sum(rim[:3]) < 200 else (26, 14, 4, 255)
    ImageDraw.Draw(base).ellipse((0, -hc * U, w * U - 1, hc * U - 1), outline=rim, width=int(1.6 * U))
    m = Image.new('L', base.size, 0); ImageDraw.Draw(m).ellipse((0, -hc * U, w * U - 1, hc * U - 1), fill=255)
    base.putalpha(m)
    return base.resize((w, hc), Image.LANCZOS), x0
def make(R, gap):
    c = Image.new('RGBA', (W, H + R)); c.alpha_composite(sh, (0, 0))
    s, x0 = strip(LL, R + 2); c.alpha_composite(s, (x0, BT - 2))
    s, x0 = strip(RL, R + 2 - gap - 1); c.alpha_composite(s, (x0, BT - 2))
    cp, x0 = cap(RL); c.alpha_composite(cp, (x0, BT + R - gap - 1))
    c.alpha_composite(body, (0, BT + R)); return c
vs = [('เดิม (ปิด)', im), ('1 รอบก่อน', make(16, 7)), ('1ก สูงขึ้น', make(24, 12)), ('1ข สูงอีก', make(32, 17)), ('1ค สูงสุด', make(40, 22))]
for k, (_, v) in zip('abc', vs[2:]): v.save(f'{here}/S321-lock1-{k}.png')
btn = Image.open(f'{g}/ui_r48/btn_lock.png').convert('RGBA')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 24); fs = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
CW, BIG = 290, 260
S = Image.new('RGB', (CW * len(vs), 770), (24, 26, 30)); d = ImageDraw.Draw(S)
for i, (t, v) in enumerate(vs):
    x = i * CW; d.text((x + 14, 10), t, font=f, fill=(240, 230, 200))
    k = BIG / (H + 40); vb = v.resize((round(v.size[0] * k), round(v.size[1] * k)), Image.LANCZOS)
    S.paste(vb, (x + (CW - vb.size[0]) // 2, 50 + BIG - vb.size[1]), vb)
    bw = 260; b = btn.resize((bw, round(btn.size[1] * bw / btn.size[0])), Image.LANCZOS)
    ih = round(28 * v.size[1] / H); ic = v.resize((round(v.size[0] * ih / v.size[1]), ih), Image.LANCZOS)   # same body size on the button
    bb = Image.new('RGBA', (bw, b.size[1] + 20)); bb.alpha_composite(b, (0, 20)); bb.alpha_composite(ic, (bw - 50 - ic.size[0] // 2, 20 + (b.size[1] + 28) // 2 - ih))
    S.paste(bb, (x + 15, 350), bb); d.text((x + 14, 350 + bb.size[1] + 10), 'ขนาดจริงบนปุ่ม (PC)', font=fs, fill=(170, 170, 160))
    z = v.crop((62, 40, W, v.size[1] - 55)); z = z.resize((z.size[0] * 4, z.size[1] * 4), Image.NEAREST)
    zb = Image.new('RGBA', z.size, (24, 26, 30, 255)); zb.alpha_composite(z); zb.thumbnail((CW - 30, 270))
    S.paste(zb.convert('RGB'), (x + 15, 455)); d.text((x + 14, 735), 'ซูมห่วงขวา', font=fs, fill=(170, 170, 160))
S.save(f'{here}/S321-lock-open-b-sheet.png'); print('ok', [v.size for _, v in vs])
