# set 415z-2: last fall, round 2, zoom x2 and x3 with a slow fall: whole screen, one after the other. python -I z_zoomvid.py <out.mp4>
import sys, glob, subprocess
from multiprocessing import Pool
from PIL import Image, ImageDraw, ImageFont, features
B = 'D:/GitHub/automon-scratch/s415z'
W, BAR, H = 1920, 80, 1160
S = [('win200', None, 'ชนะ  ซูม 2 เท่า'), ('win300', None, 'ชนะ  ซูม 3 เท่า'), ('lose200', None, 'แพ้  ซูม 2 เท่า'), ('lose300', None, 'แพ้  ซูม 3 เท่า')]
def fr(d): return sorted(glob.glob(f'{B}/{d}/*_*.jpg'))
def make(i):
    a, b, title = S[i]
    F = ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', 36)
    ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-threads', '2', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', '60', '-i', '-', '-c:v', 'libx264', '-crf', '19', '-preset', 'veryfast', '-pix_fmt', 'yuv420p', f'{B}/zseg2_{i}.mp4'], stdin=subprocess.PIPE)
    base = Image.new('RGB', (W, H), (18, 20, 26))
    d = ImageDraw.Draw(base)
    d.text((24, 14), title, font=F, fill=(255, 214, 120))
    if b:
        d.text((24, 190), 'ซูม 12%', font=F, fill=(238, 238, 238)); d.text((984, 190), 'ซูม 25%', font=F, fill=(238, 238, 238))
    A, Bf = fr(a), fr(b) if b else None
    rng = range(len(A)) if not b else range(70, 175)
    for k in rng:
        if b:
            for x, l in ((8, A), (964, Bf)): base.paste(Image.open(l[k]).convert('RGB').resize((948, 533), 1), (x, 250))
        else: base.paste(Image.open(A[k]).convert('RGB'), (0, BAR))
        t = base.tobytes()
        for _ in range(3 if b else 1): ff.stdin.write(t)
    for _ in range(20): ff.stdin.write(t)
    ff.stdin.close(); assert ff.wait() == 0
if __name__ == '__main__':
    assert features.check('raqm')
    with Pool(6) as p: p.map(make, range(len(S)), 1)
    at = 0.0
    for i, x in enumerate(S):
        print(f'{at:5.1f} s  {x[2]}')
        at += float(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{B}/zseg2_{i}.mp4']))
    print(f'{at:5.1f} s  end')
    open(f'{B}/zlist2.txt', 'w').write(''.join(f"file 'zseg2_{i}.mp4'\n" for i in range(len(S))))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', f'{B}/zlist2.txt', '-c', 'copy', '-movflags', '+faststart', sys.argv[1]], check=True)
