# set 339zzj: the card ring = one white outline (coloured in the game) in the exact outer shape of the painted card frame
# (card_frame_*.png 460 x 400, 2 cut corners, the same in all 5 rarities), 7 px line + the soft inner light of 339zzg's slot outline
from PIL import Image, ImageChops, ImageDraw, ImageFilter
D = 'D:/GitHub/automon-scratch/s339zzf/g/data/ui_shop/'
S, LINE, SOFT = 4, 7, 17
fr = Image.open(D + 'card_frame_mute.png').convert('RGBA').getchannel('A')
W, H = fr.size
p = Image.new('L', (W + 2, H + 2), 0)
p.paste(fr.point(lambda v: 255 if v > 127 else 0), (1, 1))
ImageDraw.floodfill(p, (0, 0), 128)
on = lambda x, y: p.getpixel((x + 1, y + 1)) == 255
TLX = min(x for x in range(W) if on(x, 0))
TLY = min(y for y in range(H) if on(0, y))
BRX = W - 1 - max(x for x in range(W) if on(x, H - 1))
BRY = H - 1 - max(y for y in range(H) if on(W - 1, y))
print('cut corners: top left', TLX, TLY, '· bottom right', BRX, BRY)
def shape(g): # the outline moved in by g px (45 degree cuts)
    w, h, k = W * S, H * S, g * S * .414
    g *= S
    return [(TLX * S + k, g), (w - g, g), (w - g, h - BRY * S - k), (w - BRX * S - k, h - g), (g, h - g), (g, TLY * S + k)]
def band(inner, a):
    m = Image.new('L', (W * S, H * S), 0)
    d = ImageDraw.Draw(m)
    d.polygon(shape(0), fill=a)
    if inner is not None:
        d.polygon(shape(inner), fill=0)
    return m.resize((W, H), Image.LANCZOS)
soft = ImageChops.darker(band(SOFT, 90).filter(ImageFilter.GaussianBlur(7)), band(None, 255))
im = Image.new('RGBA', (W, H), (255, 255, 255, 0))
im.putalpha(ImageChops.lighter(band(LINE, 255), soft))
im.save(D + 's339zzj_ring.png')
print('ring', im.size)
