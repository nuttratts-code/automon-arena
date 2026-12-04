# set 336k: sample sheet before GPT — target (lock) + current 1 reroll / 4 heart / 5 trophy / 6 coin + in-game crops
import sys
from PIL import Image, ImageDraw, ImageFont
D = sys.argv[1]  # gui327 root
OUT = sys.argv[2]
ui = D + '/data/ui_shop/'
bg = (22, 26, 36)
W, H = 1500, 1020
sh = Image.new('RGBA', (W, H), bg + (255,))
dr = ImageDraw.Draw(sh)
try:
    f = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 26); fs = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 20)
except Exception:
    f = fs = ImageFont.load_default()
def put(path, x, y, box=180):
    im = Image.open(path).convert('RGBA')
    s = min(box / im.width, box / im.height)
    im = im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))), Image.LANCZOS)
    sh.alpha_composite(im, (x + (box - im.width) // 2, y + (box - im.height) // 2))
dr.text((20, 15), 'TARGET style (lock)', font=f, fill=(255, 220, 90))
put(ui + 'icon_lock_open.png', 30, 60); dr.text((60, 245), '2 lock open', font=fs, fill='white')
put(ui + 'icon_lock.png', 240, 60); dr.text((270, 245), '3 lock shut', font=fs, fill='white')
dr.text((20, 290), 'NOW (to redraw in lock style, own colours)', font=f, fill=(255, 220, 90))
for i, (fn, lab) in enumerate([('icon_reroll.png', '1 reroll'), ('icon_heart.png', '4 heart'), ('icon_trophy.png', '5 trophy'), ('coin.png', '6 coin')]):
    put(ui + fn, 30 + i * 210, 335); dr.text((60 + i * 210, 520), lab, font=fs, fill='white')
dr.text((20, 565), 'IN GAME now', font=f, fill=(255, 220, 90))
full = Image.open(D + '/out/s333parts/ALL.png').convert('RGBA')
a = full.crop((140, 25, 620, 250)); sh.alpha_composite(a, (20, 610))
b = full.crop((20, 940, 470, 1040)).resize((675, 150), Image.LANCZOS); sh.alpha_composite(b, (520, 610))
c = full.crop((630, 200, 1770, 235)); c = c.resize((int(c.width * 0.85), int(c.height * 0.85)), Image.LANCZOS); sh.alpha_composite(c, (20, 860))
dr.text((520, 770), 'bottom-left: trophy + heart (x1.5)', font=fs, fill=(200, 200, 200))
dr.text((20, 905), 'coin also on every shop price + gold + reroll cost', font=fs, fill=(200, 200, 200))
sh.convert('RGB').save(OUT)
print('ok', OUT)
