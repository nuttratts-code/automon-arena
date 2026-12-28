# 411zzq J3 video: python zzq_sizes_video.py <work folder with j2 j1> <out folder>   (pictures from zzq_sizes.gd; H1 I1 picked, sizes compared)
import sys, subprocess, csv
from PIL import Image, ImageDraw, ImageFont
W, OUT = sys.argv[1:3]
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/leelawdb.ttf', n)
BG, YE, GR = (22, 22, 26), (255, 214, 90), (205, 205, 210)
C, G, L = 340, 6, 150
SETS = [('J1 ที่เห็นไปแล้ว', ['0.8', '1', '1.24']), ('J3a ต่างขึ้น', ['0.7', '1', '1.4']), ('J3b ต่างมาก', ['0.6', '1', '1.6'])]
CR = {'j2': 'ตัวสีแดงส้ม', 'j1': 'ตัวสีขาว'}
p = None
for m, name in CR.items():
    T = [float(r['h']) for r in csv.DictReader(open(f'{W}/{m}/hits.csv'))]; N = len(T); base = []
    for i in range(N):
        im = Image.new('RGB', (L + 3 * (C + G), 96 + 3 * (C + G)), BG); d = ImageDraw.Draw(im); d.text((10, 8), name, font=F(28), fill=YE)
        for c, t in enumerate(('โดนเบา', 'โดนกลาง', 'โดนหนัก')): d.text((L + c * (C + G) + 4, 58), t, font=F(24), fill=YE)
        for r, (n, z) in enumerate(SETS):
            y = 96 + r * (C + G); d.text((8, y + 8), n.split(' ', 1)[0], font=F(30), fill=YE); d.text((8, y + 48), n.split(' ', 1)[1], font=F(19), fill=GR); d.text((8, y + 78), ' / '.join(z), font=F(19), fill=GR)
            for c, s in enumerate(z): im.paste(Image.open(f'{W}/{m}/m{i:02d}_1w_s{s}.png').convert('RGB').crop((30, 30, 370, 370)), (L + c * (C + G), y))
        base.append(im.crop((0, 0, im.width // 2 * 2, im.height // 2 * 2)))
    raw = {}
    for i, im in enumerate(base):
        for slow in (1, 4):
            q = im.copy(); ImageDraw.Draw(q).text((q.width - 420, 8), ('ความเร็วจริง' if slow == 1 else 'ช้า 4 เท่า') + f'   {T[i]:+.2f} วิ', font=F(28), fill=(150, 225, 255) if slow == 1 else (255, 170, 120)); raw[i, slow] = q.tobytes()
    if p is None:
        p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '%dx%d' % base[0].size, '-r', '60', '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', OUT + '/r77-hit-sizes.mp4'], stdin=subprocess.PIPE)
    for _ in range(3):
        for i in list(range(N)) + [N - 1] * 24: p.stdin.write(raw[i, 1])
    for _ in range(2):
        for i in [k for k in range(N) for _ in range(4)] + [N - 1] * 24: p.stdin.write(raw[i, 4])
p.stdin.close(); print('exit', p.wait())
# still: the heavy hit in the whole scene, 3 sizes, 0.07 s
i = min(range(len(T)), key=lambda k: abs(T[k] - 0.07)); im = Image.new('RGB', (1440, 3 * 500), BG); d = ImageDraw.Draw(im)
for r, (n, z) in enumerate(SETS):
    f = Image.open(f'{W}/j2/m{i:02d}_1w_{z[2]}_full.jpg').crop((240, 440, 1680, 900)); im.paste(f, (0, r * 500 + 40)); d.text((8, r * 500 + 4), f'{n}: โดนหนัก {z[2]} เท่า ในฉากขนาดจริง', font=F(24), fill=YE)
im.save(OUT + '/r77-hit-heavy.jpg', quality=90)
