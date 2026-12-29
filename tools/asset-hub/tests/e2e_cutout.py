"""Set 364 (samples 364b-364g r1-r8, port 364i): pixel editor layout v2 + cut-out mode "ตัดชิ้น · ขยับ".
No auto-guess (owner B2): a picture starts as one part "ตัว"; "+ ชิ้นใหม่" = "ชิ้น N", painted by hand; "ล้างทั้งหมด" (C1); no HL-1 note preset (D1).
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_cutout.py <outdir>  (server on 127.0.0.1:5188)
Needs HL-1 with a form-3 ★ still and SF-1 with a mirrored (⇋) form-1 ★ still. Writes 2 new frames rounds into the test copy.
Set 372b/372c: ดินสอ colour panel + swatch colour, เทสีชิ้น stops at a painted edge + fast drag has no gap, เฉพาะเฟรมนี้ pen/eraser + undo, ← → keys.
Set 374: the left-rail tools (ดินสอ ยางลบ ถังเท เลือก ย้ายส่วน) work in cut mode too (one engine), full paint panel, หัวแปรง 1–3 + ยางลบ in paint mode.
Set 372d: right button = back to ตัว (ระบายใส่ชิ้น: chosen part only · เทสีชิ้น: area clicked), no browser menu, undo.
Set 376 (F1 D1 E1 · 7b A1 B1 C1): no ทุกเฟรม — the rail tools always draw on the frame on screen (frame 1 too, the ★ never changes);
per-frame pixels belong to a part and follow it when the table moves (ขึ้น-ลง) or turns (หมุน) it; ↑ ↓ in a table box repeat (focus kept)."""
import sys, pathlib
from playwright.sync_api import sync_playwright
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
base = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5188'
errs, res = [], []
def check(name, cond, info=''):
    res.append(bool(cond)); print(('PASS ' if cond else 'FAIL ') + name + (f'  [{info}]' if info != '' else ''))
OPEN = """async ([id, form]) => {
  const w = (ms) => new Promise(r => setTimeout(r, ms));
  [...document.querySelectorAll('button')].find(b => new RegExp('^' + id + '(?![0-9])').test(b.getAttribute('aria-label') || b.textContent.trim())).click(); await w(600);
  [...document.querySelectorAll('button')].find(b => b.textContent.trim() == 'ร่าง ' + form && b.offsetParent).click(); await w(600);
  [...document.querySelectorAll('button')].filter(b => b.textContent.trim() == 'แก้พิกเซล' && b.offsetParent)[0].click(); await w(1200);
}"""
LAST = """async ([id, still]) => {
  const r = hub.items[id].rounds.at(-1), img = new Image(); img.src = fileUrl(r.file); await img.decode();
  const s = new Image(); s.src = fileUrl(still); await s.decode();
  const c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = img.naturalHeight; const g = c.getContext('2d'); g.drawImage(img, 0, 0);
  const k = document.createElement('canvas'); k.width = s.naturalWidth; k.height = s.naturalHeight; const kg = k.getContext('2d'); kg.drawImage(s, 0, 0);
  const m = r.meta, sd = kg.getImageData(0, 0, k.width, k.height).data;
  const same = (f) => { const d = g.getImageData(f * m.fw + m.pad[0], m.pad[1], k.width, k.height).data; let n = 0; for (let i = 0; i < d.length; i++) if (d[i] !== sd[i]) n++; return n; };
  return { slot: r.slot, star: !!r.star, flip: !!r.flip, form: r.form, note: r.note, file: r.file, orig: r.orig, meta: m, w: img.naturalWidth, h: img.naturalHeight, sw: k.width, sh: k.height, diff1: same(0), diff8: same(m.n - 1) };
}"""
STILL = "(id) => usedPic(hub.items[id], ui.form).file"
parts = "[...document.querySelectorAll('.pxed-part')].map(r => [r.children[2].textContent, +r.querySelector('.sp').textContent.split(' ')[0], !!r.querySelector('.pxed-del')])"
rows = "[...document.querySelectorAll('.pxed-cuttab tr')].slice(1).map(r => r.querySelector('th').textContent)"
hdr = "[...document.querySelectorAll('.pxed-head button')].filter(b => /^(ย้อน|ทำซ้ำ)$/.test(b.textContent.trim())).map(b => b.disabled)"
CVSUM = "(() => { const c = document.querySelector('.pxed-cut-cv'); const d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data; let s = 0; for (let i = 0; i < d.length; i += 7) s = (s * 31 + d[i]) >>> 0; return s; })()"
def names(pg): return [q[0] for q in pg.evaluate(parts)]
def px(pg, n): return next((q[1] for q in pg.evaluate(parts) if q[0] == n), None)
def head_btn(pg, t): return pg.locator('.pxed-head button', has_text=t).first
def cell(pg, row, f): return pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text=row)).locator('input').nth(f)
def tool(pg, t): pg.locator('.pxed-cuttools .seg').first.locator('button', has_text=t).click(); pg.wait_for_timeout(200)
def blur(pg): pg.evaluate("document.activeElement && document.activeElement.blur()")
def visible_text(pg, t): return pg.evaluate("(t) => [...document.querySelectorAll('dialog[open] button')].some(b => b.offsetParent && b.textContent.trim() === t)", t)

