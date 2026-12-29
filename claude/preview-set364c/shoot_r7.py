# set 364g r7 checks + shots: python -I shoot_r7.py <outdir> [base]
import sys, pathlib
from playwright.sync_api import sync_playwright
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
base = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5192'
errs, ok, bad = [], [], []
def check(name, cond, info=''):
    (ok if cond else bad).append(name); print(('PASS ' if cond else 'FAIL ') + name, info)
OPEN = """async ([id, form]) => {
  const w = (ms) => new Promise(r => setTimeout(r, ms));
  [...document.querySelectorAll('button')].find(b => new RegExp('^' + id + '(?![0-9])').test(b.getAttribute('aria-label') || b.textContent.trim())).click(); await w(600);
  [...document.querySelectorAll('button')].find(b => b.textContent.trim() == 'ร่าง ' + form && b.offsetParent).click(); await w(600);
  [...document.querySelectorAll('button')].filter(b => b.textContent.trim() == 'แก้พิกเซล' && b.offsetParent)[0].click(); await w(1200);
}"""
parts = "[...document.querySelectorAll('.pxed-part')].map(r => [r.children[2].textContent, r.querySelector('.sp').textContent])"
def names(pg): return [p[0] for p in pg.evaluate(parts)]
def pxs(pg): return {p[0]: int(p[1].split(' ')[0]) for p in pg.evaluate(parts)}
def row_vals(pg, n): return [i.input_value() for i in pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text=n)).locator('input').all()]
OPAQUE = "(() => { const c = document.querySelector('.pxed-cv'); return null; })()"
def open_cut(pg, id, form):
    pg.goto(base); pg.wait_for_timeout(700)
    pg.evaluate(OPEN, [id, form])
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
def tint_shot(pg, name):
    pg.locator('.pxed-cuttools .seg').first.locator('button', has_text='ระบายใส่ชิ้น').click(); pg.wait_for_timeout(250)
    pg.screenshot(path=str(out / name))
    pg.locator('.pxed-cuttools .seg').first.locator('button', has_text='ดู').click(); pg.wait_for_timeout(150)
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(base); pg.wait_for_timeout(600)
    pg.evaluate("Object.keys(localStorage).filter(k => /^s364[eg]/.test(k) || k == 'pxedCutTab').forEach(k => localStorage.removeItem(k)); localStorage.setItem('pxedCutTab', '1')")
    # HL-1 form 3: same guess as before + C1 HL-1 note values
    open_cut(pg, 'HL-1', 3)
    print('  HL-1:', pg.evaluate(parts))
    check('HL-1 f3: guessed parts', sorted(names(pg)) == sorted(['ตัว', 'หัว', 'หาง', 'ขา 1', 'ขา 2', 'ขา 3']), names(pg))
    check('HL-1: starts from the idle note (หัว frame 5–8 = -1 on ขึ้น-ลง)', row_vals(pg, 'หัว')[4:] == ['-1'] * 4, row_vals(pg, 'หัว'))
    check('HL-1 not mirrored', 'flipx' not in (pg.locator('.pxed-cut-cv').get_attribute('class') or ''))
    tint_shot(pg, 'R7-1-HL-1-f3.png')
    hl1 = pxs(pg)
    # HL-4 form 1 (⇋ on): its own picture, mirrored canvas, values all 0
    open_cut(pg, 'SF-1', 1)
    print('  SF-1:', pg.evaluate(parts))
    check('SF-1 f1: other picture → other parts', pxs(pg) != hl1, pxs(pg))
    check('SF-1: cut canvas mirrored like the editor', 'flipx' in (pg.locator('.pxed-cut-cv').get_attribute('class') or ''))
    allv = [v for n in names(pg) for v in row_vals(pg, n)]
    check('C1: SF-1 values all 0', set(allv) == {'0'}, set(allv))
    check('localStorage key per picture', pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('s364g:')).length") == 2,
          pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('s364g:'))"))
    tint_shot(pg, 'R7-2-SF-1-f1-mirrored.png')
    h0 = pxs(pg)
    pg.locator('.pxed-cutopts button', has_text='หัวอยู่อีกด้าน').click(); pg.wait_for_timeout(400)
    h1 = pxs(pg)
    check('หัวอยู่อีกด้าน: guess changes', h1 != h0, (h0, h1))
    tint_shot(pg, 'R7-3-SF-1-other-side.png')
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('Ctrl+Z after หัวอยู่อีกด้าน → first guess back', pxs(pg) == h0, pxs(pg))
    # screen values on a mirrored picture: ซ้าย-ขวา +3 on หัว frame 8 moves the head RIGHT on screen
    pg.locator('.pxed-cuttime .seg button', has_text='ซ้าย-ขวา').click(); pg.wait_for_timeout(150)
    inp = pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text='หัว')).locator('input').nth(7)
    inp.fill('3'); inp.press('Tab'); pg.wait_for_timeout(200)
    pg.locator('.pxed-cuttab th.pxed-fh').nth(7).click(); pg.wait_for_timeout(200)
    R = """(() => { const c = document.querySelector('.pxed-cut-cv'), g = c.getContext('2d'), d = g.getImageData(0, 0, c.width, c.height).data; let mx = -1;
      for (let y = 0; y < c.height; y += 2) for (let x = 0; x < c.width; x += 2) if (d[(y * c.width + x) * 4 + 3] === 255) { const sx = c.classList.contains('flipx') ? c.width - 1 - x : x; if (sx > mx) mx = sx; } return mx; })()"""
    right8 = pg.evaluate(R)
    pg.locator('.pxed-cuttab th.pxed-fh').nth(0).click(); pg.wait_for_timeout(200)
    right1 = pg.evaluate(R)
    check('mirrored picture: +3 ซ้าย-ขวา = head further right on screen', right8 > right1, (right1, right8))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(200)
    # WY-1 form 3 + SF-3 form 1: more guesses to look at
    open_cut(pg, 'WY-1', 3); print('  WY-1:', pg.evaluate(parts)); tint_shot(pg, 'R7-4-WY-1-f3.png')
    open_cut(pg, 'SF-3', 1); print('  SF-3:', pg.evaluate(parts)); tint_shot(pg, 'R7-5-SF-3-f1.png')
    # back to HL-1: its own state, not the last picture's
    open_cut(pg, 'HL-1', 3)
    check('HL-1 again: its own parts kept', pxs(pg) == hl1, pxs(pg))
    # r5/r6 work in this browser carries over once (old key s364e-hl1)
    pg.evaluate("""(() => { const k = Object.keys(localStorage).find(k => k.startsWith('s364g:HL-1:')); const s = JSON.parse(localStorage.getItem(k)); s.parts[0].name = 'หางเก่า'; delete s.side;
      localStorage.setItem('s364e-hl1', JSON.stringify(s)); localStorage.removeItem(k); })()""")
    open_cut(pg, 'HL-1', 3)
    check('old r5/r6 HL-1 state carried over', 'หางเก่า' in names(pg), names(pg))
    check('no page errors', not errs, errs[:3])
    b.close()
print(f'{len(ok)}/{len(ok) + len(bad)} passed')
