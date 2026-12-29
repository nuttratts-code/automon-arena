# set 339zi: draft for the ONE GPT call: target crops + our empty pieces + the 2 template pictures GPT would get. Nothing is sent from here.
# python s339zi_brief.py <shots root of 339zh> <s342h/g> <out dir>
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__)); os.environ.setdefault('PS339', os.path.join(HERE, '..'))
sys.path.insert(0, os.path.join(os.environ['PS339'], 's339zf')); sys.argv.append('sheet')
from s339zf_sheet import *
import s339zf_sheet as ZF
BG, KEY = (20, 23, 28), (0, 255, 0)
PNL = (136, 23, 1784, 255); PCUT = 26  # 1920: measured by the 339ze bake
msg_w = lambda t: round(M.P_M + 30 + 11 + tw(t, 27) + M.P_M)
tip_w = lambda tx: round(M.P_T + 44 + 14 + max([tw(s, 23, 'Regular') for s in tx['tb']] + [tw(tx['tt'], 28)]) + M.P_T)
REST = {'th': 'ย้ายตัวออกจากช่องพักก่อน', 'en': 'Move the extra unit first'}
WID = dict(msg=[msg_w(TX[l]['warn']) for l in TX] + [msg_w(REST[l]) for l in REST], tip=[tip_w(TX[l]) for l in TX])
MSG, TIP = (max(WID['msg']), 56), (max(WID['tip']), 136)  # widest text wins, shorter ones shorten the plain middle
win = lambda k: plate(664, 296, 24, k, M.DS['win'])
msg = lambda k: plate(*MSG, 15, k, M.DS['msg'])
tip = lambda k: plate(*TIP, 17, k, M.DS['tip'])
pan = lambda k: plate(PNL[2] - PNL[0], PNL[3] - PNL[1], PCUT, k, ZF.Z.PANEL)
def nine(im, w, h, m, c):
    """9-slice as the game's NineFrame does: corner m px of the texture drawn c px big"""
    out = Image.new('RGBA', (w, h)); W, H_ = im.size; sx, dx = (0, m, W - m, W), (0, c, w - c, w); sy, dy = (0, m, H_ - m, H_), (0, c, h - c, h)
    for i in range(3):
        for j in range(3): out.paste(im.crop((sx[i], sy[j], sx[i + 1], sy[j + 1])).resize((dx[i + 1] - dx[i], dy[j + 1] - dy[j]), Image.LANCZOS), (dx[i], dy[j]))
    return out
def strip(k, keep=44):
    """odds strip S1, only its lower part (the top is hidden behind the panel)"""
    w, h, c = round(519.5 * k), round(67.9 * k), round(29 * .22069 * 2.2110 * k)
    a = nine(Image.open(UI + 'plate_d1_odds_fill.png').convert('RGBA'), w, h, 29, c); a.alpha_composite(nine(Image.open(f'{R}/1920x1080/plates/odds-s1.png').convert('RGBA'), w, h, 29, c))
    return a.crop((0, h - round(keep * k), w, h))
def flat(p, bg):
    c = Image.new('RGBA', p.size, bg + (255,)); c.alpha_composite(p); return c.convert('RGB')
def solid(p):
    a = np.asarray(p).copy(); a[..., 3] = np.where(a[..., 3] > 235, 255, a[..., 3]); return Image.fromarray(a)  # 97 % body -> opaque, so the key colour does not shine through
def opaque(p):
    a = np.asarray(p).astype(float); al = a[..., 3]; a[..., 3] = np.clip(al / np.median(al[al > 60]), 0, 1) * 255; return Image.fromarray(np.round(a).astype('uint8'))  # the strip body is see-through in the game
def templates():
    k = 1.9; g1 = Image.new('RGB', (1536, 1024), KEY); w, t, m = [flat(solid(f(k)), KEY) for f in (win, tip, msg)]
    x0 = (1536 - w.width) // 2; g1.paste(w, (x0, 60)); g1.paste(t, (34, 700)); y = 700 + (t.height - m.height) // 2; g1.paste(m, (1536 - 34 - m.width, y))
    assert 34 + t.width + 30 < 1536 - 34 - m.width, (t.width, m.width)
    k = 1.7; p = flat(solid(pan(k)), KEY); n = 1456; g2 = Image.new('RGB', (1536, 1024), KEY); s = flat(opaque(strip(2.6)), KEY); gap = (1024 - 2 * p.height - s.height) // 4
    g2.paste(p.crop((0, 0, n, p.height)), (40, gap)); g2.paste(p.crop((p.width - n, 0, p.width, p.height)), (40, 2 * gap + p.height)); g2.paste(s, (40, 3 * gap + 2 * p.height))
    g1.save(f'{O}/s339zi-gpt-1-popups.png'); g2.save(f'{O}/s339zi-gpt-2-shop.png')
    print('window', w.size, 'tip', t.size, 'msg', m.size, 'panel half', (n, p.height), 'shared middle px on screen', round((2 * n - p.width) / 1.7), 'strip', s.size, 'gap', gap); return g1, g2
