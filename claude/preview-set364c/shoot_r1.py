# set 364c r1 shots: python -I shoot_r1.py <outdir> [base]
import sys, pathlib
from playwright.sync_api import sync_playwright
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
base = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5190'
errs = []
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(base); pg.wait_for_timeout(800)
    pg.evaluate("localStorage.removeItem('pxedSteps')")
    pg.evaluate("""async () => {
      const w = (ms) => new Promise(r => setTimeout(r, ms));
      [...document.querySelectorAll('button')].find(b => /^HL-1/.test(b.getAttribute('aria-label') || b.textContent.trim())).click(); await w(500);
      [...document.querySelectorAll('button')].find(b => b.textContent.trim() == 'ร่าง 3' && b.offsetParent).click(); await w(500);
      [...document.querySelectorAll('button')].filter(b => b.textContent.trim() == 'แก้พิกเซล' && b.offsetParent)[0].click(); await w(1200);
    }""")
    pg.screenshot(path=str(out / 'R1-1-default.png'))
    pg.get_by_role('switch', name='ทำตามขั้น').click(); pg.wait_for_timeout(400)
    pg.screenshot(path=str(out / 'R1-2-steps-on.png'))
    pg.get_by_role('switch', name='ทำตามขั้น').click(); pg.wait_for_timeout(200)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    pg.screenshot(path=str(out / 'R1-3-cutout.png'))
    # remembered? reopen check
    on = pg.evaluate("localStorage.getItem('pxedSteps')")
    print('pxedSteps after off =', on)
    b.close()
print('page errors:', errs)
