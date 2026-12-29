"""Set 376 audit (read-only, no save): every visible control in the hub pixel editor, paint + cut mode,
measured across many states; prints controls whose position moves. Usage: python audit_pos.py <base> <W> <H> <outdir>"""
import sys, json, pathlib
from playwright.sync_api import sync_playwright
base, W, H, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), pathlib.Path(sys.argv[4]); out.mkdir(parents=True, exist_ok=True)
OPEN = """async ([id, form]) => {
  const w = (ms) => new Promise(r => setTimeout(r, ms));
  [...document.querySelectorAll('button')].find(b => new RegExp('^' + id + '(?![0-9])').test(b.getAttribute('aria-label') || b.textContent.trim())).click(); await w(600);
  [...document.querySelectorAll('button')].find(b => b.textContent.trim() == 'ร่าง ' + form && b.offsetParent).click(); await w(600);
  [...document.querySelectorAll('button')].filter(b => b.textContent.trim() == 'แก้พิกเซล' && b.offsetParent)[0].click(); await w(1200);
}"""
SNAP = """() => {
  const root = document.querySelector('dialog[open]') || document.body, o = {}, seen = {};
  for (const e of root.querySelectorAll('button, input, select, label.small')) {
    if (e.closest('.pxed-cuttab, .pxed-sw, .pxed-part, .pxed-pal, .pxed-swatches')) continue;
    const r = e.getBoundingClientRect(), s = getComputedStyle(e);
    if (r.width < 1 || r.height < 1 || s.visibility === 'hidden' || !e.offsetParent) continue;
    let par = e.parentElement; while (par && par.hidden === false && par !== root && !(par.className && /pxed-[a-z]+/.test(par.className))) par = par.parentElement;
    const area = par && par.className ? (String(par.className).match(/pxed-[a-z0-9-]+/) || [''])[0] : '';
    let t = (e.getAttribute('aria-label') || e.textContent.trim() || e.title || e.type || '').replace(/\\s+/g, ' ').slice(0, 22);
    const k0 = area + '|' + t; seen[k0] = (seen[k0] || 0) + 1; const k = seen[k0] > 1 ? k0 + '#' + seen[k0] : k0;
    o[k] = [Math.round(r.left), Math.round(r.top), Math.round(r.width), Math.round(r.height)];
  }
  return o;
}"""
states = {}
def snap(pg, name): pg.wait_for_timeout(250); states[name] = pg.evaluate(SNAP)
def btn(pg, sel, text=None):
    loc = pg.locator(sel, has_text=text) if text else pg.locator(sel)
    loc.first.click(); pg.wait_for_timeout(200)
