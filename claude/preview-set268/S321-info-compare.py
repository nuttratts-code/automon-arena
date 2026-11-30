# set 321: info box in game — target / before (bench round) / A socket / B tray, PC + phone crops
from PIL import Image, ImageDraw, ImageFont
O = 'D:/GitHub/automon-scratch/out/'
T = Image.open('D:/GitHub/automon-arena/claude/preview-set301/S301-owner-target.webp').convert('RGB')
sx, sy = T.size[0] / 1400, T.size[1] / 788
W = 900
def fit(im): return im.resize((W, round(W * im.size[1] / im.size[0])), Image.LANCZOS)
pcb = (0, 840, 820, 1061); phb = (0, 600, 760, 780)
pc = lambda t: Image.open(O + f's302_{t}/8_prepH_hybrid.png').convert('RGB')
rows = [('เป้า', fit(T.crop((0, int(612 * sy), int(600 * sx), int(788 * sy))))),
        ('ก่อน', fit(pc('s321bench_pc').crop(pcb))),
        ('A ช่องม้านั่ง PC', fit(pc('s321info_a_pc').crop(pcb))),
        ('B ถาดม้านั่ง PC', fit(pc('s321info_b_pc').crop(pcb))),
        ('A มือถือ', fit(pc('s321info_a_ph').crop(phb))),
        ('B มือถือ', fit(pc('s321info_b_ph').crop(phb)))]
f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26)
H = sum(r[1].size[1] + 14 for r in rows) + 10
S = Image.new('RGB', (W + 250, H), (24, 26, 30)); d = ImageDraw.Draw(S); y = 10
for t, im in rows:
    d.text((12, y + im.size[1] // 2 - 16), t, font=f, fill=(240, 230, 200)); S.paste(im, (240, y)); y += im.size[1] + 14
S.save('S321-info-ingame.png')
for v in 'ab':
    full = pc(f's321info_{v}_pc'); full.thumbnail((1400, 1400)); full.save(f'S321-info-{v}-full-pc.png')
