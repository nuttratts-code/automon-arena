# set 339zzn-3: result sheet + small movement GIF. python sheet3.py <zzn folder> <old rest shot> <out folder>
import sys
from PIL import Image, ImageDraw, ImageFont
Z, OLD, O = sys.argv[1:4]
F = ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf', 26)
BG = (24, 27, 32)
def shot(p, b, z): return Image.open(p).convert('RGB').crop(b).resize(((b[2]-b[0])*z, (b[3]-b[1])*z), 0)
W = Image.new('RGB', (1660, 1010), BG); d = ImageDraw.Draw(W)
box = (40, 936, 300, 1026)
for i, (t, p) in enumerate((('ก่อนแก้: เลขต่ำกว่าไอคอน', OLD), ('ตอนนี้: ขอบล่างเสมอกัน', Z + '/p1920/a_full_rest.png'))):
    x = 20 + i * 820; d.text((x, 12), t, font=F, fill=(235, 238, 242)); im = shot(p, box, 3); W.paste(im, (x, 52))
    y = 52 + (1015 - 936) * 3 - 1
    for q in range(x, x + im.width, 14): d.line((q, y, q + 6, y), fill=(90, 220, 255), width=1)
heart = (206, 944, 300, 1024); cup = (96, 944, 190, 1024)
d.text((20, 340), 'ชี้หัวใจเต็ม 5/5: เส้นสองสีแกว่งตามเมาส์', font=F, fill=(235, 238, 242))
d.text((20, 676), 'ชี้ถ้วยเต็ม 10/10: กฎเดียวกัน', font=F, fill=(235, 238, 242))
for r, (n, b, ks) in enumerate((('full_Lives', heart, (0, 2, 4, 6)), ('ten_Wins', cup, (0, 2, 4, 6)))):
    for i, k in enumerate(ks):
        W.paste(shot(f'{Z}/p1920/a_{n}{k}.png', b, 3) , (20 + i * 300, 380 + r * 336))
en = Image.open(Z + '/p1920en/a_full_rest.png').convert('RGB').crop((30, 930, 420, 1030)); d.text((1240, 340), 'ขนาดจริง (อังกฤษ)', font=F, fill=(235, 238, 242)); W.paste(en, (1240, 380))
th = Image.open(Z + '/p1920/a_round12.png').convert('RGB').crop((30, 930, 420, 1030)); d.text((1240, 500), 'ขนาดจริง (ไทย รอบ 12)', font=F, fill=(235, 238, 242)); W.paste(th, (1240, 540))
W.save(O + '/s339zzn3-1-result.jpg', quality=95, subsampling=0)
fr = []
a = Image.open(Z + '/g1920/grid0_74.png').convert('RGB'); b = Image.open(Z + '/g1920/grid1_74.png').convert('RGB')
for f in range(100):
    im = Image.new('RGB', (86 * 3 * 2 + 12, 74 * 3), BG)
    im.paste(a.crop((108, f * 74, 194, f * 74 + 74)).resize((258, 222), 0), (0, 0)); im.paste(b.crop((0, f * 74, 86, f * 74 + 74)).resize((258, 222), 0), (270, 0)); fr.append(im)
pal = fr[0].quantize(96); fr = [x.quantize(palette=pal, dither=0) for x in fr]
fr[0].save(O + '/s339zzn3-2-move.gif', save_all=True, append_images=fr[1:], duration=50, loop=0)