def exact(pg, text):
    pg.evaluate("(t) => [...(document.querySelector('dialog[open]')||document).querySelectorAll('button')].find(b => b.offsetParent && b.textContent.trim() === t).click()", text); pg.wait_for_timeout(250)
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={'width': W, 'height': H}); errs = []
    pg.on('pageerror', lambda e: errs.append(str(e))); pg.on('dialog', lambda d: d.dismiss())
    SRC = pathlib.Path('D:/GitHub/automon-arena/tools/asset-hub')  # current main front-end over the test-copy server (5188 runs older code)
    def serve(route):
        name = route.request.url.split('?')[0].rstrip('/').rsplit('/', 1)[-1]
        if name in ('', '127.0.0.1:5188'): name = 'index.html'
        f = SRC / name
        if name in ('index.html', 'app.js', 'style.css', 'cards.js', 'check.js') and f.exists(): route.fulfill(path=str(f))
        else: route.continue_()
    pg.route('**/*', serve)
    pg.goto(base); pg.wait_for_timeout(800)
    pg.evaluate("Object.keys(localStorage).filter(k => /^(pxedCut|pxedSteps)/.test(k)).forEach(k => localStorage.removeItem(k)); localStorage.setItem('pxedCutTab','0')")
    pg.evaluate(OPEN, ['HL-1', 3]); snap(pg, 'paint')
    for k in ['pen', 'erase', 'fill', 'rect', 'lasso', 'wand', 'dot', 'move', 'pen']:
        btn(pg, f'.pxed-rail button[data-k="{k}"]'); snap(pg, 'paint-' + k)
    pg.screenshot(path=str(out / f'paint-{W}.png'))
    btn(pg, '.pxed-cutb'); snap(pg, 'cut-look')
    for t in ['ระบายใส่ชิ้น', 'เทสีชิ้น', 'ตั้งจุดหมุน', 'ดู']: exact(pg, t); snap(pg, 'cut-' + t)
    exact(pg, '+ ชิ้นใหม่') if pg.evaluate("[...document.querySelectorAll('button')].some(b => b.offsetParent && b.textContent.trim() === '+ ชิ้นใหม่')") else None; snap(pg, 'cut-newpart')
    btn(pg, '.pxed-tabsw'); snap(pg, 'cut-table')
    # give frames 2..8 a move so labels change (table values; this browser's localStorage only)
    pg.evaluate("""() => { const ins = [...document.querySelectorAll('.pxed-cuttab tr')][1].querySelectorAll('input'); ins.forEach((el, k) => { if (k) { el.value = String(k); el.dispatchEvent(new Event('input', {bubbles:true})); el.dispatchEvent(new Event('change', {bubbles:true})); } }); }""")
    snap(pg, 'cut-values')
    for t in ['ซ้าย-ขวา', 'หมุน °', 'ขึ้น-ลง']: exact(pg, t); snap(pg, 'cut-tab-' + t)
    for i in range(8): exact(pg, '▶'); snap(pg, f'cut-step{i+2}')
    exact(pg, '▶ เล่น'); pg.wait_for_timeout(400); snap(pg, 'cut-playing')
    exact(pg, '⏸ หยุด') if pg.evaluate("[...document.querySelectorAll('button')].some(b => b.offsetParent && b.textContent.trim() === '⏸ หยุด')") else None; snap(pg, 'cut-stopped')
    exact(pg, '▶'); exact(pg, '▶'); snap(pg, 'cut-f3-look')
    pg.screenshot(path=str(out / f'cut-look-f3-{W}.png'))
    for k in ['pen', 'erase', 'fill', 'rect', 'move']:
        btn(pg, f'.pxed-rail button[data-k="{k}"]'); snap(pg, 'cut-rail-' + k)
    btn(pg, '.pxed-rail button[data-k="pen"]'); exact(pg, 'เฉพาะเฟรมนี้'); snap(pg, 'cut-pen-cf')
    exact(pg, '▶'); exact(pg, '▶'); snap(pg, 'cut-pen-cf-f3')
    cv = pg.locator('.pxed-cv').bounding_box(); pg.mouse.click(cv['x'] + cv['width'] / 2, cv['y'] + cv['height'] / 2); snap(pg, 'cut-pen-cf-drawn')
    pg.screenshot(path=str(out / f'cut-pen-cf-{W}.png'))
    exact(pg, 'ทุกเฟรม'); snap(pg, 'cut-pen-all')
    btn(pg, '.pxed-tabsw'); snap(pg, 'cut-table-off')
    b.close()
keys = sorted({k for s in states.values() for k in s})
moves, shows = [], []
for k in keys:
    have = [(n, s[k]) for n, s in states.items() if k in s]
    xs = [v[0] for _, v in have]; ys = [v[1] for _, v in have]; ws = [v[2] for _, v in have]
    dx, dy, dw = max(xs) - min(xs), max(ys) - min(ys), max(ws) - min(ws)
    if dx > 1 or dy > 1 or dw > 1:
        lo = min(have, key=lambda t: t[1][0] + t[1][1]); hi = max(have, key=lambda t: t[1][0] + t[1][1])
        moves.append(f'{k}: dx {dx} dy {dy} dw {dw} | {lo[0]} {lo[1][:3]} -> {hi[0]} {hi[1][:3]}')
    if len(have) != len(states): shows.append(f'{k}: in {len(have)}/{len(states)}')
print(f'== {W}x{H} states {len(states)} controls {len(keys)} pageerrors {len(errs)}')
print('-- MOVES'); print('\n'.join(moves))
(out / f'audit-{W}.json').write_text(json.dumps(states, ensure_ascii=False))
(out / f'shows-{W}.txt').write_text('\n'.join(shows), encoding='utf-8')
