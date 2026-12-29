# 411zzq videos: python zzq_video.py <work folder with m1 m2 m3> <out folder> near|sizes|scene   (pictures from zzq_motion.gd, 60 a second)
import sys, subprocess, csv
from functools import lru_cache
from PIL import Image, ImageDraw, ImageFont
W, OUT, WHAT = sys.argv[1:4]
F = lambda n, b=False: ImageFont.truetype('C:/Windows/Fonts/' + ('leelawdb.ttf' if b else 'leelawad.ttf'), n)
BG, YE, GR = (22, 22, 26), (255, 214, 90), (205, 205, 210)
N, C, G = 31, 340, 6
NAME = {'0': 'ของเดิม', '1': 'A1 ฟันใหญ่ + ประกาย', '2': 'A2 สามเส้นหนา', '3': 'A3 ประกายอย่างเดียว'}
COL = {'w': 'C1 ขาว เงาเข้ม', 'r': 'C2 ขาว ขอบแดง'}
SIZE = ['เล็ก (โดนน้อยกว่า 5%)', 'กลาง (5-15%)', 'ใหญ่ (15% ขึ้นไป)']
CR = {'m2': 'ตัวสีแดงส้ม', 'm1': 'ตัวสีขาว', 'm3': 'ตัวสีเข้ม'}
T = {m: [float(r['h']) for r in csv.DictReader(open(f'{W}/{m}/hits.csv'))] for m in CR}
op = lambda p: Image.open(p).convert('RGB')

def grid(m, i, rows, cols, cell, left, head, rowname):
    im = Image.new('RGB', (left + cols * (C + G), 100 + rows * (C + G)), BG); d = ImageDraw.Draw(im)
    for c in range(cols): d.text((left + c * (C + G) + 4, 62), head[c], font=F(23, True), fill=YE)
    for r in range(rows):
        d.multiline_text((8, 108 + r * (C + G)), rowname[r], font=F(21, True), fill=GR, spacing=6)
        for c in range(cols): im.paste(op(f'{W}/{m}/m{i:02d}_{cell(r, c)}.png'), (left + c * (C + G), 100 + r * (C + G)))
    return im
@lru_cache(None)
def pic(m, look, i):
    if WHAT == 'near':
        im = grid(m, i, 2, 4, lambda r, c: '0w_s1' if c == 0 else f'{c}{"wr"[r]}_s1', 130, [NAME[str(c)] for c in range(4)], ['C1 ขาว\nเงาเข้ม', 'C2 ขาว\nขอบแดง']); t = CR[m]
    elif WHAT == 'sizes':
        im = grid(m, i, 3, 3, lambda r, c: f'{r + 1}w_s{c}', 130, SIZE, ['A1\nฟันใหญ่ +\nประกาย', 'A2\nสามเส้นหนา', 'A3\nประกาย\nอย่างเดียว']); t = 'ขนาด 3 ระดับตามดาเมจ'
    else:
        im = op(f'{W}/{m}/m{i:02d}_{look}_full.jpg').crop((0, 0, 1920, 1060)); ImageDraw.Draw(im).rectangle((0, 0, 1920, 52), fill=BG)
        t = NAME[look[0]] + ('' if look[0] == '0' else '   ' + COL[look[1]])
    ImageDraw.Draw(im).text((10, 8), t, font=F(28, True), fill=YE if look != '0w' else GR)
    return im.crop((0, 0, im.width // 2 * 2, im.height // 2 * 2))
def play(m, look):
    seq = [(i, 1) for _ in range(3) for i in list(range(N)) + [N - 1] * 24] + [(i, 4) for _ in range(2 if WHAT != 'scene' else 1) for i in [k for k in range(N) for _ in range(4)] + [N - 1] * 24]
    for i, slow in seq: yield m, look, i, slow
PARTS = {'near': [('m2', ''), ('m1', ''), ('m3', '')], 'sizes': [('m2', '')], 'scene': [('m2', k) for k in ('0w', '1w', '1r', '2w', '2r', '3w', '3r')]}[WHAT]
p, memo = None, {}
for part in PARTS:
    memo.clear()
    if WHAT == 'scene': pic.cache_clear()
    for m, look, i, slow in play(*part):
        if (i, slow) not in memo:
            im = pic(m, look, i).copy(); d = ImageDraw.Draw(im)
            d.text((im.width - 430, 8), ('ความเร็วจริง' if slow == 1 else 'ช้า 4 เท่า') + f'   {T[m][i]:+.2f} วิ', font=F(28, True), fill=(150, 225, 255) if slow == 1 else (255, 170, 120))
            memo[i, slow] = im.tobytes()
            if p is None:
                p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{im.width}x{im.height}', '-r', '60', '-i', '-', '-c:v', 'libx264', '-preset', 'fast', '-crf', '16', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', f'{OUT}/r76-hit-{WHAT}.mp4'], stdin=subprocess.PIPE)
        p.stdin.write(memo[i, slow])
p.stdin.close(); print(WHAT, 'exit', p.wait())
