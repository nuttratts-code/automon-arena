# set 321: open padlock made from the existing painted icon_lock.png (owner: bend the one we have; GPT only if none pass)
# usage: python S321-lock-open.py <g286>  -> S321-lock-open-<1|2|3>.png (beside this file) + sheet S321-lock-open-sheet.png
import sys
from PIL import Image, ImageDraw, ImageFont
g = sys.argv[1]; here = __file__.rsplit('/', 1)[0] if '/' in __file__ else '.'
im = Image.open(f'{g}/ui_r48/icon_lock.png').convert('RGBA'); W, H = im.size   # 101 x 128
BT = 51                                   # body top row (shoulders start), shackle = rows above
sh = im.crop((0, 0, W, BT)); body = im.crop((0, BT, W, H))
a = im.split()[3]
def legs(row):                             # x ranges of the two shackle legs on one row
    xs = [x for x in range(W) if a.getpixel((x, row)) > 128]; mid = W // 2
    return [x for x in xs if x < mid], [x for x in xs if x >= mid]
LL, RL = legs(BT - 2)
for y in range(44, BT):                    # the body's top outline peeks between the legs -> not part of the shackle
    for x in range(max(LL) + 1, min(RL)): sh.putpixel((x, y), (0, 0, 0, 0))
def leg_strip(xr, n, src=None):            # repeat the leg's last clean row n times (keeps its shading across)
    x0, x1 = min(xr), max(xr) + 1
    row = (src or im).crop((x0, BT - 2, x1, BT - 1)); s = Image.new('RGBA', (x1 - x0, n))
    for y in range(n): s.paste(row, (0, y))
    return s, x0

def raised(R, gap):                        # 1: shackle lifted R px, right leg stops gap px above the body
    c = Image.new('RGBA', (W, H + R)); c.paste(sh, (0, 0)); s, x0 = leg_strip(LL, R + 2); c.alpha_composite(s, (x0, BT - 2))
    s, x0 = leg_strip(RL, R + 2 - gap); c.alpha_composite(s, (x0, BT - 2))
    c.alpha_composite(body, (0, BT + R)); return c

def swung(R):                              # 2: lifted + flipped to the left around the left leg (classic "unlocked")
    f = sh.transpose(Image.FLIP_LEFT_RIGHT); fl, fr = min(LL), max(LL)
    # after the flip the old left leg sits at W-1-fr .. W-1-fl; move it back onto the left leg
    dx = fl - (W - 1 - fr); ext = -dx
    c = Image.new('RGBA', (W + ext, H + R)); c.alpha_composite(f, (dx + ext, 0))
    fi = Image.new('RGBA', (W, BT)); fi.alpha_composite(f, (dx, 0))   # flipped shackle shifted onto the left leg -> its own leg shading
    s, x0 = leg_strip(LL, R + 2, fi); c.alpha_composite(s, (x0 + ext, BT - 2))
    c.alpha_composite(body, (ext, BT + R)); return c

def tilted(R, deg):                        # 3: lifted + turned about the left leg's foot
    c = raised(R, 0); top = c.crop((0, 0, W, BT + R)); body2 = c.crop((0, BT + R, W, H + R))
    piv = ((min(LL) + max(LL)) / 2, BT + R)
    pad = 40; big = Image.new('RGBA', (W + 2 * pad, BT + R + 2 * pad)); big.paste(top, (pad, pad))
    rot = big.rotate(deg, resample=Image.BICUBIC, center=(piv[0] + pad, piv[1] + pad))
    bb = rot.getbbox(); out = Image.new('RGBA', (W + 2 * pad, H + R + 2 * pad))
    out.alpha_composite(rot, (0, 0)); out.alpha_composite(body2, (pad, BT + R + pad))
    return out.crop(out.getbbox())

vs = [('เดิม (ปิด)', im), ('1 ยกห่วงตรง', raised(16, 7)), ('2 ห่วงพลิกไปซ้าย', swung(16)), ('3 ห่วงเอียง', tilted(12, 28))]
for i, (_, v) in enumerate(vs[1:], 1): v.save(f'{here}/S321-lock-open-{i}.png')
btn = Image.open(f'{g}/ui_r48/btn_lock.png').convert('RGBA')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 24); fs = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
CW, BIG = 300, 230
S = Image.new('RGB', (CW * len(vs), 560), (24, 26, 30)); d = ImageDraw.Draw(S)
for i, (t, v) in enumerate(vs):
    x = i * CW; d.text((x + 14, 10), t, font=f, fill=(240, 230, 200))
    k = BIG / v.size[1]; vb = v.resize((round(v.size[0] * k), BIG), Image.LANCZOS)
    S.paste(vb, (x + (CW - vb.size[0]) // 2, 50), vb)
    # real size on the lock button (PC: button ~ 270 x 46 px, icon ~ 28 px tall)
    bw = 270; bk = bw / btn.size[0]; b = btn.resize((bw, round(btn.size[1] * bk)), Image.LANCZOS)
    ih = 28; ic = v.resize((round(v.size[0] * ih / v.size[1]), ih), Image.LANCZOS)
    b.alpha_composite(ic, (bw - 50 - ic.size[0] // 2, (b.size[1] - ih) // 2))
    S.paste(b, (x + 15, 310), b); d.text((x + 14, 300 + b.size[1] + 18), 'ขนาดจริงบนปุ่ม (PC)', font=fs, fill=(170, 170, 160))
    b2 = b.resize((b.size[0] * 2 // 2, b.size[1]), Image.LANCZOS)
S.save(f'{here}/S321-lock-open-sheet.png'); print('ok', [v.size for _, v in vs])
