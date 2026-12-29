# s339u-detail r4r cont. 2: PIL mock on the real G2 shots (s342h/out_s339u4r_t g<R>_*_real_*.png) — owner H1 + "text on the
# icon's line" + "divider back when > 1 tribe". I1 = each tribe icon moved so its ink centre = the text body centre (Thai base
# letters / Latin baseline..x-height band, same baseline in both fonts) · J1 = divider in the 8 UI gap · J2 = gap 12 UI.
# Divider = the old header divider look (1 screen px, rarity frame colour, line box height, measured in the 0now shots).
from PIL import Image, ImageDraw, ImageFont
SRC = 'D:/GitHub/automon-scratch/s342h/out_s339u4r_t'
OUT = 'D:/GitHub/automon-scratch/main/claude/preview-set339/s339u-detail/r4/r4r'
T = ImageFont.truetype('C:/Windows/Fonts/tahoma.ttf', 18)
CFG = {  # line region · text body band (TH วายุ = EN baseline) · divider top/bottom offset from the body band · px_s · icon max width
  '1920x1061': dict(reg=(1338, 584, 1600, 624), body=(598, 607), dv=(-10, 11), s=2.2104, iw=28, view=(1334, 578, 1604, 660)),
  '1600x900': dict(reg=(1116, 493, 1330, 528), body=(507, 514), dv=(-8, 9), s=1.875, iw=24, view=(1112, 488, 1332, 556)),
}
RARE = (97, 151, 214)   # HL-5 frame colour (r-rare), = old divider px
def items(im, c):
    x0, y0, x1, y1 = c['reg']; px = im.load()
    bg = [px[x1 - 3, y] for y in range(y0 - 8, y1 + 8)]   # box fill right of the line (no ink there)
    on = lambda x, y: sum(px[x, y]) / 3 > 110   # bright ink (icons + names); the dark outline rides along in the 2 px move margin
    cols = [x for x in range(x0, x1) if any(on(x, y) for y in range(y0, y1))]
    runs, s, p = [], None, None
    for x in cols:
        if s is None: s = p = x
        elif x - p > 3: runs.append([s, p]); s = p = x
        else: p = x
    runs.append([s, p])
    out = []   # icon, text, icon, text: an icon = runs starting within iw px of its first run; a text = runs until a gap ≥ 9 px
    i = 0
    while i < len(runs):
        a = runs[i][0]; b = runs[i][1]; i += 1
        while i < len(runs) and runs[i][0] < a + c['iw'] and len(out) % 2 == 0: b = runs[i][1]; i += 1
        if len(out) % 2 == 1:
            while i < len(runs) and runs[i][0] - b < 9: b = runs[i][1]; i += 1
        ys = [y for y in range(y0, y1) if any(on(x, y) for x in range(a, b + 1))]
        out.append([a, b, min(ys), max(ys)])
    return out, bg
def move(im, box, dx, dy, bg, y0):
    a, b, t, u = box
    piece = im.crop((a - 2, t - 2, b + 3, u + 3))
    d = ImageDraw.Draw(im)
    for y in range(t - 2, u + 3): d.line([(a - 2, y), (b + 2, y)], fill=bg[y - y0 + 8])
    im.paste(piece, (a - 2 + dx, t - 2 + dy))
def variant(R, st, L, v):
    c = CFG[R]
    im = Image.open(f'{SRC}/g{R}_{st}_real_{L}.png').convert('RGB')
    if v == 'now': return im, ''
    its, bg = items(im, c)
    bc = (c['body'][0] + c['body'][1]) / 2.0
    note = []
    if v == 'J2' and len(its) == 4:   # gap 8 → 12 UI: item 2 right
        sh = round(4 * c['s'])
        for k in (3, 2): move(im, its[k], sh, 0, bg, c['reg'][1]); its[k][0] += sh; its[k][1] += sh   # name first, then its icon
        note.append(f'ช่อง 12 (+{sh}px)')
    for k in range(0, len(its), 2):   # I1
        a, b, t, u = its[k]
        import math
        dy = -math.floor((t + u) / 2.0 - bc + 0.5)   # half px → up
        if dy: move(im, its[k], 0, dy, bg, c['reg'][1])
        note.append(f'ไอคอน{k // 2 + 1} {dy:+d}px')
    if len(its) == 4 and v in ('J1', 'J2'):
        gap = 8 if v == 'J1' else 12
        t1_end = its[2][0] - gap * c['s']
        x = int(round(t1_end + gap / 2.0 * c['s'] - 0.5))
        ImageDraw.Draw(im).line([(x, c['body'][0] + c['dv'][0]), (x, c['body'][1] + c['dv'][1])], fill=RARE)
        note.append(f'เส้นคั่น x {x}')
    return im, ' · '.join(note)
for R, c in CFG.items():
    rows = [('2_hl5', 'TH', 'HL-5 ไทย'), ('2_hl5', 'EN', 'HL-5 อังกฤษ'), ('1_board1', 'TH', 'วายุ ไทย'), ('1_board1', 'EN', 'วายุ อังกฤษ'), ('3_shop', 'TH', 'ภูติ ไทย')]
    cols = [('now', 'ตอนนี้ (ของจริง G2)'), ('J1', 'I1 + J1 เส้นคั่น ช่อง 8'), ('J2', 'I1 + J2 เส้นคั่น ช่อง 12')]
    vx0, vy0, vx1, vy1 = c['view']; Z = 2
    cw, ch = (vx1 - vx0) * Z, (vy1 - vy0) * Z
    sheet = Image.new('RGB', (10 + 3 * (cw + 12), 10 + len(rows) * (ch + 52)), (24, 26, 30)); dr = ImageDraw.Draw(sheet)
    for ri, (st, L, rl) in enumerate(rows):
        for ci, (v, cl) in enumerate(cols):
            x, y = 10 + ci * (cw + 12), 10 + ri * (ch + 52)
            if v == 'J2' and st != '2_hl5':
                continue
            im, note = variant(R, st, L, v)
            dr.text((x, y), f'{R} · {rl} · {cl}' if ci == 0 else cl, fill=(255, 220, 120), font=T)
            dr.text((x, y + 22), note, fill=(200, 210, 220), font=T)
            sheet.paste(im.crop(c['view']).resize((cw, ch), Image.NEAREST), (x, y + 46))
    sheet.save(f'{OUT}/s339u4r-{R}-tribe-line-I1-J.png'); print(R, sheet.size)