def targets():
    z = 1.0; out = {}
    im = shot('1920', 'th', 's1').convert('RGBA'); d = rects('1920', 'th'); sc = dict(SC['1920'], heart=((d['Lives'][0] + d['Lives'][2]) / 2, d['Lives'][1]), bench=d['n_0'][0] + 9)
    tx = dict(TX['th']); tx['tt'] = tx['tt'].replace('5/5', '4/5'); out['pan'] = im.crop((110, 5, 1810, 300)); out['str'] = im.crop((130, 235, 690, 300))
    a = im.copy(); M.d_tip(a, tx, sc, 1, z, (0, 0)); out['tip'] = a.crop((24, 770, 424, 1061))
    a = im.copy(); M.d_message(a, dict(tx, warn=REST['th']), sc, 1, z, (0, 0)); out['msg'] = a.crop((1500, 790, 1920, 1061))
    out['win'] = shot('1920', 'th', 'now', 'gu').crop((600, 480, 1320, 850)); return {k: v.convert('RGB') for k, v in out.items()}
def sheet(t):
    """left: how it sits in the game · right: our empty piece, same scale; panel + strip stacked under"""
    rows = [('1 หน้าต่างยอมแพ้ · ขอบทอง (มีปุ่มกด)', 'win', win), ('2 กรอบอธิบายชีวิต · ขอบเงิน', 'tip', tip), ('3 กรอบข้อความเหนือปุ่มเริ่มสู้ · ขอบเงิน', 'msg', msg)]
    H0 = 60 + sum(max(t[k].height, 320 if k == 'win' else 200) + 60 for _, k, _ in rows); im = Image.new('RGB', (1740, H0 + 2 * (295 + 60) + 65 * 2 + 70 + 150), BG); lab(im, (20, 10), 'ภาพเป้าหมายในเกม'); lab(im, (900, 10), 'ชิ้นเปล่าของเรา (ขนาดจริง 1920)'); y = 60
    for name, k, f in rows:
        lab(im, (20, y), name, 24); im.paste(t[k], (20, y + 36)); p = f(1); h = max(t[k].height, 200); im.paste(flat(p, (74, 84, 72)).resize(p.size), (900, y + 36 + max(0, (t[k].height - p.height) // 2))); y += h + 60
    lab(im, (20, y), '4 แผงร้าน C1 · ขอบทอง', 24); im.paste(t['pan'], (20, y + 36)); y += 36 + 295 + 14; p = pan(1); im.paste(flat(p, (74, 84, 72)), (46, y)); y += p.height + 20
    lab(im, (20, y), '5 แถบโอกาส B4 + S1 (ซ้าย = ในเกม · ขวา = ชิ้นเปล่า) ขยาย ×1.5', 24); a = t['str'].resize((840, 98), Image.LANCZOS); im.paste(a, (20, y + 36)); im.paste(flat(strip(1.5), (74, 84, 72)), (900, y + 52)); y += 36 + 98 + 20
    im.crop((0, 0, 1740, y)).save(f'{O}/s339zi-1-target-ours.png')
def thick():
    """line thickness: ours now · twice as thick (what GPT tends to do), real size + corner x4"""
    im = Image.new('RGB', (1500, 900), BG)
    for i, (n, l, ls) in enumerate([('เส้นบางแบบที่ตกลง (2.2 / 1.6 จุด)', 2.2, 1.6), ('เส้นหนาขึ้นเป็น 4 / 3 จุด', 4, 3)]):
        X = 20 + i * 740; lab(im, (X, 10), n, 26); a = plate(664, 296, 24, 1, dict(M.DS['win'], line=l)); b = plate(*MSG, 15, 1, dict(M.DS['msg'], line=ls))
        im.paste(flat(a, (74, 84, 72)), (X, 60)); im.paste(flat(b, (74, 84, 72)), (X, 376)); im.paste(flat(a, (74, 84, 72)).crop((0, 0, 166, 100)).resize((664, 400), Image.NEAREST), (X, 480))
    im.save(f'{O}/s339zi-2-line.png')
def zoom():
    im = Image.new('RGB', (1640, 1000), BG); K = 6; Q = [('มุมทอง หน้าต่าง', win(1), (0, 0)), ('มุมล่างขวา หน้าต่าง', win(1), (664 - 130, 296 - 75)), ('มุมเงิน กรอบชีวิต', tip(1), (0, 0)), ('มุมล่างขวา แถบโอกาส', strip(1), (519 - 130, 44 - 44))]
    for i, (n, p, (x, y)) in enumerate(Q):
        X, Y = 20 + i % 2 * 810, i // 2 * 500; lab(im, (X, Y + 4), n + ' ×6', 26); im.paste(flat(p, (74, 84, 72)).crop((x, y, x + 130, y + 75)).resize((780, 450), Image.NEAREST), (X, Y + 44))
    im.save(f'{O}/zoom.png')
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8'); print('widths', WID); templates(); sheet(targets()); thick(); zoom()
