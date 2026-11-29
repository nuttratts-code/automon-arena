# set 313: GPT line sketch -> 56x56 pixel layer aligned to the still's bbox (owner pick E2)
import sys
from PIL import Image, ImageDraw, ImageFont
sys.argv += []
st = Image.open(sys.argv[1]).convert('RGBA'); g = Image.open(sys.argv[2]).convert('L'); out = sys.argv[3]
W, H = st.size
sb = st.getchannel('A').point(lambda a: 255 if a else 0).getbbox()
gb = g.point(lambda v: 255 if v < 128 else 0).getbbox()
print('still bbox', sb, 'gpt bbox', gb)
crop = g.crop(gb)
tw, th = sb[2] - sb[0], sb[3] - sb[1]
small = crop.resize((tw, th), Image.BOX)  # area average = darkness per cell
res = {}
for thr in (200, 170):
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); p = im.load(); sp = small.load()
    for x in range(tw):
        for y in range(th):
            if sp[x, y] < thr: p[sb[0] + x, sb[1] + y] = (0, 0, 0, 255)
    im.save(f'{out}_t{thr}.png'); res[thr] = im
X, PAD, TOP = 7, 16, 34
font = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
mid = Image.open(sys.argv[4]).convert('RGBA')
def ov(im):
    b = Image.new('RGBA', (W, H), (236, 236, 236, 255)); s = st.copy(); s.putalpha(s.getchannel('A').point(lambda a: a * 0.3)); b.alpha_composite(s); b.alpha_composite(im); return b
shots = [('ภาพนิ่งที่ติดดาว', st), ('GPT ร่าง (ภาพเต็ม)', None), ('GPT ย่อพิกเซล', res[200]), ('GPT ย่อ + ทำเส้นบาง', Image.open('gpt_SF-3f3_thin.png').convert('RGBA')), ('เส้นบาง + ภาพนิ่งจาง 30%', ov(Image.open('gpt_SF-3f3_thin.png').convert('RGBA'))), ('เส้นกลาง (โปรแกรม)', mid)]
sheet = Image.new('RGB', (len(shots) * (W * X + PAD) + PAD, H * X + TOP + PAD), 'white'); d = ImageDraw.Draw(sheet)
for i, (n, im) in enumerate(shots):
    x0 = PAD + i * (W * X + PAD); d.text((x0, 6), n, fill=(20, 20, 20), font=font)
    if im is None:
        sheet.paste(g.convert('RGB').resize((W * X, H * X), Image.LANCZOS), (x0, TOP)); continue
    bg = Image.new('RGBA', (W * X, H * X), (236, 236, 236, 255)); bg.alpha_composite(im.resize((W * X, H * X), Image.NEAREST)); sheet.paste(bg.convert('RGB'), (x0, TOP))
sheet.save(f'{out}_compare.png'); print('ok')
