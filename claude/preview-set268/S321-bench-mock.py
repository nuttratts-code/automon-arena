# set 321: PIL mock of the GPT bench pieces on the PC shot (socket a/b x tray a/b) + target + now
from PIL import Image, ImageDraw, ImageFont
def nine(im, w, h, m, sc):
    W, H = im.size; d = max(1, round(m * sc)); out = Image.new('RGBA', (w, h))
    xs = [(0, m, 0, d), (m, W - m, d, w - d), (W - m, W, w - d, w)]
    ys = [(0, m, 0, d), (m, H - m, d, h - d), (H - m, H, h - d, h)]
    for sx0, sx1, dx0, dx1 in xs:
        for sy0, sy1, dy0, dy1 in ys:
            if dx1 > dx0 and dy1 > dy0:
                out.alpha_composite(im.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.LANCZOS), (dx0, dy0))
    return out
shot = Image.open('D:/GitHub/automon-scratch/out/s302_s307z3_pc/8_prepH_hybrid.png').convert('RGBA')
TR = (560, 866, 1522, 1054)          # tray box (PC 1920)
SK = [(588 + round(i * 154.2), 889, 142, 150) for i in range(6)]
def mock(sock, tray):
    im = shot.copy()
    t = Image.open(f'S321-tray-{tray}.png').convert('RGBA')
    im.alpha_composite(nine(t, TR[2] - TR[0], TR[3] - TR[1], 70, 0.28), (TR[0], TR[1]))
    s = Image.open(f'S321-socket-{sock}.png').convert('RGBA')
    for x, y, w, h in SK:
        p = nine(s, w, h, 130, 0.14); im.alpha_composite(p, (x, y))
        d = ImageDraw.Draw(im); cx, cy = x + w // 2, y + h // 2; k = round(min(w, h) * 0.09)   # D1 smaller + dimmer plus
        d.rectangle((cx - k, cy - 1, cx + k, cy + 1), fill=(142, 140, 128, 255)); d.rectangle((cx - 1, cy - k, cx + 1, cy + k), fill=(142, 140, 128, 255))
    return im.crop((540, 850, 1540, 1061))
T = Image.open('D:/GitHub/automon-arena/claude/preview-set301/S301-owner-target.webp').convert('RGBA')
sx, sy = T.size[0] / 1400, T.size[1] / 788
tg = T.crop((int(430 * sx), int(630 * sy), int(1130 * sx), int(768 * sy))).resize((1000, 211), Image.LANCZOS)
rows = [('เป้า', tg), ('ตอนนี้', shot.crop((540, 850, 1540, 1061)))]
for so in 'ab':
    for tr in 'ab':
        rows.append((f'ช่อง {so.upper()} + ถาด {tr.upper()}', mock(so, tr)))
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 28)
S = Image.new('RGB', (1000 + 230, len(rows) * 225 + 10), (24, 26, 30)); d = ImageDraw.Draw(S)
for i, (t, im) in enumerate(rows):
    y = 10 + i * 225; d.text((12, y + 90), t, font=f, fill=(240, 230, 200)); S.paste(im.convert('RGB'), (220, y))
S.save('S321-bench-mock.png'); print(S.size)
