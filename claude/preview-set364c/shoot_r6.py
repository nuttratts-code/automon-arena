# set 364f r6 checks + shots: python -I shoot_r6.py <outdir> [base]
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
parts = "[...document.querySelectorAll('.pxed-part')].map(r => [r.children[2].textContent, r.querySelector('.sp').textContent, !!r.querySelector('.pxed-del')])"
rows = "[...document.querySelectorAll('.pxed-cuttab tr')].slice(1).map(r => r.querySelector('th').textContent)"
hdr = "[...document.querySelectorAll('.pxed-head button')].filter(b => /^(ย้อน|ทำซ้ำ)$/.test(b.textContent.trim())).map(b => b.disabled)"
def names(pg): return [p[0] for p in pg.evaluate(parts)]
def px(pg, n): return next(int(p[1].split(' ')[0]) for p in pg.evaluate(parts) if p[0] == n)
def head_btn(pg, t): return pg.locator('.pxed-head button', has_text=t).first
def off_input(pg): pg.evaluate("document.activeElement && document.activeElement.blur()")
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(base); pg.wait_for_timeout(800)
    pg.evaluate("['pxedSteps','pxedCutTab','s364e-hl1'].forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    P0 = pg.evaluate(parts); print('  parts:', P0)
    check('✕ on every row except ตัว', all(d == (n != 'ตัว') for n, _, d in P0))
    check('header ย้อน/ทำซ้ำ off at start of cut mode', pg.evaluate(hdr) == [True, True], pg.evaluate(hdr))
    pg.screenshot(path=str(out / 'R6-1-cut-delete-buttons.png'))
    body0, tail0 = px(pg, 'ตัว'), px(pg, 'หาง')
    # B1 + C1: ✕ on หาง → row gone, its pixels join ตัว, table row gone
    pg.locator('.pxed-part', has_text='หาง').locator('.pxed-del').click(); pg.wait_for_timeout(300)
    pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(400)
    check('✕ หาง: row gone', 'หาง' not in names(pg), names(pg))
    check('C1: tail pixels went to ตัว', px(pg, 'ตัว') == body0 + tail0, (body0, tail0, px(pg, 'ตัว')))
    check('table rows follow the list after delete', names(pg) == pg.evaluate(rows), pg.evaluate(rows))
    check('header ย้อน on after delete', pg.evaluate(hdr) == [False, True], pg.evaluate(hdr))
    pg.screenshot(path=str(out / 'R6-2-tail-deleted.png'))
    # D1: header ย้อน brings it back, Ctrl+Y deletes again, Ctrl+Z back
    head_btn(pg, 'ย้อน').click(); pg.wait_for_timeout(300)
    check('ย้อน (header): หาง back + ตัว px back', 'หาง' in names(pg) and px(pg, 'ตัว') == body0, (names(pg), px(pg, 'ตัว')))
    check('table row หาง back', 'หาง' in pg.evaluate(rows))
    pg.keyboard.press('Control+y'); pg.wait_for_timeout(300)
    check('Ctrl+Y: หาง deleted again', 'หาง' not in names(pg))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('Ctrl+Z: หาง back again', 'หาง' in names(pg))
    # D1: a typed table value is one step
    inp = pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text='หัว')).locator('input').nth(7)
    v0 = inp.input_value(); inp.fill('-3'); inp.press('Tab'); pg.wait_for_timeout(300); off_input(pg)
    v1 = pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text='หัว')).locator('input').nth(7).input_value()
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    v2 = pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text='หัว')).locator('input').nth(7).input_value()
    check('table value: typed then Ctrl+Z restores', v1 == '-3' and v2 == v0, (v0, v1, v2))
    pg.keyboard.press('Control+y'); pg.wait_for_timeout(300)
    v3 = pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text='หัว')).locator('input').nth(7).input_value()
    check('table value: Ctrl+Y redoes', v3 == '-3', v3)
    # D1: one paint stroke = one step
    pg.locator('.pxed-part', has_text='หัว').click(); pg.wait_for_timeout(150)
    pg.locator('.pxed-cuttools .seg').first.locator('button', has_text='ระบายใส่ชิ้น').click(); pg.wait_for_timeout(200)
    r = pg.locator('.pxed-cut-cv').bounding_box()
    head0 = px(pg, 'หัว')
    pg.mouse.move(r['x'] + r['width'] * 0.45, r['y'] + r['height'] * 0.55); pg.mouse.down()
    pg.mouse.move(r['x'] + r['width'] * 0.60, r['y'] + r['height'] * 0.55, steps=10); pg.mouse.up(); pg.wait_for_timeout(300)
    head1 = px(pg, 'หัว')
    head_btn(pg, 'ย้อน').click(); pg.wait_for_timeout(300)
    check('paint stroke = one step, ย้อน restores', head1 > head0 and px(pg, 'หัว') == head0, (head0, head1, px(pg, 'หัว')))
    # D1: pivot
    pg.locator('.pxed-cuttools .seg').first.locator('button', has_text='ตั้งจุดหมุน').click(); pg.wait_for_timeout(200)
    pg.mouse.click(r['x'] + r['width'] * 0.7, r['y'] + r['height'] * 0.5); pg.wait_for_timeout(300)
    set1 = any('หมุนตั้งเอง' in q[1] for q in pg.evaluate(parts))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('pivot set then Ctrl+Z clears it', set1 and not any('หมุนตั้งเอง' in q[1] for q in pg.evaluate(parts)))
    # D1: drag order
    n0 = names(pg)
    g = pg.locator('.pxed-part').last.locator('.pxed-grip').bounding_box(); t = pg.locator('.pxed-part').first.bounding_box()
    pg.mouse.move(g['x'] + 5, g['y'] + 5); pg.mouse.down(); pg.mouse.move(g['x'] + 5, t['y'] + 3, steps=8); pg.mouse.up(); pg.wait_for_timeout(300)
    n1 = names(pg)
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('row order drag then Ctrl+Z restores', n1 != n0 and names(pg) == n0 and pg.evaluate(rows) == n0, (n0, n1, names(pg)))
    # delete the selected part → selection goes to ตัว
    pg.locator('.pxed-part', has_text='ขา 1').click(); pg.wait_for_timeout(150)
    pg.locator('.pxed-part', has_text='ขา 1').locator('.pxed-del').click(); pg.wait_for_timeout(300)
    check('deleting the chosen part selects ตัว', pg.evaluate("document.querySelector('.pxed-part.on').children[2].textContent") == 'ตัว')
    pg.locator('.pxed-cuttools .seg').first.locator('button', has_text='ดู').click(); pg.wait_for_timeout(200)
    pg.screenshot(path=str(out / 'R6-3-after-undo-steps.png'))
    head_btn(pg, 'ย้อน').click(); pg.wait_for_timeout(300)
    check('ย้อน brings ขา 1 back', 'ขา 1' in names(pg))
    # back to paint mode: header buttons follow the drawing history again; Ctrl+Z there leaves the parts alone
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(400)
    check('paint mode: header ย้อน/ทำซ้ำ = drawing history (off, nothing drawn)', pg.evaluate(hdr) == [True, True], pg.evaluate(hdr))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(200)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(400)
    check('cut history kept after leaving + Ctrl+Z in paint mode', 'ขา 1' in names(pg) and pg.evaluate(hdr)[0] is False, (names(pg), pg.evaluate(hdr)))
    check('no page errors', not errs, errs)
    b.close()
print(f'{len(ok)}/{len(ok) + len(bad)} checks passed'); sys.exit(1 if bad else 0)
