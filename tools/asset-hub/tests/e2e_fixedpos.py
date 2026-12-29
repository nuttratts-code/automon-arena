"""Set 376 H1 (owner F1 G1 H1): clickable controls in the hub pixel editor stay put.
Every visible button / input / select / small label of the editor is measured in many states (paint tools, cut tools,
new part, table values, value tabs, frame steps, play, left-rail tools in cut mode) at 1600x900 and 1100x800.
FAIL when a control moves more than 1 px (x, y or width) between states. Allowed: table open vs closed moves controls
under the picture up/down only (G1, the owner's own switch); rows inside the parts list / table / swatches are not measured.
Also: ตัดชิ้น has no ทุกเฟรม button (F1), the rail tools show the fixed label "วาดเฉพาะเฟรมนี้" (E1) and picking ดินสอ on
frame 3 keeps frame 3 on the screen (the old ทุกเฟรม path jumped to frame 1).
Set 376 E1: every visible control in the option bar above the picture (.pxed-optbar) is clickable in every state —
the point at its centre is inside the window and hits the control itself (no overflow cut, no panel on top) — at
1600x900, 1100x800 and 390x844 (390 checks clickable + page errors only: the phone layout is its own).
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_fixedpos.py <outdir> [base]  (default 127.0.0.1:5188)
Reads HL-1 form 3; saves nothing (cut state lives in this browser's localStorage)."""
import sys, json, pathlib
from playwright.sync_api import sync_playwright
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
base = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5188'
res = []
def check(name, cond, info=''):
    res.append(bool(cond)); print(('PASS ' if cond else 'FAIL ') + name + (f'  [{info}]' if info != '' else ''))
OPEN = """async ([id, form]) => {
  const w = (ms) => new Promise(r => setTimeout(r, ms));
  [...document.querySelectorAll('button')].find(b => new RegExp('^' + id + '(?![0-9])').test(b.getAttribute('aria-label') || b.textContent.trim())).click(); await w(600);
  [...document.querySelectorAll('button')].find(b => b.textContent.trim() == 'ร่าง ' + form && b.offsetParent).click(); await w(600);
  [...document.querySelectorAll('button')].filter(b => b.textContent.trim() == 'แก้พิกเซล' && b.offsetParent)[0].click(); await w(1200);
}"""
# key = area class + label; play/stop and similar swaps get their own key, so only true moves count
SNAP = """() => {
  const root = document.querySelector('dialog[open]') || document.body, o = {}, seen = {};
  for (const e of root.querySelectorAll('button, input, select, label.small')) {
    if (e.closest('.pxed-cuttab, .pxed-sw, .pxed-part, .pxed-pal, .pxed-swatches')) continue;
    const r = e.getBoundingClientRect(), s = getComputedStyle(e);
    if (r.width < 1 || r.height < 1 || s.visibility === 'hidden' || !e.offsetParent) continue;
    let par = e.parentElement; while (par && par !== root && !(par.className && /pxed-[a-z]+/.test(par.className))) par = par.parentElement;
    const area = par && par.className ? (String(par.className).match(/pxed-[a-z0-9-]+/) || [''])[0] : '';
    const t = (e.getAttribute('aria-label') || e.textContent.trim() || e.title || e.type || '').replace(/\\s+/g, ' ').slice(0, 22);
    const k0 = area + '|' + t; seen[k0] = (seen[k0] || 0) + 1; const k = seen[k0] > 1 ? k0 + '#' + seen[k0] : k0;
    o[k] = [Math.round(r.left), Math.round(r.top), Math.round(r.width)];
  }
  return o;
}"""
UNDER = ('pxed-viewbar', 'pxed-cuttime', 'pxed-cutfold', 'pxed-wv')
PAGE = ('pxed-moverow', 'pxed-float')  # ย้ายส่วน's own row sits after the page's own buttons: same spot within each page (paint / ตัดชิ้น)
# E1: controls in the option bar that cannot be clicked (centre outside the window or covered / cut by overflow)
CLICK = """() => {
  const root = document.querySelector('dialog[open]') || document.body, bad = [], bar = root.querySelector('.pxed-optbar');
  if (bar) bar.scrollIntoView({ block: 'nearest' });  // a scrolled-away bar is not a clipped bar (390: the table scrolls the page)
  for (const e of root.querySelectorAll('.pxed-optbar button, .pxed-optbar input, .pxed-optbar select, .pxed-optbar label, .pxed-optbar .pxed-pflbl')) {
    const r = e.getBoundingClientRect(), s = getComputedStyle(e);
    if (r.width < 1 || r.height < 1 || s.visibility === 'hidden' || !e.offsetParent) continue;
    const x = r.left + r.width / 2, y = r.top + r.height / 2;
    const hit = (x >= 0 && y >= 0 && x < innerWidth && y < innerHeight) ? document.elementFromPoint(x, y) : null;
    if (!hit || !(e === hit || e.contains(hit))) bad.push((e.getAttribute('aria-label') || e.textContent.trim() || e.title || e.type || '').replace(/\\s+/g, ' ').slice(0, 22));
  }
  return bad;
}"""
FRL = "document.querySelector('.pxed-cuttime .small.dim').textContent"
def has(pg, t): return pg.evaluate("(t) => [...(document.querySelector('dialog[open]')||document).querySelectorAll('button')].some(b => b.offsetParent && b.textContent.trim() === t)", t)
def exact(pg, t):
    pg.evaluate("(t) => [...(document.querySelector('dialog[open]')||document).querySelectorAll('button')].find(b => b.offsetParent && b.textContent.trim() === t).click()", t); pg.wait_for_timeout(250)
