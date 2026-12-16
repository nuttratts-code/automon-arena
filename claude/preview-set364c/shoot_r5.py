# set 364e r5 checks + shots: python -I shoot_r5.py <outdir> [base]
import sys, pathlib
from playwright.sync_api import sync_playwright
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
base = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5191'
errs, ok, bad = [], [], []
def check(name, cond, info=''):
    (ok if cond else bad).append(name); print(('PASS ' if cond else 'FAIL ') + name, info)
OPEN = """async () => {
  const w = (ms) => new Promise(r => setTimeout(r, ms));
  [...document.querySelectorAll('button')].find(b => /^HL-1/.test(b.getAttribute('aria-label') || b.textContent.trim())).click(); await w(500);
  [...document.querySelectorAll('button')].find(b => b.textContent.trim() == 'ร่าง 3' && b.offsetParent).click(); await w(500);
  [...document.querySelectorAll('button')].filter(b => b.textContent.trim() == 'แก้พิกเซล' && b.offsetParent)[0].click(); await w(1200);
}"""
SIG = "(() => { const c = document.querySelector('.pxed-cut-cv'); const d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data; let s = 0; for (let i = 0; i < d.length; i += 97) s = (s * 31 + d[i]) % 1000000007; return s; })()"
names = "[...document.querySelectorAll('.pxed-part')].map(r => r.children[2].textContent)"
rows = "[...document.querySelectorAll('.pxed-cuttab tr')].slice(1).map(r => r.querySelector('th').textContent)"
lbl = "document.querySelector('.pxed-cuttime .small.dim').textContent"
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(base); pg.wait_for_timeout(800)
    pg.evaluate("['pxedSteps','pxedCutTab','s364e-hl1'].forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    vis = pg.evaluate("[getComputedStyle(document.querySelector('.pxed-cut-cv')).display, getComputedStyle(document.querySelector('.pxed-cv')).display, document.querySelector('.pxed-cut-cv').width]")
    check('cut canvas shown, editor canvas hidden', vis[0] == 'block' and vis[1] == 'none', vis)
    check('frame label starts on 1 (★)', 'เฟรม 1/8 (★)' in pg.evaluate(lbl), pg.evaluate(lbl))
    pg.screenshot(path=str(out / 'R5-1-cut-look.png'))
    # ▶ plays: the picture changes over time, ⏸ stops
    s0 = pg.evaluate(SIG)
    pg.locator('.pxed-cuttime button.primary').click(); pg.wait_for_timeout(700)
    s1 = pg.evaluate(SIG); f1 = pg.evaluate(lbl)
    check('▶ plays: picture changed', s1 != s0, f1)
    check('▶ button says หยุด while playing', 'หยุด' in pg.locator('.pxed-cuttime button.primary').inner_text())
    pg.locator('.pxed-cuttime button.primary').click(); pg.wait_for_timeout(300)
    f2 = pg.evaluate(lbl); pg.wait_for_timeout(500)
    check('⏸ stops on a frame', pg.evaluate(lbl) == f2, f2)
    # table open: rows follow the parts list; drag the tail to the top → table follows
    pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(400)
    check('table rows = parts list order', pg.evaluate(names) == pg.evaluate(rows), pg.evaluate(names))
    vals = pg.evaluate("[...document.querySelectorAll('.pxed-cuttab tr')].slice(1).map(r => [r.querySelector('th').textContent, [...r.querySelectorAll('input')].map(i => +i.value)])")
    print('  start values (ขึ้น-ลง):', vals)
    check('C1 first values: head + body move up, legs 0', any(n == 'หัว' and min(v) == -1 for n, v in vals) and all(max(map(abs, v)) == 0 for n, v in vals if n.startswith('ขา')))
    g = pg.locator('.pxed-part').last.locator('.pxed-grip').bounding_box(); t = pg.locator('.pxed-part').first.bounding_box()
    pg.mouse.move(g['x'] + 5, g['y'] + 5); pg.mouse.down(); pg.mouse.move(g['x'] + 5, t['y'] + 3, steps=8); pg.mouse.up(); pg.wait_for_timeout(300)
    check('after drag: tail first in list', pg.evaluate(names)[0] == 'หาง', pg.evaluate(names))
    check('after drag: table rows follow', pg.evaluate(names) == pg.evaluate(rows), pg.evaluate(rows))
    # rotation tab + frame 5 via the header
    pg.locator('.pxed-cuttime .seg button', has_text='หมุน').click(); pg.wait_for_timeout(200)
    tail = pg.evaluate("[...[...document.querySelectorAll('.pxed-cuttab tr')].find(r => r.querySelector('th').textContent == 'หาง').querySelectorAll('input')].map(i => +i.value)")
    check('หมุน tab: tail wags (C1 8°, one frame late)', max(tail) == 8 and tail[1] == 0, tail)
    pg.locator('.pxed-cuttab th.pxed-fh').nth(7).click(); pg.wait_for_timeout(200)
    check('header click → frame 8', 'เฟรม 8/8' in pg.evaluate(lbl), pg.evaluate(lbl))
    pg.screenshot(path=str(out / 'R5-2-table-frame8.png'))
    # type a value: head frame 8 up/down = -3 → picture changes
    pg.locator('.pxed-cuttime .seg button', has_text='ขึ้น-ลง').click(); pg.wait_for_timeout(200)
    sA = pg.evaluate(SIG)
    inp = pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text='หัว')).locator('input').nth(7)
    inp.fill('-3'); inp.press('Enter'); inp.blur(); pg.wait_for_timeout(300)
    check('typed value moves the head', pg.evaluate(SIG) != sA)
    # swing helper on the selected row
    pg.locator('.pxed-cuttab th.pxed-rowh', has_text='ขา 1').click(); pg.wait_for_timeout(200)
    pg.locator('.pxed-wvin').first.fill('2'); pg.locator('.pxed-cutfold button', has_text='ใส่ในแถวนี้').click(); pg.wait_for_timeout(300)
    leg = pg.evaluate("[...[...document.querySelectorAll('.pxed-cuttab tr')].find(r => r.querySelector('th').textContent == 'ขา 1').querySelectorAll('input')].map(i => +i.value)")
    check('swing helper fills the chosen row', max(leg) == 2 and leg[0] == 0, leg)
    # paint: choose ขา 1, paint a body pixel → px count goes up, back on frame 1
    cnt = lambda: pg.evaluate("[...document.querySelectorAll('.pxed-part')].find(r => r.children[2].textContent == 'ขา 1').children[3].textContent")
    c0 = cnt()
    pg.locator('.pxed-cuttools .seg button', has_text='ระบายใส่ชิ้น').click(); pg.wait_for_timeout(200)
    check('paint tool goes to frame 1', 'เฟรม 1/8' in pg.evaluate(lbl))
    pg.locator('.pxed-cuttools .seg').nth(1).locator('button', has_text='3').click()
    bb = pg.locator('.pxed-cut-cv').bounding_box(); zz = bb['width'] / 56
    pg.mouse.move(bb['x'] + 28 * zz, bb['y'] + 36 * zz); pg.mouse.down(); pg.mouse.move(bb['x'] + 31 * zz, bb['y'] + 36 * zz, steps=4); pg.mouse.up(); pg.wait_for_timeout(300)
    c1 = cnt()
    check('ระบายใส่ชิ้น adds pixels to ขา 1', int(c1.split()[0]) > int(c0.split()[0]), f'{c0} → {c1}')
    pg.screenshot(path=str(out / 'R5-3-paint.png'))
    # pivot: choose หาง, click → row says หมุนตั้งเอง
    pg.locator('.pxed-part', has_text='หาง').click()
    pg.locator('.pxed-cuttools .seg button', has_text='ตั้งจุดหมุน').click(); pg.wait_for_timeout(200)
    pg.mouse.click(bb['x'] + 12 * zz, bb['y'] + 30 * zz); pg.wait_for_timeout(300)
    check('ตั้งจุดหมุน marks the part', 'หมุนตั้งเอง' in pg.locator('.pxed-part', has_text='หาง').inner_text())
    pg.screenshot(path=str(out / 'R5-4-pivot.png'))
    # remembered after reload; leaving cut mode stops the player
    pg.reload(); pg.wait_for_timeout(800); pg.evaluate(OPEN); pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    check('reload keeps the order + pivot', pg.evaluate(names)[0] == 'หาง' and 'หมุนตั้งเอง' in pg.locator('.pxed-part', has_text='หาง').inner_text(), pg.evaluate(names))
    pg.locator('.pxed-cuttime button.primary').click(); pg.wait_for_timeout(300)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(300)
    check('leaving cut mode stops ▶ and shows the editor canvas', '▶' in pg.locator('.pxed-cuttime button.primary').inner_text() and pg.evaluate("getComputedStyle(document.querySelector('.pxed-cv')).display") == 'block')
    pg.screenshot(path=str(out / 'R5-5-back-to-paint.png'))
    b.close()
check('no page errors', not errs, errs)
print(f'SUMMARY {len(ok)} / {len(ok) + len(bad)}')
