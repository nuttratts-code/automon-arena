# set 339zc: rest-slot warning in the mixed design: nothing before the press, message over the black Fight button after it.
# python s339zc_xs.py <shots root holding x1920x1080 + x1600x900> <s342h/g> <out>
from s339zc_mock import *
XT = {'th2': dict(warn='ช่องพักยังไม่ว่าง'), 'th': dict(warn='ย้ายตัวออกจากช่องพักก่อน'), 'en': dict(warn='Move the extra unit first')}
C = (1400, 760, 1920, 1060)
def shot(lang, s): return Image.open(f"{R}/{SC[s]['d'].replace('b1', 'x1')}/{lang[:2]}-xs.png").convert('RGBA')
if __name__ == '__main__':
    k = 1.5; w, h = round(520 * k), round(300 * k); g = 24
    im = Image.new('RGB', (4 * (w + g) + g, h + 98), (20, 23, 28)); q = ImageDraw.Draw(im)
    for i, (lang, press) in enumerate((('th', 0), ('th', 1), ('th2', 1), ('en', 1))):
        p = shot(lang, '1920').crop(C).resize((w, h), Image.LANCZOS)
        if press: d_message(p, XT[lang], SC['1920'], k, 1.0, C[:2])
        x = g + i * (w + g); im.paste(p.convert('RGB'), (x, 74))
        q.text((x, 10), ('ก่อนกด', 'J1 หลังกด (ข้อความเดิม)', 'J2 หลังกด (ข้อความสั้น)', 'English หลังกด')[i], font=F(36), fill=T(GOLD))
    im.save(f'{O}/s339zc-2-restslot.png')
    for lang, s in (('th', '1920'), ('en', '1600')):
        p = shot(lang, s); d_message(p, XT[lang], SC[s], 1, SC[s]['u'] / 2.2110, (0, 0)); p.convert('RGB').save(f'{O}/s339zc-xs-full-{lang}-{s}.png')
    for lang in XT: print(lang, 'message width', round(2 * P_M + 41 + tw(XT[lang]['warn'], 27)), 'of Fight', SC['1920']['fight'][2])
