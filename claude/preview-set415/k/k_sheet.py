# set 415k: the sheets for the owner. python -I k_sheet.py <shots dir (pic)> <log shots dir>
import sys, glob
from PIL import Image, ImageDraw, ImageFont
P, L = sys.argv[1], sys.argv[2]
OUT = 'D:/GitHub/automon-arena/claude/preview-set415/k/'
font = [f for f in glob.glob('D:/GitHub/automon-scratch/s339zzf/g/**/*.ttf', recursive=True) if 'rompt' in f or 'Kanit' in f]
F = ImageFont.truetype(font[0] if font else 'C:/Windows/Fonts/tahomabd.ttf', 26)
def sheet(cells, w, h, cols, name):
    rows = (len(cells) + cols - 1) // cols
    o = Image.new('RGB', (cols * (w + 14) + 14, rows * (h + 58) + 10), (24, 26, 33))
    d = ImageDraw.Draw(o)
    for i, (t, im) in enumerate(cells):
        x, y = 14 + (i % cols) * (w + 14), 8 + (i // cols) * (h + 58)
        d.text((x + 4, y + 4), t, font=F, fill=(245, 242, 232))
        o.paste(im, (x, y + 44))
    o.save(OUT + name, quality=93)
    print(name, o.size)
def p(n, side):
    im = Image.open(f'{P}/{n}.png').convert('RGB')
    x = 1296 if side == 'r' else 20
    return im.crop((x, 262, x + 606, 262 + 580))
sheet([('ศัตรู: มีปุ่มอาหาร', p('few-fight-foe-btn', 'l')), ('ศัตรู: กดแล้วเห็นรายการ', p('few-fight-foe-list', 'l')), ('ศัตรูมีอาหารเยอะ: เลื่อนดูได้', p('ten-fight-foe-list', 'l')),
       ('ฝั่งเราตอนสู้: 3 อย่าง', p('few-fight-own-btn', 'r')), ('ตัวเดียวกันในร้าน: 3 อย่าง', p('few-shop1-btn', 'r')), ('ในร้าน: กดแล้วเห็นรายการ', p('few-shop1-list', 'r'))], 606, 580, 3, 'k-food.jpg')
def g(n):
    return Image.open(f'{L}/log-{n}.png').convert('RGB').crop((560, 0, 1360, 200))
sheet([('บอส B1 โกเลมล้ม', g('B1_1-pair-us')), ('บอส B2 จอมเวทย์ดำ', g('B2_2-pair-us')), ('บอส B3 อสุรกายคลั่ง', g('B3_3-pair-foe')), ('บอส B4 กระจกสะท้อน', g('B4_2-pair-foe')),
       ('บอส B5 จ้าวพายุ: ยังไม่มีรูปในเกม', g('B5_3-pair-foe')), ('บอส B6 ปีศาจเพลิง: ยังไม่มีรูปในเกม', g('B6_4-pair-foe'))], 800, 200, 2, 'k-log-boss.jpg')
