# set 339m round 5: 6 slots default, round box + Fight hidden, no tribe emblem, sockets as big as asked
# (a) socket = shop card size 194x168 with the shop's 12 px step gap · (b) socket = B x1.35 (162x170). Tray centred on the screen (x 854).
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 's339m_b6.py'), encoding='utf-8').read().split('# 6 slots: socket width')[0])
def mirror_hide(im, box):
    x0, y0, x1, y1 = box; h = y1 - y0
    src = orig.crop((x0, y0 - h, x1, y0)).transpose(Image.FLIP_TOP_BOTTOM)
    im.paste(src, (x0, y0))
base = orig.copy()
mirror_hide(base, (0, 845, 470, H)); mirror_hide(base, (1355, 795, 1708, 948))
def dress2(im, k, x, y, sw, sh):
    sp, st, bcx, bbot, sc_ = units[k]; ch = chips[k]
    cx = x + sw / 2; chy = y + sh - 8 - ch.height
    im.alpha_composite(sp, (round(cx - sp.width / 2), round(chy + 9 - sp.height)))
    im.alpha_composite(ch, (round(cx - ch.width / 2), chy))
    im.alpha_composite(st, (x + sw - 9 - st.width, y + 9))
def bench6(sw, sh, gap):
    mx, my = 25, 23
    tw = 6 * sw + 5 * gap + 2 * mx; th = sh + 2 * my
    tx0 = round(854 - tw / 2); ty1 = TRAY[3]; ty0 = ty1 - th
    im = erase_tray(base.copy()).convert('RGBA')
    im.alpha_composite(nine(CLEAN_TRAY, tw, th, 22), (tx0, ty0))
    sb = nine(sock_black, sw, sh)
    se = nine(sock_gold.copy(), sw, sh); fb = np.array(se); g = golden(fb[..., :3]); fb[..., :3][g] = BLACK; se = Image.fromarray(fb)
    for i in range(6):
        x = tx0 + mx + i * (sw + gap); y = ty0 + my
        if i < 2:
            im.alpha_composite(sb, (x, y)); dress2(im, i, x, y, sw, sh)
        else:
            im.alpha_composite(se, (x, y))
            im.alpha_composite(plus_img, (round(x + sw / 2 - plus_img.width / 2), round(y + sh / 2 - plus_img.height / 2)))
    info = f'tray x {tx0}..{tx0 + tw} ({tw} px = {tw / W * 100:.0f}% of the width) · y {ty0}..{ty1} ({th} px = {th / H * 100:.0f}% of the height)'
    print(info); return im.convert('RGB'), tx0, tw, ty0, th
rows = []
for lab, sw, sh, gap in [('a ช่องเท่าการ์ดร้าน 194×168 · ระยะแบบร้าน', 194, 168, 12), ('b ช่องแบบ B 162×170', 162, 170, 14)]:
    im, tx0, tw, ty0, th = bench6(sw, sh, gap)
    rows.append((f'{lab} · ถาดกว้าง {tw} px ({tw / W * 100:.0f}% ของจอ) สูง {th} px ({th / H * 100:.0f}%)', im))
rh = 320 + 44
sheet = Image.new('RGB', (W, 60 + rh * 2), (18, 20, 24)); dr = ImageDraw.Draw(sheet)
dr.text((16, 14), 'set 339m รอบ 5 · ม้านั่ง 6 ช่อง · ซ่อนกล่องรอบ + ปุ่มเริ่มสู้ · ไม่มีตราเผ่า · ตัวขนาดเท่าร้าน', font=fontb, fill=(255, 230, 120))
for i, (n, im) in enumerate(rows):
    y = 60 + rh * i; dr.text((16, y + 8), n, font=font, fill=(235, 235, 235)); sheet.paste(im.crop((0, H - 320, W, H)), (0, y + 44))
sheet.save(f'{OUT}/s339m-sheet5-6slots-full.png'); print('ok')

# round 5b: full screen with units on the board — real game shot 1920x1061 prep-late, bench mock scaled by height (1061/960)
LATE = 'D:/GitHub/automon-scratch/r38port/out/s339f/1920x1061-prep-late.png'
if os.path.exists(LATE):
    for tag, sw, sh, gap in [('a', 194, 168, 12), ('b', 162, 170, 14)]:
        im, tx0, tw, ty0, th = bench6(sw, sh, gap)
        L = Image.open(LATE).convert('RGB'); LW, LH = L.size; k = LH / H
        def hide(box):
            x0, y0, x1, y1 = box; h = y1 - y0
            L.paste(L.crop((x0, y0 - h, x1, y0)).transpose(Image.FLIP_TOP_BOTTOM), (x0, y0))
        hide((0, 930, 560, LH)); hide((1500, 880, LW, LH))
        tray = im.crop((tx0, ty0, tx0 + tw, ty0 + th)).resize((round(tw * k), round(th * k)), Image.LANCZOS)
        L.paste(tray, (round(LW / 2 - tray.width / 2), round(LH - (H - ty0) * k)))
        L.save(f'{OUT}/s339m-R5{tag}-board-full.png')
    print('full ok')
