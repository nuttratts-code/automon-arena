# set 339zc: Give up text colour, today vs lighter red, normal + colour-blind. python s339zc_red.py <shots> <s342h/g> <out>
from s339zc_mock import *
if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    k, W, Hh = 2, 293, 62; cols = [('H1 ' + RED, RED), ('H2 #ff918c', '#ff918c')]
    im = Image.new('RGB', (260 + 5 * (W * k + 20), 70 + 2 * (Hh * k + 30)), T('#0c1319')); q = ImageDraw.Draw(im)
    L = np.asarray(nine('m338_lock', W, Hh, k).convert('RGB'), float)[31:93, 146:440].reshape(-1, 3); s = np.sort(L @ [.2126, .7152, .0722])
    worst = L[np.argsort(L @ [.2126, .7152, .0722])[int(len(L) * .99)]]
    for j, (n, c) in enumerate(cols):
        y = 70 + j * (Hh * k + 30); q.text((16, y + 40), n, font=F(34), fill=T(INK)); out = []
        for i, (nm, m) in enumerate(CB.items()):
            x = 260 + i * (W * k + 20)
            if j == 0: q.text((x, 10), nm, font=F(32), fill=T(GOLD))
            p = Image.new('RGBA', (W * k, Hh * k), T('#0c1319') + (255,)); button(p, 0, 0, W, Hh, TX['th']['yes'], k, 'm338_lock', c)
            im.paste(Image.fromarray(sim(p.convert('RGB'), m).round().astype('uint8')), (x, y))
            out.append(f"{cr(sim(T(c), m), sim(worst, m)):.1f}/{cr(sim(T(c), m), sim(L.mean(0), m)):.1f}")
        print(n, 'worst/mean', out)
    im.save(f'{O}/s339zc-red.png')