def run(W, H, moves_check=True):
    states, tab, unclick = {}, {}, {}
    def snap(name, t=False):
        pg.wait_for_timeout(250); states[name] = pg.evaluate(SNAP); tab[name] = t
        bad = pg.evaluate(CLICK)
        if bad: unclick[name] = bad
    def rail(k): pg.locator(f'.pxed-rail button[data-k="{k}"]').click(); pg.wait_for_timeout(200)
    with sync_playwright() as p:
        b = p.chromium.launch(); pg = b.new_page(viewport={'width': W, 'height': H}); errs = []
        pg.on('pageerror', lambda e: errs.append(str(e))); pg.on('dialog', lambda d: d.dismiss())
        pg.goto(base); pg.wait_for_timeout(800)
        pg.evaluate("Object.keys(localStorage).filter(k => /^(pxedCut|pxedSteps|s364)/.test(k)).forEach(k => localStorage.removeItem(k)); localStorage.setItem('pxedCutTab','0')")
        pg.evaluate(OPEN, ['HL-1', 3]); snap('paint')
        for k in ['pen', 'erase', 'fill', 'rect', 'lasso', 'wand', 'dot', 'move', 'pen']: rail(k); snap('paint-' + k)
        pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(400); snap('cut-look')
        for t in ['ระบายใส่ชิ้น', 'เทสีชิ้น', 'ตั้งจุดหมุน', 'ดู']: exact(pg, t); snap('cut-' + t)
        exact(pg, '+ ชิ้นใหม่'); snap('cut-newpart1'); exact(pg, '+ ชิ้นใหม่'); snap('cut-newpart2')
        for k in ['pen', 'erase', 'fill', 'rect', 'move']: rail(k); snap('cut-rail-' + k)
        exact(pg, 'ดู') if has(pg, 'ดู') else None; snap('cut-look2')
        pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300); snap('cut-table', True)
        pg.evaluate("""() => { const ins = [...document.querySelectorAll('.pxed-cuttab tr')][1].querySelectorAll('input'); ins.forEach((el, k) => { if (k) { el.value = String(k); el.dispatchEvent(new Event('change', {bubbles:true})); } }); }""")
        snap('cut-values', True)
        for t in ['ซ้าย-ขวา', 'หมุน °', 'ขึ้น-ลง']: exact(pg, t); snap('cut-tab-' + t, True)
        pg.evaluate("document.activeElement && document.activeElement.blur()")
        for i in range(8): exact(pg, '▶'); snap(f'cut-step{i + 2}', True)
        exact(pg, '▶ เล่น'); pg.wait_for_timeout(400); snap('cut-playing', True)
        if has(pg, '⏸ หยุด'): exact(pg, '⏸ หยุด')
        snap('cut-stopped', True)
        pg.locator('.pxed-cuttab th[data-f="2"]').click(); pg.wait_for_timeout(250); f3 = pg.evaluate(FRL); snap('cut-f3', True)
        rail('pen'); f3pen = pg.evaluate(FRL); snap('cut-f3-pen', True)
        pf_all = has(pg, 'ทุกเฟรม'); pf_lbl = pg.evaluate("[...document.querySelectorAll('dialog[open] *')].some(e => e.offsetParent && e.children.length === 0 && e.textContent.trim() === 'วาดเฉพาะเฟรมนี้')")
        for k in ['erase', 'fill', 'pen']: rail(k); snap('cut-f3-' + k, True)
        cv = pg.locator('.pxed-cv:visible, .pxed-cut-cv:visible').first.bounding_box(); pg.mouse.click(cv['x'] + cv['width'] / 2, cv['y'] + cv['height'] / 2); snap('cut-f3-drawn', True)
        exact(pg, '▶'); snap('cut-f4-pen', True)
        pg.screenshot(path=str(out / f'fixedpos-cut-{W}.png'))
        pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300); snap('cut-table-off')
        pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(400); snap('paint-back')
        b.close()
    keys = sorted({k for s in states.values() for k in s})
    moves = []
    for k in keys:
        have = [(n, s[k]) for n, s in states.items() if k in s]
        # G1: the bars under the picture (zoom bar, frame bar, table) follow the picture height, which the owner's own
        # switches change (table on/off, ตัดชิ้น on/off) → their y is compared only between states of the same layout
        area = k.split('|')[0]
        lay = lambda n: (n.startswith('cut'), tab[n]) if area in UNDER else 0
        page = (lambda n: n.startswith('cut')) if area in PAGE else (lambda n: 0)
        dx = dw = 0
        for P in {page(n) for n, _ in have}:
            hv = [v for n, v in have if page(n) == P]; dx = max(dx, max(v[0] for v in hv) - min(v[0] for v in hv)); dw = max(dw, max(v[2] for v in hv) - min(v[2] for v in hv))
        dy = 0
        for L in {lay(n) for n, _ in have}:
            ys = [v[1] for n, v in have if lay(n) == L]
            dy = max(dy, max(ys) - min(ys))
        if dx > 1 or dy > 1 or dw > 1:
            lo = min(have, key=lambda t: t[1][0] + t[1][1]); hi = max(have, key=lambda t: t[1][0] + t[1][1])
            moves.append(f'{k}: dx {dx} dy {dy} dw {dw} | {lo[0]} {lo[1]} -> {hi[0]} {hi[1]}')
    (out / f'fixedpos-{W}.json').write_text(json.dumps(states, ensure_ascii=False), encoding='utf-8')
    print(f'-- {W}x{H}: {len(states)} states, {len(keys)} controls, {len(moves)} move')
    for m in moves[:40]: print('   ' + m)
    if moves_check: check(f'{W}: every control stays put (x, y, width ≤ 1 px; table switch may move y only)', not moves, len(moves))
    for n, bad in list(unclick.items())[:12]: print(f'   not clickable in {n}: {bad}')
    check(f'{W}: E1 every option-bar control is clickable in every state', not unclick, f'{len(unclick)} states, e.g. ' + ', '.join(sorted({t for v in unclick.values() for t in v}))[:160] if unclick else 0)
    check(f'{W}: no page errors', not errs, errs[:2])
    return f3, f3pen, pf_all, pf_lbl
f3, f3pen, pf_all, pf_lbl = run(1600, 900)
check('F1: ตัดชิ้น has no ทุกเฟรม button', not pf_all)
check('E1: a left-rail tool in ตัดชิ้น shows the fixed label วาดเฉพาะเฟรมนี้', pf_lbl)
check('F1: picking ดินสอ on frame 3 keeps frame 3 on the screen', f3.startswith('เฟรม 3/') and f3pen.startswith('เฟรม 3/'), (f3, f3pen))
run(1100, 800)
run(390, 844, moves_check=False)
print(f'SUMMARY {sum(res)} / {len(res)}')
