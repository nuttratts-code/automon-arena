# set 364d r4 shots: python -I shoot_r4.py <outdir> [base]
import sys, pathlib
from playwright.sync_api import sync_playwright
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
base = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5190'
errs = []
OPEN = """async () => {
  const w = (ms) => new Promise(r => setTimeout(r, ms));
  [...document.querySelectorAll('button')].find(b => /^HL-1/.test(b.getAttribute('aria-label') || b.textContent.trim())).click(); await w(500);
  [...document.querySelectorAll('button')].find(b => b.textContent.trim() == 'ร่าง 3' && b.offsetParent).click(); await w(500);
  [...document.querySelectorAll('button')].filter(b => b.textContent.trim() == 'แก้พิกเซล' && b.offsetParent)[0].click(); await w(1200);
}"""
def zoom(pg):
    return pg.evaluate("[...document.querySelectorAll('.pxed-viewbar *')].map(e => e.textContent.trim()).find(t => /^×\\d+$/.test(t))")
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(base); pg.wait_for_timeout(800)
    pg.evaluate("localStorage.removeItem('pxedSteps'); localStorage.removeItem('pxedCutTab')")
    pg.evaluate(OPEN)
    print('paint mode zoom', zoom(pg), 'tab row hidden', pg.evaluate("document.querySelector('.pxed-tabs').hidden"))
    pg.screenshot(path=str(out / 'R4-0-paint.png'))
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    print('cut, table closed (first time) zoom', zoom(pg), 'hidden', pg.evaluate("document.querySelector('.pxed-cutfold').hidden"))
    pg.screenshot(path=str(out / 'R4-1-cut-closed.png'))
    pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(500)
    print('cut, table open zoom', zoom(pg), 'stored', pg.evaluate("localStorage.getItem('pxedCutTab')"))
    pg.screenshot(path=str(out / 'R4-2-cut-open.png'))
    # remembered: reload, reopen, cut mode -> still open
    pg.reload(); pg.wait_for_timeout(800); pg.evaluate(OPEN)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    print('after reload open =', not pg.evaluate("document.querySelector('.pxed-cutfold').hidden"))
    pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300)
    print('switched off, stored', pg.evaluate("localStorage.getItem('pxedCutTab')"))
    # copied piece open -> the tab row comes back
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(400)
    pg.locator('.pxed-rail button', has_text='เลือก ▭').click()
    bb = pg.locator('.pxed-stage canvas').first.bounding_box()
    cx, cy = bb['x'] + bb['width'] / 2, bb['y'] + bb['height'] / 2
    pg.mouse.move(cx - 40, cy - 40); pg.mouse.down(); pg.mouse.move(cx + 40, cy + 40, steps=5); pg.mouse.up()
    pg.keyboard.press('Control+c'); pg.wait_for_timeout(400)
    print('after copy: tab row shown =', not pg.evaluate("document.querySelector('.pxed-tabs').hidden"), pg.locator('.pxed-tabs').is_visible())
    pg.screenshot(path=str(out / 'R4-3-piece-open.png'))
    b.close()
print('page errors:', errs)
