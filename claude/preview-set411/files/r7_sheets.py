# set 411g: the owner's clip beside fire form 3 = 411f and 411g, same beat per row. Output stays OUTSIDE the repo (it shows the reference).
import subprocess
from PIL import Image, ImageDraw, ImageFont, ImageStat
D = 'D:/GitHub/automon-scratch/s411fx/'
SRC = D + 'ff3/owner-fire-clip.mp4'
W, H = 1330, 746
F = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 20)
FB = ImageFont.truetype('C:/Windows/Fonts/tahomabd.ttf', 24)
rows = [  # beat, clip picture, our ms
    ('1 ก่อนไฟขึ้น', 117, -300), ('2 ไฟติดจากพื้น', 120, -60), ('3 ไฟเต็มตัว', 123, 30), ('4 แรงสุด', 128, 130),
    ('5 เริ่มขาดเป็นริ้ว', 144, 320), ('6 เหลือแอ่งไฟที่พื้น', 154, 500), ('7 สะเก็ดค้าง', 163, 700)]
def clip(n):
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', SRC, '-vf', f'select=eq(n\\,{n})', '-frames:v', '1', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
    return Image.frombytes('RGB', (W, H), r)
def ours(ms, new):
    for k in (('q4',) if new else ('n411g', 'm5')):
        try: return Image.open(f'{D}{k}/f3/3_near_{ms}.png').convert('RGB')
        except FileNotFoundError: pass
rows[0] = ('1 ก่อนไฟขึ้น', 117, -130)
def sheet(cols, out, cw, ch):
    top, lab = 44, 32
    s = Image.new('RGB', (cw * len(cols) + 8 * (len(cols) - 1), top + len(rows) * (ch + lab)), (18, 18, 22)); d = ImageDraw.Draw(s)
    for j, (name, get) in enumerate(cols):
        x = j * (cw + 8); d.text((x + 12, 8), name, font=FB, fill=(255, 220, 120))
        for i, (n, c, ms) in enumerate(rows):
            y = top + i * (ch + lab); im, t = get(c, ms)
            d.text((x + 12, y + 4), (n + ' · ' if j == 0 else '') + f'{t:+d} ms', font=F, fill=(230, 230, 230)); s.paste(im.resize((cw, ch), Image.LANCZOS), (x, y + lab))
    s.save(out, quality=86)
near = (420, 200, 1240, 660)
o = lambda new: (lambda c, ms: (ours(ms, new).crop(near), ms))
sheet([('คลิปของคุณ', lambda c, ms: (clip(c).crop((0, 90, 1070, 690)), round((c - 118.5) / 30 * 1000))), ('เดิม 411f', o(False)), ('ใหม่ 411g', o(True))], D + 'r7-clip-411f-411g.jpg', 600, 337)
sheet([('เดิม 411f', o(False)), ('ใหม่ 411g', o(True))], D + 'r7-fire-form3.jpg', 700, 393)  # no reference in it: this one may go into the repo
