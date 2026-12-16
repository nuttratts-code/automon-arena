# set 364g r8 checks + shots: python -I shoot_r8.py <outdir> [base]   (writes 2 new frames rounds into the TEST hub copy)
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
# the newest round of an item + its PNG compared frame by frame with the still it came from
LAST = """async ([id, still]) => {
  const r = hub.items[id].rounds.at(-1), img = new Image(); img.src = fileUrl(r.file); await img.decode();
  const s = new Image(); s.src = fileUrl(still); await s.decode();
  const c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = img.naturalHeight; const g = c.getContext('2d'); g.drawImage(img, 0, 0);
  const k = document.createElement('canvas'); k.width = s.naturalWidth; k.height = s.naturalHeight; const kg = k.getContext('2d'); kg.drawImage(s, 0, 0);
  const m = r.meta, sd = kg.getImageData(0, 0, k.width, k.height).data;
  const same = (f) => { const d = g.getImageData(f * m.fw + m.pad[0], m.pad[1], k.width, k.height).data; let n = 0; for (let i = 0; i < d.length; i++) if (d[i] !== sd[i]) n++; return n; };
  return { slot: r.slot, star: !!r.star, flip: !!r.flip, form: r.form, note: r.note, meta: m, w: img.naturalWidth, h: img.naturalHeight, sw: k.width, sh: k.height, diff1: same(0), diff8: same(m.n - 1) };
}"""
STILL = "(id) => { const it = hub.items[id]; return usedPic(it, ui.form).file; }"
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(base); pg.wait_for_timeout(600)
    pg.evaluate("Object.keys(localStorage).filter(k => /^s364[eg]/.test(k)).forEach(k => localStorage.removeItem(k)); localStorage.setItem('pxedCutTab', '1')")
    for id, form, shot in (('HL-1', 3, 'R8-1'), ('SF-1', 1, 'R8-3')):
        pg.goto(base); pg.wait_for_timeout(600)
        pg.evaluate(OPEN, [id, form]); still = pg.evaluate(STILL, id)
        n0 = pg.evaluate(f"hub.items['{id}'].rounds.length")
        pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
        bake = pg.locator('.pxed-bake')
        check(f'{id}: บันทึกเป็นเฟรม at the end of the player row', bake.is_visible() and pg.evaluate("document.querySelector('.pxed-cuttime .row').lastElementChild.classList.contains('pxed-bake')"))
        if id == 'HL-1': pg.screenshot(path=str(out / 'R8-0-button.png'))
        bake.click(); pg.wait_for_timeout(2500)
        check(f'{id}: F1 editor closed', not pg.evaluate("[...document.querySelectorAll('dialog')].some(d => d.open)"))
        L = pg.evaluate(LAST, [id, still]); print('  ', {k: v for k, v in L.items() if k != 'note'}, L['note'])
        check(f'{id}: one new round', pg.evaluate(f"hub.items['{id}'].rounds.length") == n0 + 1)
        check(f'{id}: frames round, form {form}, E1 not starred', L['slot'] == 'frames' and L['form'] == form and not L['star'], (L['slot'], L['form'], L['star']))
        check(f'{id}: G1 pad 12/12/12/2, 8 frames, ms 150, ไป-กลับ', L['meta']['pad'] == [12, 12, 12, 2] and L['meta']['n'] == 8 and L['meta']['ms'] == 150 and L['meta'].get('pingpong') is True
              and L['w'] == 8 * (L['sw'] + 24) and L['h'] == L['sh'] + 14, L['meta'])
        check(f'{id}: frame 1 = the ★ exactly', L['diff1'] == 0, L['diff1'])
        if id == 'HL-1': check('HL-1: frame 8 moved (note values)', L['diff8'] > 0, L['diff8'])
        check(f'{id}: flip follows the picture', L['flip'] == (id == 'SF-1'), L['flip'])
        check(f'{id}: hub shows the frames step with the new round', pg.evaluate("ui.step") == 'frames' and pg.evaluate(f"ui.sel == hub.items['{id}'].rounds.at(-1).id"), (pg.evaluate("ui.step"), pg.evaluate("ui.sel")))
        pg.wait_for_timeout(600); pg.screenshot(path=str(out / f'{shot}-{id}-hub-frames.png'))
    check('no page errors', not errs, errs[:3])
    b.close()
print(f'{len(ok)}/{len(ok) + len(bad)} passed')
