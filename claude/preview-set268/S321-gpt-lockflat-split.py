# set 321 flat: key the 2 GPT FLAT padlock pairs (magenta, chatgpt.md §3), split closed (left) / open (right), crop, sheet with real size on btn_lock
# usage: python S321-gpt-lock-split.py <g286>  -> S321-lockpair<1|2>_<closed|open>.png + S321-gpt-lockflat-compare.png
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
g = sys.argv[1]
def key(im):
    a = np.asarray(im.convert('RGB')).astype(np.float32); r, gg, b = a[..., 0], a[..., 1], a[..., 2]
    al = 1 - np.clip(((np.minimum(r, b) - gg) - 60) / 120, 0, 1)
    sp = np.maximum(0, np.minimum(r, b) - gg) * (1 - al)     # despill r/b on the soft edge
    out = np.dstack([np.clip(r - sp, 0, 255), gg, np.clip(b - sp, 0, 255), al * 255]).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')
res = []
for n in (1, 2):
    k = key(Image.open(f'S321-gpt-lockflat-{n}.png')); W, H = k.size
    for side, box in (('closed', (0, 0, W // 2, H)), ('open', (W // 2, 0, W, H))):
        p = k.crop(box); p = p.crop(p.getchannel('A').point(lambda v: 255 if v > 20 else 0).getbbox())
        p.save(f'S321-lockflat{n}_{side}.png'); res.append((n, side, p))
btn = Image.open(f'{g}/ui_r48/btn_lock.png').convert('RGBA'); old = Image.open(f'{g}/ui_r48/icon_lock.png').convert('RGBA')
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 24); fs = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
cols = [('เดิม ปิด', old)] + [(f'GPT {n} {"ปิด" if s == "closed" else "เปิด"}', p) for n, s, p in res]
CW = 250; S = Image.new('RGB', (CW * len(cols), 470), (24, 26, 30)); d = ImageDraw.Draw(S)
bodyh = {}   # same BODY size on the button: closed icon 28 px tall, open icon scaled by the pair's own ratio
for n in (1, 2): bodyh[n] = [p for m, s, p in res if m == n and s == 'closed'][0].size[1]
for i, (t, v) in enumerate(cols):
    x = i * CW; d.text((x + 12, 10), t, font=f, fill=(240, 230, 200))
    vb = v.copy(); vb.thumbnail((200, 220), Image.LANCZOS); S.paste(vb, (x + (CW - vb.size[0]) // 2, 50 + 220 - vb.size[1]), vb)
    n = int(t.split()[1]) if t.startswith('GPT') else 0
    ih = round(28 * v.size[1] / (bodyh[n] if n else v.size[1])); ic = v.resize((round(v.size[0] * ih / v.size[1]), ih), Image.LANCZOS)
    bw = 230; b = btn.resize((bw, round(btn.size[1] * bw / btn.size[0])), Image.LANCZOS)
    bb = Image.new('RGBA', (bw, b.size[1] + 24)); bb.alpha_composite(b, (0, 24)); bb.alpha_composite(ic, (bw - 46 - ic.size[0] // 2, 24 + (b.size[1] + 28) // 2 - ih))
    S.paste(bb, (x + 10, 310), bb); d.text((x + 12, 310 + bb.size[1] + 10), 'ขนาดจริงบนปุ่ม (PC)', font=fs, fill=(170, 170, 160))
S.save('S321-gpt-lockflat-compare.png'); print([(n, s, p.size) for n, s, p in res])