with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.on('dialog', lambda d: d.accept())
    pg.goto(base); pg.wait_for_timeout(800)
    pg.evaluate("Object.keys(localStorage).filter(k => /^(pxedCut|pxedSteps|s364)/.test(k)).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN, ['HL-1', 3]); still = pg.evaluate(STILL, 'HL-1')
    # layout v2 (r1-r4)
    check('layout: tool rail with the cut-out button', pg.locator('.pxed-rail .pxed-cutb').is_visible() and pg.locator('.pxed-rail .seg button').count() >= 7, pg.locator('.pxed-rail .seg button').count())
    check('layout: ทำตามขั้น hidden by default', pg.evaluate("!!document.querySelector('.pxed-ds') && document.querySelector('.pxed-ds').hidden"))
    check('layout: lone ภาพจริง tab row hidden', pg.evaluate("document.querySelector('.pxed-tabs') ? document.querySelector('.pxed-tabs').hidden : true"))
    pg.screenshot(path=str(out / 'C1-paint.png'))
    # cut mode: one part ตัว, nothing guessed (B2)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    P0 = pg.evaluate(parts)
    check('B2: starts with one part ตัว, no ✕ on it', [q[0] for q in P0] == ['ตัว'] and not P0[0][2], P0)
    body0 = P0[0][1]
    check('B2: no หัวอยู่อีกด้าน / ค่าเริ่มตามโน้ต buttons', not visible_text(pg, 'หัวอยู่อีกด้าน') and not pg.evaluate("[...document.querySelectorAll('dialog[open] button')].some(b => /ค่าเริ่มตามโน้ต/.test(b.textContent))"))
    check('C1: reset button says ล้างทั้งหมด', visible_text(pg, 'ล้างทั้งหมด') and not visible_text(pg, 'กลับไปค่าที่เดา'))
    check('header ย้อน/ทำซ้ำ off at the start of cut mode', pg.evaluate(hdr) == [True, True], pg.evaluate(hdr))
    pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(400)
    check('table: one row ตัว, all 0 (D1: no HL-1 note values)', pg.evaluate(rows) == ['ตัว'] and all(cell(pg, 'ตัว', f).input_value() == '0' for f in range(8)))
    # E1: + ชิ้นใหม่ = ชิ้น N, paint into it
    pg.locator('.pxed-cuthead button').click(); pg.wait_for_timeout(300)
    nm = names(pg); new = [n for n in nm if n != 'ตัว']
    check('E1: + ชิ้นใหม่ adds "ชิ้น N"', len(new) == 1 and new[0].startswith('ชิ้น '), nm)
    pn = new[0] if new else 'ชิ้น 2'
    pg.locator('.pxed-part', has_text=pn).click(); pg.wait_for_timeout(150)
    tool(pg, 'ระบายใส่ชิ้น')
    r = pg.locator('.pxed-cut-cv').bounding_box()
    pg.mouse.move(r['x'] + r['width'] * 0.40, r['y'] + r['height'] * 0.50); pg.mouse.down()
    pg.mouse.move(r['x'] + r['width'] * 0.65, r['y'] + r['height'] * 0.50, steps=12)
    pg.mouse.move(r['x'] + r['width'] * 0.65, r['y'] + r['height'] * 0.40, steps=6); pg.mouse.up(); pg.wait_for_timeout(300)
    np_, nb = px(pg, pn), px(pg, 'ตัว')
    check('paint moves pixels from ตัว into the new part', np_ and np_ > 0 and nb + np_ == body0, (np_, nb, body0))
    check('table rows follow the list', pg.evaluate(rows) == names(pg)[::-1] or set(pg.evaluate(rows)) == set(names(pg)), (pg.evaluate(rows), names(pg)))
    # a typed value = one undo step
    tool(pg, 'ดู')
    c8 = cell(pg, pn, 7); c8.fill('-3'); c8.press('Tab'); pg.wait_for_timeout(300); blur(pg)
    v1 = cell(pg, pn, 7).input_value(); pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    v2 = cell(pg, pn, 7).input_value(); pg.keyboard.press('Control+y'); pg.wait_for_timeout(300)
    check('table value typed, Ctrl+Z / Ctrl+Y', v1 == '-3' and v2 == '0' and cell(pg, pn, 7).input_value() == '-3', (v1, v2))
    # swing helper on the chosen row
    pg.locator('.pxed-wvin').first.fill('2'); pg.locator('.pxed-cutfold button', has_text='ใส่ในแถวนี้').click(); pg.wait_for_timeout(300)
    vals = [cell(pg, pn, f).input_value() for f in range(8)]
    check('swing helper fills the chosen row (frame 1 stays 0)', vals[0] == '0' and any(v != '0' for v in vals[1:]), vals)
    # ▶ plays, ⏸ stops
    s0 = pg.evaluate(CVSUM); pg.locator('.pxed-cuttime button.primary').click(); pg.wait_for_timeout(900)
    s1 = pg.evaluate(CVSUM); pg.locator('.pxed-cuttime button.primary').click(); pg.wait_for_timeout(200)
    check('▶ changes the picture over time', s0 != s1)
    pg.screenshot(path=str(out / 'C2-cut-table.png'))
    # ✕ = pixels back to ตัว; ย้อน brings the part back
    pg.locator('.pxed-part', has_text=pn).locator('.pxed-del').click(); pg.wait_for_timeout(300)
    check('✕: part gone, pixels back to ตัว', names(pg) == ['ตัว'] and px(pg, 'ตัว') == body0, (names(pg), px(pg, 'ตัว')))
    head_btn(pg, 'ย้อน').click(); pg.wait_for_timeout(300)
    check('ย้อน brings the part back', px(pg, pn) == np_, px(pg, pn))
    # C1 ล้างทั้งหมด (confirm accepted) + undo
    pg.locator('.pxed-cutopts button', has_text='ล้างทั้งหมด').click(); pg.wait_for_timeout(300)
    check('C1 ล้างทั้งหมด: one part ตัว, all 0', names(pg) == ['ตัว'] and px(pg, 'ตัว') == body0 and all(cell(pg, 'ตัว', f).input_value() == '0' for f in range(8)), names(pg))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('Ctrl+Z after ล้างทั้งหมด brings the parts back', px(pg, pn) == np_, names(pg))
    # state kept per picture (localStorage pxedCut:...)
    keys = pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('pxedCut:'))")
    check('state saved under pxedCut:<item>:<round>:s', any(k.startswith('pxedCut:HL-1:') and k.endswith(':s') for k in keys), keys)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(300); pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(400)
    check('leave + enter cut mode keeps the parts', px(pg, pn) == np_, names(pg))
    # บันทึกเป็นเฟรม (r8)
    n0 = pg.evaluate("hub.items['HL-1'].rounds.length")
    pg.locator('.pxed-bake').click(); pg.wait_for_timeout(2500)
    check('bake: editor closed', not pg.evaluate("[...document.querySelectorAll('dialog')].some(d => d.open)"))
    L = pg.evaluate(LAST, ['HL-1', still]); print('   ', {k: v for k, v in L.items() if k != 'note'}, L['note'])
    check('bake: one new frames round, form 3, not starred', pg.evaluate("hub.items['HL-1'].rounds.length") == n0 + 1 and L['slot'] == 'frames' and L['form'] == 3 and not L['star'], (L['slot'], L['form'], L['star']))
    check('bake: pad 12/12/12/2, 8 frames, 150 ms, ไป-กลับ, sheet size', L['meta']['pad'] == [12, 12, 12, 2] and L['meta']['n'] == 8 and L['meta']['ms'] == 150 and L['meta'].get('pingpong') is True
          and L['w'] == 8 * (L['sw'] + 24) and L['h'] == L['sh'] + 14, L['meta'])
    check('bake: frame 1 = the ★ exactly, frame 8 moved', L['diff1'] == 0 and L['diff8'] > 0, (L['diff1'], L['diff8']))
    check('bake: file name + note', L['orig'] == 'cut_8_from_HL-1-f3.png' and '2 ชิ้น' in L['note'], (L['orig'], L['note']))
    check('bake: hub on the frames step with the new round', pg.evaluate("ui.step") == 'frames' and pg.evaluate("ui.sel == hub.items['HL-1'].rounds.at(-1).id"))
    pg.wait_for_timeout(500); pg.screenshot(path=str(out / 'C3-hub-frames.png'))
    # a mirrored picture (⇋): canvas mirrored, bake keeps the flip
    pg.goto(base); pg.wait_for_timeout(700)
    pg.evaluate(OPEN, ['SF-1', 1]); still = pg.evaluate(STILL, 'SF-1')
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    check('SF-1 (⇋): one part ตัว, cut canvas mirrored', names(pg) == ['ตัว'] and pg.evaluate("document.querySelector('.pxed-cut-cv').classList.contains('flipx')"), names(pg))
    pg.screenshot(path=str(out / 'C4-SF-1-cut.png'))
    pg.locator('.pxed-bake').click(); pg.wait_for_timeout(2500)
    L = pg.evaluate(LAST, ['SF-1', still])
    check('SF-1 bake: flip kept, frame 1 = ★', L['flip'] and L['diff1'] == 0 and L['slot'] == 'frames', (L['flip'], L['diff1']))
    # set 371b (owner ① A1 B1 C1): zoom stays · ขึ้น-ลง + = up · เทสีชิ้น · ดินสอ / ยางลบ into the main picture + undo (nothing saved)
    pg.goto(base); pg.wait_for_timeout(700)
    pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('pxedCut')).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN, ['HL-1', 3])
    ZM = "parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1))"
    z0 = pg.evaluate(ZM); pg.locator('.pxed-viewbar button[aria-label="ซูมเข้า"]').click(); pg.wait_for_timeout(700); z1 = pg.evaluate(ZM)
    check('371b ①: zoom + goes up one step and stays', z1 == z0 + 1, (z0, z1))
    pg.locator('.pxed-viewbar button[aria-label="ซูมออก"]').click(); pg.wait_for_timeout(400)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    if not pg.locator('.pxed-cuttab').is_visible(): pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300)
    pg.locator('dialog[open] button', has_text='ขึ้น-ลง').first.click(); pg.wait_for_timeout(200)
    TOP = """(() => { const c = document.querySelector('.pxed-cut-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)), d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data;
      for (let y = 0; y < c.height / z; y++) for (let x = 0; x < c.width / z; x++) if (d[((y * z + (z >> 1)) * c.width + x * z + (z >> 1)) * 4 + 3] === 255) return y; return -1; })()"""
    pg.locator('.pxed-cuttab th[data-f="0"]').click(); pg.wait_for_timeout(200); t1 = pg.evaluate(TOP)
    cell(pg, 'ตัว', 1).click(); pg.keyboard.press('ArrowUp'); blur(pg); pg.wait_for_timeout(300)
    pg.locator('.pxed-cuttab th[data-f="1"]').click(); pg.wait_for_timeout(200); t2 = pg.evaluate(TOP)
    hint = pg.evaluate("[...document.querySelectorAll('.pxed-cutfold .dim')].map(e => e.textContent).join('|')")
    check('371b A1: ขึ้น-ลง ▲ = 1 and the part goes UP one pixel', cell(pg, 'ตัว', 1).input_value() == '1' and t1 >= 0 and t2 == t1 - 1 and 'บวก = ขึ้น' in hint, (cell(pg, 'ตัว', 1).input_value(), t1, t2, hint))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('371b A1: Ctrl+Z puts the value back to 0', cell(pg, 'ตัว', 1).input_value() == '0', cell(pg, 'ตัว', 1).input_value())
    pg.locator('.pxed-cuthead button').click(); pg.wait_for_timeout(300)
    pn2 = [n for n in names(pg) if n != 'ตัว'][0]
    pg.locator('.pxed-part', has_text=pn2).click(); pg.wait_for_timeout(150)
    tool(pg, 'เทสีชิ้น'); body = px(pg, 'ตัว'); r = pg.locator('.pxed-cut-cv').bounding_box()
    for fx, fy in [(.5, .5), (.45, .55), (.55, .45), (.5, .6), (.4, .5), (.6, .5), (.5, .4), (.45, .65), (.55, .65)]:
        pg.mouse.click(r['x'] + r['width'] * fx, r['y'] + r['height'] * fy); pg.wait_for_timeout(200)
        if (px(pg, pn2) or 0) > 0: break
    f2 = px(pg, pn2) or 0
    check('371b B1 → 372b C2: เทสีชิ้น moves the clicked part\'s pixels into the chosen part (no painted edge yet = all of ตัว that touches)', 0 < f2 <= body and f2 + px(pg, 'ตัว') == body, (f2, px(pg, 'ตัว'), body))
    pg.screenshot(path=str(out / 'C5-fill.png'))
    tot = lambda: sum(q[1] for q in pg.evaluate(parts))
    STP = """(() => { const k = Object.keys(localStorage).find(k => k.startsWith('pxedCut:HL-1:') && k.endsWith(':s')), s = JSON.parse(localStorage.getItem(k));
      return { patch: s.patch || {}, pown: s.pown || {}, parts: s.parts.map(p => [p.id, p.name]) }; })()"""
    p0 = lambda: pg.evaluate(STP)['patch'].get('0', {})
    s0 = tot(); pg.locator('.pxed-rail button[data-k="pen"]').click(); pg.wait_for_timeout(200)
    pg.mouse.move(r['x'] + r['width'] * 0.03, r['y'] + r['height'] * 0.03); pg.mouse.down()
    pg.mouse.move(r['x'] + r['width'] * 0.15, r['y'] + r['height'] * 0.03, steps=8); pg.mouse.up(); pg.wait_for_timeout(300)
    s1 = tot(); stp = pg.evaluate(STP); P0_ = stp['patch'].get('0', {}); O0 = stp['pown'].get('0', {}); pid2 = {n: i for i, n in stp['parts']}[pn2]
    check('376 D1: ดินสอ on frame 1 = frame 1\'s own pixels (main ★ picture + part counts same)', s1 == s0 and px(pg, pn2) == f2 and len(P0_) > 0, (s0, s1, px(pg, pn2), f2, len(P0_)))
    check('376 A1: the frame-1 pencil pixels belong to the chosen part', len(O0) == len(P0_) and all(v == pid2 for v in O0.values()), (pid2, set(O0.values())))
    check('376 D1: บันทึก stays off after a frame-1 pencil stroke (★ unchanged)', head_btn(pg, 'บันทึก').is_disabled())
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300); su = len(p0())
    pg.keyboard.press('Control+y'); pg.wait_for_timeout(300); sr = len(p0())
    check('376 D1: Ctrl+Z / Ctrl+Y undo and redo the frame-1 pencil stroke', su == 0 and sr == len(P0_), (su, sr, len(P0_)))
    pg.locator('.pxed-rail button[data-k="erase"]').click(); pg.wait_for_timeout(200)
    pg.mouse.move(r['x'] + r['width'] * 0.03, r['y'] + r['height'] * 0.03); pg.mouse.down()
    pg.mouse.move(r['x'] + r['width'] * 0.15, r['y'] + r['height'] * 0.03, steps=8); pg.mouse.up(); pg.wait_for_timeout(300)
    check('376 D1: ยางลบ removes them again (no own pixels left on frame 1)', len(p0()) == 0 and tot() == s0, (len(p0()), tot(), s0))
    pg.screenshot(path=str(out / 'C6-pencil.png'))
    # set 372b/372c (owner B1 C2 D1 + keys): colour panel with ดินสอ · เทสีชิ้น stops at the painted edge · a fast drag leaves no gap · ดินสอ/ยางลบ เฉพาะเฟรมนี้ + undo · ← → step frames
    pg.goto(base); pg.wait_for_timeout(700)
    pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('pxedCut')).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN, ['HL-1', 3])
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    GEO = "(() => { const c = document.querySelector('.pxed-cut-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)); const [ox, oy] = (c.dataset.m || '0,0').split(',').map(Number); return { cw: c.width / z - 2 * ox, ch: c.height / z - 2 * oy, z, mx: c.classList.contains('flipx'), ox, oy }; })()"  # set 378: cw / ch = the picture; the canvas = picture + margin ox / oy on both sides
    CPX = """([x, y]) => { const c = document.querySelector('.pxed-cut-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)), [ox, oy] = (c.dataset.m || '0,0').split(',').map(Number), d = c.getContext('2d').getImageData((x + ox) * z + (z >> 1), (y + oy) * z + (z >> 1), 1, 1).data;
      return d[3] === 255 ? '#' + [d[0], d[1], d[2]].map(v => v.toString(16).padStart(2, '0')).join('') : null; }"""
    OPQ = """(() => { const c = document.querySelector('.pxed-cut-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)); const [ox, oy] = (c.dataset.m || '0,0').split(',').map(Number); const w = c.width / z - 2 * ox, h = c.height / z - 2 * oy, d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data, o = [];
      for (let y = 0; y < h; y++) { const r = []; for (let x = 0; x < w; x++) r.push(d[(((y + oy) * z + (z >> 1)) * c.width + (x + ox) * z + (z >> 1)) * 4 + 3] === 255); o.push(r); } return o; })()"""
    ST = """(() => { const k = Object.keys(localStorage).find(k => k.startsWith('pxedCut:HL-1:') && k.endsWith(':s')), s = JSON.parse(localStorage.getItem(k));
      return { labels: Array.isArray(s.labels) ? s.labels : Object.values(s.labels), parts: s.parts.map(p => [p.id, p.name]), patch: s.patch || {} }; })()"""
    FRL = "document.querySelector('.pxed-cuttime .pxed-frlbl').textContent"
    FINFO = "document.querySelector('.pxed-cuttime .pxed-finfo').textContent"
    PFL = "(() => { const e = document.querySelector('.pxed-pflbl'); return !!e && !!e.offsetParent && getComputedStyle(e).visibility !== 'hidden'; })()"
    TON = "[...document.querySelectorAll('.pxed-cuttools .seg button.on')].map(b => b.textContent.trim())"
    check('376 E1: no ทุกเฟรม button anywhere in the editor', pg.evaluate("![...document.querySelectorAll('dialog[open] button')].some(b => b.textContent.trim() === 'ทุกเฟรม') && !document.querySelector('.pxed-pfseg')"))
    def scr(x, y):
        r, g = pg.locator('.pxed-cut-cv:visible, .pxed-cv:visible').first.bounding_box(), pg.evaluate(GEO)
        W_, H_, X_, Y_ = g['cw'] + 2 * g['ox'], g['ch'] + 2 * g['oy'], x + g['ox'], y + g['oy']  # set 378: picture coords → the canvas (picture + margin)
        return r['x'] + ((W_ - X_ - 0.5) if g['mx'] else (X_ + 0.5)) * r['width'] / W_, r['y'] + (Y_ + 0.5) * r['height'] / H_
    def stroke(a, b_, steps=6):
        pg.mouse.move(*scr(*a)); pg.mouse.down(); pg.mouse.move(*scr(*b_), steps=steps); pg.mouse.up(); pg.wait_for_timeout(250)
    cpx = lambda x, y: pg.evaluate(CPX, [x, y])
    side_vis = lambda: pg.evaluate("(() => { const e = document.querySelector('.pxed-paintside'); return !!e && !!e.offsetParent; })()")
    pen_btn, er_btn = pg.locator('.pxed-rail button[data-k="pen"]'), pg.locator('.pxed-rail button[data-k="erase"]')
    RAIL = "[...document.querySelectorAll('.pxed-rail button.on')].map(b => b.textContent.trim())"
    v0 = side_vis(); pen_btn.click(); pg.wait_for_timeout(200); v1 = side_vis()
    sw = pg.evaluate("[...document.querySelectorAll('.pxed-paintside .pxed-sw')].filter(b => b.offsetParent).map(b => b.getAttribute('aria-label').split(' ')[1].toLowerCase())")
    er_btn.click(); pg.wait_for_timeout(200); v2 = side_vis()
    lyr = pg.evaluate("(() => { const e = document.querySelector('.pxed-lyrbox'); return !!e && !!e.offsetParent; })()")
    check('374 C1: the whole paint panel shows in cut mode (colours + layers), with or without a rail tool', v0 and v1 and v2 and lyr and len(sw) >= 2, (v0, v1, v2, lyr, len(sw)))
    pen_btn.click(); pg.wait_for_timeout(150)
    rgb = lambda s_: [int(s_[i:i + 2], 16) for i in (1, 3, 5)]
    ca = sw[0]; cb = max(sw, key=lambda s_: sum(abs(u - v) for u, v in zip(rgb(s_), rgb(ca))))
    def pick(hx): pg.locator(f'.pxed-paintside .pxed-sw[aria-label="สี {hx}" i]').first.click(); pg.wait_for_timeout(150)
    pick(ca); stroke((1, 1), (5, 1)); pa = cpx(3, 1)
    pick(cb); stroke((1, 3), (5, 3)); pb = cpx(3, 3)
    check('372b B1: a swatch click changes the ดินสอ colour (each stroke in its colour)', ca != cb and pa == ca and pb == cb, (ca, pa, cb, pb))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(200); pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('372b B1: Ctrl+Z ×2 takes both strokes off', cpx(3, 1) is None and cpx(3, 3) is None, (cpx(3, 1), cpx(3, 3)))
    # C2 + fast drag: a one-jump drag across the body paints every pixel of that row (no gap), then เทสีชิ้น above it stops at that row
    tool(pg, 'ดู'); op = pg.evaluate(OPQ); g = pg.evaluate(GEO); cw = int(g['cw'])
    rows_on = [y for y, rr in enumerate(op) if any(rr)]; top, bot = rows_on[0], rows_on[-1]; row = (top + bot) // 2
    xs = [x for x, v in enumerate(op[row]) if v]
    pg.locator('.pxed-cuthead button').click(); pg.wait_for_timeout(300)
    edge = [n for n in names(pg) if n != 'ตัว'][0]
    pg.locator('.pxed-part', has_text=edge).click(); pg.wait_for_timeout(150); tool(pg, 'ระบายใส่ชิ้น')
    stroke((max(0, xs[0] - 1), row), (min(cw - 1, xs[-1] + 1), row), steps=1)
    st = pg.evaluate(ST); pid = {n: i for i, n in st['parts']}; L = st['labels']
    gap = [x for x in xs if L[row * cw + x] != pid[edge]]
    check('372b: a fast (one-jump) drag paints the whole row, no gap', len(xs) > 3 and not gap, (len(xs), gap[:8]))
    pg.locator('.pxed-cuthead button').click(); pg.wait_for_timeout(300)
    fill = [n for n in names(pg) if n not in ('ตัว', edge)][0]
    pg.locator('.pxed-part', has_text=fill).click(); pg.wait_for_timeout(150); tool(pg, 'เทสีชิ้น')
    st = pg.evaluate(ST); pid = {n: i for i, n in st['parts']}; L = st['labels']
    seed = next(((x, y) for y in range(row - 1, top - 1, -1) for x in range(cw) if op[y][x] and L[y * cw + x] == pid['ตัว']), None)
    e0 = sum(1 for v in L if v == pid[edge])
    pg.mouse.click(*scr(*seed)); pg.wait_for_timeout(300)
    st = pg.evaluate(ST); L = st['labels']
    nf, ne = sum(1 for v in L if v == pid[fill]), sum(1 for v in L if v == pid[edge])
    below = [i for i, v in enumerate(L) if v == pid[fill] and i // cw >= row]
    body_below = sum(1 for i, v in enumerate(L) if v == pid['ตัว'] and i // cw > row)
    check('372b C2: เทสีชิ้น stops at the painted part (nothing below the row, edge kept, body below stays ตัว)', seed and nf > 0 and not below and ne == e0 and (body_below > 0 or bot == row), (seed, nf, len(below), ne, e0, body_below))
    pg.screenshot(path=str(out / 'C7-fill-edge.png'))
    # set 372d (owner A1 B1 C1): right button = back to ตัว (picture kept) · ระบายใส่ชิ้น only the chosen part · เทสีชิ้น the touching area of the part clicked
    cnt = lambda L, n: sum(1 for v in L if v == pid[n])
    cm = pg.evaluate("(() => { const c = document.querySelector('.pxed-cut-cv'); return !c.dispatchEvent(new MouseEvent('contextmenu', { bubbles: true, cancelable: true })); })()")
    check('372d: no browser menu on the cut canvas with เทสีชิ้น', cm, cm)
    def rstroke(a, b_, steps=6):
        pg.mouse.move(*scr(*a)); pg.mouse.down(button='right'); pg.mouse.move(*scr(*b_), steps=steps); pg.mouse.up(button='right'); pg.wait_for_timeout(250)
    t0r = sum(q[1] for q in pg.evaluate(parts)); tool(pg, 'ระบายใส่ชิ้น')
    rstroke((max(0, xs[0] - 1), row), (min(cw - 1, xs[-1] + 1), row), steps=1)
    L = pg.evaluate(ST)['labels']
    check('372d B1: right-drag with another part chosen leaves the painted row alone', cnt(L, edge) == ne and cnt(L, fill) == nf, (cnt(L, edge), ne, cnt(L, fill), nf))
    pg.locator('.pxed-part', has_text=edge).click(); pg.wait_for_timeout(150); b0 = cnt(L, 'ตัว')
    rstroke((max(0, xs[0] - 1), row), (min(cw - 1, xs[-1] + 1), row), steps=1)
    L = pg.evaluate(ST)['labels']
    check('372d A1: right-drag puts the chosen part\'s pixels back to ตัว (picture kept)', cnt(L, edge) == 0 and cnt(L, 'ตัว') == b0 + ne and cnt(L, fill) == nf and sum(q[1] for q in pg.evaluate(parts)) == t0r and pg.evaluate(OPQ) == op,
          (cnt(L, edge), cnt(L, 'ตัว'), b0, ne))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300); ue = cnt(pg.evaluate(ST)['labels'], edge)
    pg.keyboard.press('Control+y'); pg.wait_for_timeout(300); re_ = cnt(pg.evaluate(ST)['labels'], edge)
    check('372d: Ctrl+Z / Ctrl+Y undo and redo the right-drag', ue == ne and re_ == 0, (ue, re_, ne))
    tool(pg, 'เทสีชิ้น'); fp = next(i for i, v in enumerate(L) if v == pid[fill])
    pg.mouse.click(*scr(fp % cw, fp // cw), button='right'); pg.wait_for_timeout(300)
    L = pg.evaluate(ST)['labels']
    check('372d C1: right-click with เทสีชิ้น puts the area of the part clicked back to ตัว', cnt(L, fill) == 0 and cnt(L, 'ตัว') == b0 + ne + nf and pg.evaluate(OPQ) == op, (cnt(L, fill), cnt(L, 'ตัว'), b0 + ne + nf))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300); pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    # D1: ดินสอ / ยางลบ เฉพาะเฟรมนี้ + ◀ ▶ + undo
    tool(pg, 'ดู'); pg.locator('.pxed-cuttab th[data-f="0"]').click() if pg.locator('.pxed-cuttab').is_visible() else None
    tot = lambda: sum(q[1] for q in pg.evaluate(parts))
    t0 = tot(); pen_btn.click(); pg.wait_for_timeout(150)
    nxt, prv = pg.locator('.pxed-fstep[aria-label="เฟรมถัดไป"]'), pg.locator('.pxed-fstep[aria-label="เฟรมก่อนหน้า"]')
    nxt.click(); pg.wait_for_timeout(200); l2 = pg.evaluate(FRL)
    pick(ca); stroke((1, 1), (5, 1))
    P = pg.evaluate(ST)['patch'].get('1', {}); r_, g_, b_ = rgb(ca); pk = ((r_ << 24) | (g_ << 16) | (b_ << 8) | 255)
    on2, lp = cpx(3, 1), pg.evaluate(FINFO); prv.click(); pg.wait_for_timeout(200); on1 = cpx(3, 1)
    check('372b D1 → 376: ดินสอ on frame 2 draws on frame 2 only (frame 1 ★ clean, main picture same)', l2.startswith('เฟรม 2/') and len(P) > 0 and all(v == pk for v in P.values()) and on2 == ca and on1 is None and 'วาดแยก' in lp and tot() == t0,
          (l2, len(P), on2, on1, lp, tot(), t0))
    check('376 E1: ◀ keeps ดินสอ (rail) on + the fixed label วาดเฉพาะเฟรมนี้ shows', 'ดินสอ' in pg.evaluate(RAIL) and pg.evaluate(PFL) and pg.evaluate("document.querySelector('.pxed-pflbl').textContent") == 'วาดเฉพาะเฟรมนี้', (pg.evaluate(RAIL), pg.evaluate(PFL)))
    nxt.click(); pg.wait_for_timeout(200); pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    u = (len(pg.evaluate(ST)['patch'].get('1', {})), cpx(3, 1)); pg.keyboard.press('Control+y'); pg.wait_for_timeout(300)
    rd = (len(pg.evaluate(ST)['patch'].get('1', {})), cpx(3, 1))
    check('372b D1: Ctrl+Z / Ctrl+Y undo and redo the per-frame stroke', u == (0, None) and rd == (len(P), ca), (u, rd, len(P)))
    bx = next(((x, y) for y in range(top, bot + 1) for x in range(cw) if op[y][x]), None)
    nxt.click(); pg.wait_for_timeout(200); er_btn.click(); pg.wait_for_timeout(150)
    pg.mouse.click(*scr(*bx)); pg.wait_for_timeout(300); e3 = cpx(*bx); P3 = pg.evaluate(ST)['patch'].get('2', {})
    pg.locator('.pxed-cuttab th[data-f="0"]').click() if pg.locator('.pxed-cuttab').is_visible() else (prv.click(), prv.click())
    pg.wait_for_timeout(200); tool(pg, 'ดู'); pg.evaluate("document.querySelector('.pxed-cuttab th[data-f=\"0\"]')?.click()"); pg.wait_for_timeout(200); e1 = cpx(*bx)
    check('372b D1: ยางลบ on a frame clears that frame only', e3 is None and e1 is not None and P3.get(str(bx[1] * cw + bx[0])) == 0, (bx, e3, e1, P3))
    pg.screenshot(path=str(out / 'C8-per-frame.png'))
    # 372c: ← → (and , .) step the frames in cut mode, like ◀ ▶
    blur(pg); f0 = pg.evaluate(FRL)
    pg.keyboard.press('ArrowRight'); pg.wait_for_timeout(150); k1 = pg.evaluate(FRL)
    pg.keyboard.press('ArrowLeft'); pg.keyboard.press('ArrowLeft'); pg.wait_for_timeout(150); k2 = pg.evaluate(FRL)
    pg.keyboard.press('Period'); pg.wait_for_timeout(150); k3 = pg.evaluate(FRL)
    check('372c: → / ← / . step the frames (wrap at the ends)', f0.startswith('เฟรม 1/8') and k1.startswith('เฟรม 2/8') and k2.startswith('เฟรม 8/8') and k3.startswith('เฟรม 1/8'), (f0, k1, k2, k3))
    tool(pg, 'ระบายใส่ชิ้น'); blur(pg); pg.keyboard.press('ArrowRight'); pg.wait_for_timeout(150)
    check('372c: → from ระบายใส่ชิ้น hands over to ดู and steps', 'ดู' in pg.evaluate(TON) and 'ระบายใส่ชิ้น' not in pg.evaluate(TON) and pg.evaluate(FRL).startswith('เฟรม 2/8'), (pg.evaluate(TON), pg.evaluate(FRL)))
    pen_btn.click(); pg.wait_for_timeout(150); blur(pg); pg.keyboard.press('ArrowRight'); pg.wait_for_timeout(150)
    check('372c: → keeps ดินสอ on (ดินสอ stays on frame 2, → goes to 3)', 'ดินสอ' in pg.evaluate(RAIL) and pg.evaluate(FRL).startswith('เฟรม 3/8'), (pg.evaluate(RAIL), pg.evaluate(FRL)))
    tool(pg, 'ดู')
    if not pg.locator('.pxed-cuttab').is_visible(): pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300)
    fa = pg.evaluate(FRL); cell(pg, 'ตัว', 3).click(); pg.wait_for_timeout(100); fb = pg.evaluate(FRL); pg.keyboard.press('ArrowRight'); pg.wait_for_timeout(150)
    check('372c: ← → inside a table box move the text cursor, not the frame', pg.evaluate(FRL) == fb, (fa, fb, pg.evaluate(FRL)))
    blur(pg)
    # set 373 (owner A1 B1): the hole fill follows the move — a written 2-part state (left half ตัว behind, right half in front),
    # frames 2–4 compared pixel by pixel with a Python copy of the rule, frame 5 = a turn (each pixel's own path) fills something
    CELLS = """(() => { const c = document.querySelector('.pxed-cut-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)); const [ox, oy] = (c.dataset.m || '0,0').split(',').map(Number); const w = c.width / z - 2 * ox, h = c.height / z - 2 * oy, d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data, o = [];
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const k = (((y + oy) * z + (z >> 1)) * c.width + (x + ox) * z + (z >> 1)) * 4; o.push(d[k + 3] ? ((d[k] << 24) | (d[k + 1] << 16) | (d[k + 2] << 8) | d[k + 3]) >>> 0 : 0); } return o; })()"""
    SETUP = """([cw, moves]) => { const k = Object.keys(localStorage).find(k => k.startsWith('pxedCut:HL-1:') && k.endsWith(':s')), s = JSON.parse(localStorage.getItem(k));
      const L = Array.isArray(s.labels) ? s.labels : Object.values(s.labels); let x0 = 1e9, x1 = -1;
      L.forEach((v, i) => { if (v) { x0 = Math.min(x0, i % cw); x1 = Math.max(x1, i % cw); } });
      const mid = (x0 + x1 + 1) >> 1, z8 = () => Array.from({ length: 8 }, () => [0, 0, 0]), table = { 1: z8(), 2: z8() };
      for (const [f, id, v] of moves) table[id][f] = v;
      localStorage.setItem(k, JSON.stringify({ side: s.side, labels: L.map((v, i) => (v ? (i % cw < mid ? 1 : 2) : 0)), parts: [{ id: 1, name: 'ตัว', pivot: null }, { id: 2, name: 'ชิ้นทดสอบ', pivot: null }],
        N: 8, table, ms: 150, pp: true, hold: 0, fill: true, mark: false, v: 1, sel: 1, patch: {} })); return mid; }"""
    def ref_frame(P, L, cw, ch, mv, rule):  # parts 1 (behind) then 2 (front); mv = {id: (dx, dy)} in picture space
        img, own = [0] * (cw * ch), [0] * (cw * ch)
        for pid in (1, 2):
            dx, dy = mv.get(pid, (0, 0))
            for i, c in enumerate(P):
                X, Y = i % cw + dx, i // cw + dy
                if c and L[i] == pid and 0 <= X < cw and 0 <= Y < ch: img[Y * cw + X] = c; own[Y * cw + X] = pid
        put = []
        for i, c in enumerate(P):
            if not c or img[i] or rule != 'new': continue
            pid = L[i]; dx, dy = mv.get(pid, (0, 0)); n = max(abs(dx), abs(dy)); x, y = i % cw, i // cw
            if not n: continue
            sx, sy = -dx // n, -dy // n
            for k in range(1, n + 3):
                X, Y = x + k * sx, y + k * sy
                if not (0 <= X < cw and 0 <= Y < ch): break
                j = Y * cw + X
                if img[j]:
                    if own[j] != pid and own[j] < pid: put.append((i, img[j]))
                    elif own[j] != pid:
                        for q in range(1, n + 3):
                            X2, Y2 = x - q * sx, y - q * sy
                            if not (0 <= X2 < cw and 0 <= Y2 < ch): break
                            if img[Y2 * cw + X2]:
                                if own[Y2 * cw + X2] == pid: put.append((i, img[Y2 * cw + X2]))
                                break
                    break
                if not P[j]: break
        for i, c in put: img[i] = c
        return img
    tool(pg, 'ดู'); g = pg.evaluate(GEO); cw, ch, sg = g['cw'], g['ch'], (-1 if g['mx'] else 1)
    moves = [[1, 2, [1, 0, 0]], [2, 1, [-1, 0, 0]], [3, 2, [0, -1, 0]], [4, 2, [0, 0, 12]]]  # screen values, as the table holds them
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(300); mid = pg.evaluate(SETUP, [cw, moves])
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(600); blur(pg)
    P = pg.evaluate(CELLS); Lb = pg.evaluate(ST)['labels']; L = [(v if v in (1, 2) else 1) for v in Lb]
    got = {}
    for f in (1, 2, 3, 4): pg.keyboard.press('ArrowRight'); pg.wait_for_timeout(200); got[f] = (pg.evaluate(CELLS), pg.evaluate(FRL), pg.evaluate(FINFO))
    mvp = {1: {2: (sg, 0)}, 2: {1: (-sg, 0)}, 3: {2: (0, -1)}}
    bad = {f: sum(1 for a, e in zip(got[f][0], ref_frame(P, L, cw, ch, mvp[f], 'new')) if a != e) for f in (1, 2, 3)}
    holes = {f: sum(1 for a, e in zip(got[f][0], ref_frame(P, L, cw, ch, mvp[f], 'none')) if a != e) for f in (1, 2, 3)}
    check('373 A1: frames 2–4 = the reference fill pixel for pixel (front part → / behind part ← / front part ↑), holes really filled',
          got[1][1].startswith('เฟรม 2/8') and not any(bad.values()) and holes[1] > 0 and holes[2] > 0, (mid, bad, holes, got[1][1]))
    check('373 B1: a turned part (12°) still fills its holes (each pixel walks its own path)', got[4][1].startswith('เฟรม 5/8') and 'เติมรู' in got[4][2], (got[4][1], got[4][2]))
    pg.screenshot(path=str(out / 'C9-fill-373.png'))
    check('no page errors', not errs, errs[:3])
    # set 374 (owner B1 C1 D1 G1): one engine — the left-rail tools work in cut mode · หัวแปรง 1–3 + ยางลบ on the paint page
    pg.goto(base); pg.wait_for_timeout(700)
    pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('pxedCut')).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN, ['HL-1', 3])
    PA = """([x, y]) => { const c = document.querySelector('.pxed-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)); return c.getContext('2d').getImageData(x * z + (z >> 1), y * z + (z >> 1), 1, 1).data[3] === 255; }"""
    def pscr(x, y):
        r_, z_ = pg.locator('.pxed-cv').bounding_box(), pg.evaluate(ZM); mx = pg.evaluate("document.querySelector('.pxed-cv').classList.contains('flipx')")
        return r_['x'] + (r_['width'] - (x + 0.5) * z_ if mx else (x + 0.5) * z_), r_['y'] + (y + 0.5) * z_
    sq = lambda: [pg.evaluate(PA, [x, y]) for y in (2, 3, 4) for x in (2, 3, 4)]
    def pclick(n):
        pg.locator(f'.pxed-brushrow button[data-n="{n}"]').click(); pg.mouse.click(*pscr(3, 3)); pg.mouse.move(5, 5); pg.wait_for_timeout(250)
    pen_btn.click(); pclick(3); a3 = sq()
    check('374 D1: the chosen หัวแปรง button shows as pressed (only that one)', pg.evaluate("[...document.querySelectorAll('.pxed-brushrow button')].map(b => b.classList.contains('on'))") == [False, False, True])
    er_btn.click(); pclick(1); a1 = sq(); pclick(3); a0 = sq()
    check('374 D1: paint page ดินสอ หัวแปรง 3 = a 3×3 block · ยางลบ 1 = one pixel · ยางลบ 3 = the block', all(a3) and a1.count(False) == 1 and not a1[4] and not any(a0), (a3, a1, a0))
    pg.locator('.pxed-rail button[data-k="fill"]').click(); pg.wait_for_timeout(150)
    check('374 D1: หัวแปรง dims (does not move) for ถังเท', pg.evaluate("document.querySelector('.pxed-brushrow').classList.contains('dim')"))
    pg.locator('.pxed-brushrow button[data-n="1"]').click()
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    VIS = "[document.querySelector('.pxed-cv'), document.querySelector('.pxed-cut-cv')].map(e => !!e.offsetParent)"
    v_look = pg.evaluate(VIS); y0 = pg.locator('.pxed-cut-cv').bounding_box()['y']
    pg.locator('.pxed-rail button[data-k="rect"]').click(); pg.wait_for_timeout(200); v_rail = pg.evaluate(VIS); y1 = pg.locator('.pxed-cv').bounding_box()['y']
    check('374 C1: rail tools live in cut mode (paint canvas for them, cut canvas for ดู), no row comes or goes above the picture (≤ 2 px: hint text height)', v_look == [False, True] and v_rail == [True, False] and 'เลือก ▭' in pg.evaluate(RAIL) and abs(y1 - y0) <= 2, (v_look, v_rail, pg.evaluate(RAIL), y0, y1))
    pg.locator('.pxed-cuthead button').click(); pg.wait_for_timeout(300)
    nx = [n for n in names(pg) if n != 'ตัว'][0]
    t_main = tot(); pen_btn.click(); pg.wait_for_timeout(150); stroke((1, 1), (5, 1))
    cw = int(pg.evaluate(GEO)['cw']); OW = lambda: pg.evaluate(STP)['pown'].get('0', {})
    pidm = {n: i for i, n in pg.evaluate(ST)['parts']}; n1 = sum(1 for v in OW().values() if v == pidm[nx])
    pg.locator('.pxed-part', has_text='ตัว').click(); pg.wait_for_timeout(150)
    pg.locator('.pxed-rail button[data-k="move"]').click(); pg.wait_for_timeout(150)
    stroke((0, 0), (6, 2))
    pg.mouse.move(*scr(3, 1)); pg.mouse.down(); pg.mouse.move(*scr(3, 4), steps=4); pg.mouse.up(); pg.wait_for_timeout(200)
    pg.keyboard.press('Enter'); pg.wait_for_timeout(300)
    ow = OW(); moved = [ow.get(str(4 * cw + x)) for x in range(1, 6)]
    check('374 G1 → 376: ย้ายส่วน on frame 1 keeps each pixel\'s part (chosen = ตัว, the moved stroke stays ' + nx + ')', n1 >= 3 and all(v == pidm[nx] for v in moved) and cpx(3, 4) is not None and tot() == t_main, (n1, moved, cpx(3, 4), tot(), t_main))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    check('374: Ctrl+Z takes the move back in one step (pixels + parts)', cpx(3, 4) is None and sum(1 for v in OW().values() if v == pidm[nx]) == n1 and OW().get(str(4 * cw + 3)) is None, (cpx(3, 4), n1))
    nxt.click(); pg.wait_for_timeout(250); op2 = pg.evaluate(OPQ)
    bx2 = next(((x, y) for y in range(len(op2)) for x in range(len(op2[0])) if op2[y][x] and y + 2 < len(op2) and x + 2 < len(op2[0])), None)
    pg.locator('.pxed-rail button[data-k="rect"]').click(); pg.wait_for_timeout(150)
    stroke(bx2, (bx2[0] + 2, bx2[1] + 2)); pg.keyboard.press('Delete'); pg.wait_for_timeout(300)
    P2 = pg.evaluate(ST)['patch'].get('1', {}); nz = [k for k, v in P2.items() if v == 0]; e2_ = cpx(*bx2)
    prv.click(); pg.wait_for_timeout(250); e1_ = cpx(*bx2)
    check('374 B1 → 376: เลือก ▭ + Delete on frame 2 clears frame 2 only (frame 1 + main picture same)', len(nz) > 0 and e2_ is None and e1_ is not None and tot() == t_main, (len(nz), e2_, e1_, tot(), t_main))
    pg.locator('.pxed-paintside .pxed-sw').first.click(); pg.wait_for_timeout(150)
    check('374 C1: a swatch click in cut mode = colour + highlight, like the paint page', pg.evaluate("document.querySelector('.pxed-paintside .pxed-sw').getAttribute('aria-pressed')") == 'true')
    pg.screenshot(path=str(out / 'C9-374.png'))
    # set 376 (7b A1 B1 C1): per-frame pixels follow their part when the table moves (ขึ้น-ลง) or turns (หมุน) it · ↑↑ in a box = +2 · Ctrl+Z puts them back
    pg.goto(base); pg.wait_for_timeout(700)
    pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('pxedCut')).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN, ['HL-1', 3]); pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    pg.locator('.pxed-cuthead button').click(); pg.wait_for_timeout(300)
    pf = [n for n in names(pg) if n != 'ตัว'][0]
    nxt.click(); pg.wait_for_timeout(150); nxt.click(); pg.wait_for_timeout(200)
    pen_btn.click(); pg.wait_for_timeout(150); f3a = pg.evaluate(FRL)
    pick(ca); stroke((1, 8), (5, 8))
    stp = pg.evaluate(STP); pidf = {n: i for i, n in stp['parts']}[pf]; O3 = stp['pown'].get('2', {})
    check('376 F1: ดินสอ on frame 3 draws on frame 3, owned by the chosen part', f3a.startswith('เฟรม 3/') and len(O3) > 0 and all(v == pidf for v in O3.values()), (f3a, pidf, set(O3.values())))
    COLS = "([c]) => { const z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)), cv = document.querySelector('.pxed-cut-cv'), [ox, oy] = (cv.dataset.m || '0,0').split(',').map(Number), w = cv.width / z - 2 * ox, h = cv.height / z - 2 * oy, d = cv.getContext('2d').getImageData(0, 0, cv.width, cv.height).data, o = []; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const k = (((y + oy) * z + (z >> 1)) * cv.width + (x + ox) * z + (z >> 1)) * 4; if (y < 15 && d[k + 3] === 255 && '#' + [d[k], d[k + 1], d[k + 2]].map(v => v.toString(16).padStart(2, '0')).join('') === c) o.push([x, y]); } return o; }"
    tool(pg, 'ดู')
    if not pg.locator('.pxed-cuttab').is_visible(): pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300)
    pg.locator('dialog[open] button', has_text='ขึ้น-ลง').first.click(); pg.wait_for_timeout(200)
    pg.locator('.pxed-cuttab th[data-f="2"]').click(); pg.wait_for_timeout(250)
    at0 = pg.evaluate(COLS, [ca]); ys0 = sorted({y for x, y in at0})
    cell(pg, pf, 2).click(); pg.keyboard.press('ArrowUp'); pg.wait_for_timeout(150); pg.keyboard.press('ArrowUp'); pg.wait_for_timeout(300)
    foc = pg.evaluate("(() => { const a = document.activeElement; return !!a && a.tagName === 'INPUT' && !!a.closest('.pxed-cuttab'); })()")
    v2 = cell(pg, pf, 2).input_value(); blur(pg)
    pg.locator('.pxed-cuttab th[data-f="2"]').click(); pg.wait_for_timeout(250); at1 = pg.evaluate(COLS, [ca]); ys1 = sorted({y for x, y in at1})
    check('376 B1: ↑ ↑ in the table box = +2 (the box keeps focus between presses)', v2 == '2' and foc, (v2, foc))
    check('376 A1: ขึ้น-ลง +2 moves the part\'s per-frame pixels up 2 on frame 3', ys0 == [8] and ys1 == [6] and len(at1) == len(at0), (ys0, ys1, len(at0), len(at1)))
    nz_ = 0
    while cell(pg, pf, 2).input_value() != '0' and nz_ < 4: pg.keyboard.press('Control+z'); pg.wait_for_timeout(300); nz_ += 1
    pg.locator('.pxed-cuttab th[data-f="2"]').click(); pg.wait_for_timeout(250); at2 = pg.evaluate(COLS, [ca])
    check('376 A1: Ctrl+Z puts the value and the per-frame pixels back', cell(pg, pf, 2).input_value() == '0' and sorted(at2) == sorted(at0), (nz_, cell(pg, pf, 2).input_value(), len(at2)))
    pg.locator('.pxed-cuttime .seg button', has_text='หมุน °').first.click(); pg.wait_for_timeout(200)
    c3 = cell(pg, pf, 2); c3.fill('15'); c3.press('Tab'); pg.wait_for_timeout(300); blur(pg)
    pg.locator('.pxed-cuttab th[data-f="2"]').click(); pg.wait_for_timeout(250); at3 = pg.evaluate(COLS, [ca])
    check('376 C1: หมุน 15° turns the per-frame pixels with the part (they leave the straight row, still there)', len(at3) >= len(at0) - 1 and len({y for x, y in at3}) > 1 and sorted(at3) != sorted(at0), (len(at0), len(at3), sorted({y for x, y in at3})))
    pg.keyboard.press('Control+z'); pg.wait_for_timeout(300)
    pg.locator('.pxed-cuttab th[data-f="2"]').click(); pg.wait_for_timeout(250)
    check('376 C1: Ctrl+Z turns them back', sorted(pg.evaluate(COLS, [ca])) == sorted(at0), len(pg.evaluate(COLS, [ca])))
    pg.screenshot(path=str(out / 'C10-376-follow.png'))
    # set 376 A1 B1 C1 (owner): only the chosen part is tinted in ระบายใส่ชิ้น / เทสีชิ้น / ตั้งจุดหมุน (the other parts show real colours)
    HSH = "(() => { const cv = document.querySelector('.pxed-cut-cv'), d = cv.getContext('2d').getImageData(0, 0, cv.width, cv.height).data; let h = 0; for (let i = 0; i < d.length; i += 7) h = (h * 31 + d[i]) | 0; return h; })()"
    tool(pg, 'ดู'); pg.locator('.pxed-cuttab th[data-f="0"]').click(); pg.wait_for_timeout(250); h_look = pg.evaluate(HSH)
    tints = []
    for t in ('ระบายใส่ชิ้น', 'เทสีชิ้น', 'ตั้งจุดหมุน'):
        tool(pg, t); pg.locator('.pxed-part', has_text=pf).first.click(); pg.wait_for_timeout(200); a_ = pg.evaluate(HSH)
        pg.locator('.pxed-part', has_text='ตัว').first.click(); pg.wait_for_timeout(200); b_ = pg.evaluate(HSH); tints.append((t, a_ == h_look, b_ != h_look))
    check('376 A1 B1: chosen part without frame-1 pixels → picture = ดู (ตัว not tinted); ตัว chosen → tinted, in all 3 tools', all(x and y for _, x, y in tints[:2]) and tints[2][2], tints)
    # set 376 D1 E1 F1 (owner): an eye on each table row hides the row (table only, the picture stays), hidden rows fold into "ซ่อนอยู่", remembered per picture
    tool(pg, 'ดู'); pg.locator('.pxed-cuttab th[data-f="0"]').click(); pg.wait_for_timeout(250)
    ROWS = "[...document.querySelectorAll('.pxed-cuttab tr[data-pid]')].map(tr => tr.querySelector('th').textContent.trim())"
    HID = "[...document.querySelectorAll('.pxed-cuttab .pxed-unhide')].map(b => b.textContent.trim())"
    r0 = pg.evaluate(ROWS); h0 = pg.evaluate(HSH)
    pg.locator('.pxed-cuttab tr[data-pid]', has=pg.locator('th', has_text=pf)).locator('.pxed-roweye').click(); pg.wait_for_timeout(300)
    r1, hd1, h1 = pg.evaluate(ROWS), pg.evaluate(HID), pg.evaluate(HSH)
    check('376 D1 F1: eye hides that row only, it shows in ซ่อนอยู่, the picture is unchanged', pf in r0 and pf not in r1 and len(r1) == len(r0) - 1 and hd1 == [pf] and h1 == h0, (r0, r1, hd1, h1 == h0))
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(400); pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500)
    if not pg.locator('.pxed-cuttab').is_visible(): pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300)
    r2, hd2 = pg.evaluate(ROWS), pg.evaluate(HID)
    check('376 E1: the hidden row stays hidden after leaving and reopening ตัดชิ้น', pf not in r2 and hd2 == [pf], (r2, hd2))
    pg.locator('.pxed-cuttab .pxed-unhide', has_text=pf).click(); pg.wait_for_timeout(300)
    check('376 D1: clicking the name in ซ่อนอยู่ brings the row back', pg.evaluate(ROWS) == r0 and pg.evaluate(HID) == [], (pg.evaluate(ROWS), pg.evaluate(HID)))
    check('no page errors', not errs, errs[:3])
    # set 378 (owner E1 F1 G1 B1 C1): the area grows past the picture edge by itself (4 px room kept, no cap), the picture stays put,
    # a dashed line marks the old edge, the margin can be drawn on, บันทึกเป็นเฟรม keeps every pixel and writes the real pad
    pg.goto(base); pg.wait_for_timeout(700)
    pg.evaluate("Object.keys(localStorage).filter(k => k.startsWith('pxedCut')).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPEN, ['HL-1', 3]); still = pg.evaluate(STILL, 'HL-1'); pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(600)
    POS = """(() => { const cut = document.querySelector('.pxed-cut-cv'), v = cut.offsetParent ? cut : document.querySelector('.pxed-cv'), r = v.getBoundingClientRect(),
      z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)), [ox, oy] = (cut.dataset.m || '0,0').split(',').map(Number), s = r.width / (cut.width / z); return [r.left + ox * s, r.top + oy * s]; })()"""
    CNT = """(() => { const c = document.querySelector('.pxed-cut-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)), [ox] = (c.dataset.m || '0,0').split(',').map(Number), w = c.width / z, h = c.height / z, d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data;
      let n = 0, out = 0; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (d[((y * z + (z >> 1)) * c.width + x * z + (z >> 1)) * 4 + 3] === 255) { n++; if (x < ox || x >= w - ox) out++; } return [n, out]; })()"""
    # inside skips rows 0-1: with no top margin the top dashed edge runs there (a dash hit there is the line, not the picture)
    EDGE = """(sel) => { const cut = document.querySelector('.pxed-cut-cv'), c = document.querySelector(sel), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)), [ox] = (cut.dataset.m || '0,0').split(',').map(Number);
      const d = c.getContext('2d').getImageData(0, 0, c.width, 10 * z).data; let on = 0, inside = 0; for (let y = 0; y < 10 * z; y++) { if (d[(y * c.width + ox * z) * 4 + 3] >= 200) on++; if (y >= 2 && d[(y * c.width + ox * z + (z >> 1)) * 4 + 3] >= 200) inside++; } return [on / (10 * z), inside]; }"""
    g0 = pg.evaluate(GEO)
    check('378 C1: a still with 1 px room opens with a 3 px margin left + right (4 px room), none top / bottom (room ≥ 4 there)', (g0['ox'], g0['oy'], g0['cw'], g0['ch']) == (3, 0, 56, 56), g0)
    e0 = pg.evaluate(EDGE, '.pxed-cut-cv')
    check('378 G1: a dashed line marks the old picture edge (cut canvas)', e0[0] > 0.4 and e0[1] == 0, e0)
    fsw = pg.locator('.pxed-cutopts .switch').first
    if 'is-on' in (fsw.get_attribute('class') or ''): fsw.click(); pg.wait_for_timeout(300)
    if not pg.locator('.pxed-cuttab').is_visible(): pg.locator('.pxed-tabsw').click(); pg.wait_for_timeout(300)
    pg.locator('.pxed-cuttime .seg button', has_text='ซ้าย-ขวา').first.click(); pg.wait_for_timeout(200)
    pg.locator('.pxed-cuttab th[data-f="0"]').click(); pg.wait_for_timeout(250); p0 = pg.evaluate(POS); c1 = pg.evaluate(CNT)
    cb_ = cell(pg, 'ตัว', 1); cb_.fill('20'); cb_.press('Tab'); pg.wait_for_timeout(400); blur(pg)
    g1 = pg.evaluate(GEO); pg.locator('.pxed-cuttab th[data-f="0"]').click(); pg.wait_for_timeout(250); p1 = pg.evaluate(POS)
    pg.locator('.pxed-cuttab th[data-f="1"]').click(); pg.wait_for_timeout(250); c2 = pg.evaluate(CNT)
    check('378 E1: ซ้าย-ขวา +20 → the area grows right by itself (margin 23 = 20 past the edge + 3 + room), no cap', g1['ox'] == 23 and g1['cw'] == 56, g1)
    check('378 E1: the picture stays at the same spot on the screen (≤ 1 px)', abs(p1[0] - p0[0]) <= 1 and abs(p1[1] - p0[1]) <= 1, (p0, p1))
    check('378 E1: frame 2 keeps every pixel (none cut at the old edge), part of it in the margin', c2[0] == c1[0] and c2[1] > 0, (c1, c2))
    pen_btn.click(); pg.wait_for_timeout(250); p2 = pg.evaluate(POS); e1 = pg.evaluate(EDGE, '.pxed-cv')
    check('378 G1 E1: with ดินสอ (paint canvas) the dashed line shows too and the picture stays put', e1[0] > 0.4 and e1[1] == 0 and abs(p2[0] - p0[0]) <= 1 and abs(p2[1] - p0[1]) <= 1, (e1, p0, p2))
    pg.locator('.pxed-brushrow button[data-n="1"]').click(); pg.wait_for_timeout(100)
    stroke((-10, 20), (-10, 24)); st_ = pg.evaluate(STP)['patch']
    out1 = [k for k in st_.get('1', {}) if ',' in k]; out0 = [k for k in st_.get('0', {}) if ',' in k]
    check('378 B1: ดินสอ draws in the margin on frame 2 only (saved as x,y outside the picture)', len(out1) == 5 and not out0 and all(k.startswith('-10,') for k in out1), (out1, out0))
    stroke((-23, 30), (-23, 32)); g2 = pg.evaluate(GEO); p3 = pg.evaluate(POS)
    check('378 E1: drawing on the area edge grows it again (room 4 kept) and the picture stays put', g2['ox'] == 27 and abs(p3[0] - p0[0]) <= 1 and abs(p3[1] - p0[1]) <= 1, (g2, p0, p3))
    tool(pg, 'ดู'); pg.locator('.pxed-cuttab th[data-f="1"]').click(); pg.wait_for_timeout(250); c3 = pg.evaluate(CNT)
    pg.screenshot(path=str(out / 'C11-378-grow.png'))
    check('no page errors', not errs, errs[:3])
    n0 = pg.evaluate("hub.items['HL-1'].rounds.length")
    pg.locator('.pxed-bake').click(); pg.wait_for_timeout(2500)
    L = pg.evaluate(LAST, ['HL-1', still]); print('   ', L['meta'], L['w'], L['h'])
    SHN = """async () => { const r = hub.items['HL-1'].rounds.at(-1), img = new Image(); img.src = fileUrl(r.file); await img.decode(); const m = r.meta, c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = img.naturalHeight;
      const g = c.getContext('2d'); g.drawImage(img, 0, 0); const d = g.getImageData(m.fw, 0, m.fw, m.fh).data; let n = 0; for (let i = 3; i < d.length; i += 4) if (d[i]) n++; return n; }"""
    check('378 F1: บันทึกเป็นเฟรม = frames big enough for every pixel, meta.pad = the real pad 23/12/19/2', pg.evaluate("hub.items['HL-1'].rounds.length") == n0 + 1 and L['meta']['pad'] == [23, 12, 19, 2]
          and L['meta']['fw'] == 56 + 23 + 19 and L['meta']['fh'] == 56 + 14 and L['w'] == 8 * L['meta']['fw'], (L['meta'], L['w']))
    sh2 = pg.evaluate(SHN)
    check('378 F1: frame 1 = the ★ at the pad, frame 2 in the file has every pixel the editor showed (nothing cut)', L['diff1'] == 0 and sh2 == c3[0], (L['diff1'], sh2, c3))
    check('no page errors', not errs, errs[:3])
    b.close()
print(f'SUMMARY {sum(res)} / {len(res)}'); sys.exit(0 if all(res) else 1)
