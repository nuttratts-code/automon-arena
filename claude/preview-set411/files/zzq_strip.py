# check strip: python zzq_strip.py <run folder> <out.jpg> [cell px] [size no] : one block per hit, rows = looks, columns = moments
import sys, glob, os
from PIL import Image, ImageDraw
D, OUT = sys.argv[1], sys.argv[2]
C = int(sys.argv[3]) if len(sys.argv) > 3 else 200
SZ = sys.argv[4] if len(sys.argv) > 4 else '1'
AT = [0.03, 0.08, 0.13, 0.18, 0.24, 0.30]
LOOKS = [('0w', '1'), ('1w', SZ), ('1r', SZ), ('2w', SZ), ('2r', SZ), ('3w', SZ), ('3r', SZ)]
seeds = sorted({os.path.basename(f)[:7] for f in glob.glob(D + '/h*_s1.png')})
only = sys.argv[5].split(',') if len(sys.argv) > 5 else seeds
seeds = [s for s in seeds if s in only]
im = Image.new('RGB', (C * 6 * len(seeds), C * len(LOOKS)), (20, 20, 24)); dr = ImageDraw.Draw(im)
for n, s in enumerate(seeds):
    for r, (lk, z) in enumerate(LOOKS):
        for i in range(6):
            f = f'{D}/{s}_{i}_{lk}_s{z}.png'
            if os.path.exists(f):
                im.paste(Image.open(f).convert('RGB').resize((C - 2, C - 2), Image.LANCZOS), ((n * 6 + i) * C, r * C))
            dr.text(((n * 6 + i) * C + 3, r * C + 2), f'{lk} {AT[i]}', fill='white')
im.save(OUT, quality=90); print(OUT, im.size, seeds)
