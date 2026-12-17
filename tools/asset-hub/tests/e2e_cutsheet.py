"""Set 380 (owner A1 B1 C2 D1): "ตัดชิ้น · ขยับ" on a frames sheet takes the WHOLE sheet.
Each cut frame k = sheet frame k as it is (8 frames always: more = the first 8, fewer = the last one repeated); parts painted once
on frame 1 cut every frame at the same spots (B1); switch "ทั้งแผ่น" above the cut button (sheets only, remembered, locked while cut mode is on) off =
the old way (the frame on screen only). A fresh whole-sheet state starts with the sheet's own ms + ไป-กลับ.
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_cutsheet.py <outdir> [base]  (server on 127.0.0.1:5188)
Needs HL-1 with a form-3 frames round of 8 frames whose frames are not all the same. Writes 1 new frames round into the test copy."""
import sys, pathlib
from playwright.sync_api import sync_playwright
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
base = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:5188'
errs, res = [], []
def check(name, cond, info=''):
    res.append(bool(cond)); print(('PASS ' if cond else 'FAIL ') + name + (f'  [{info}]' if info != '' else ''))
# the newest HL-1 form-3 frames round with 8 frames
PICK = "(() => { const r = hub.items['HL-1'].rounds.filter(r => r.slot === 'frames' && r.form === 3 && r.meta && r.meta.n === 8 && !r.archived).at(-1); return r ? r.id : null; })()"
# open the editor on frame k of that round; n = pretend the sheet has n frames (cols n: frames past the file are empty)
OPENR = """async ([rid, k, n]) => { const it = hub.items['HL-1'], r0 = it.rounds.find(r => r.id === rid);
  const r = n ? { ...r0, meta: { ...r0.meta, n, cols: n } } : r0; pixelEditor(it, r, { frame: k }); await new Promise(s => setTimeout(s, 1500)); }"""
# sheet frame k of the real file as packed pixels (0 = clear)
SHEET = """async ([rid]) => { const r = hub.items['HL-1'].rounds.find(r => r.id === rid), img = new Image(); img.src = fileUrl(r.file); await img.decode();
  const m = r.meta, c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = img.naturalHeight; const g = c.getContext('2d'); g.drawImage(img, 0, 0);
  const out = []; for (let k = 0; k < m.n; k++) { const d = g.getImageData(k * m.fw, 0, m.fw, m.fh).data, a = []; for (let i = 0; i < d.length; i += 4) a.push(d[i + 3] ? ((d[i] << 24 | d[i + 1] << 16 | d[i + 2] << 8 | d[i + 3]) >>> 0) : 0); out.push(a); }
  return { fw: m.fw, fh: m.fh, pad: m.pad, ms: m.ms, pp: !!m.pingpong, frames: out }; }"""
# the cut canvas as picture pixels (centre of each zoomed cell), margin taken off
CUTPX = """(() => { const c = document.querySelector('.pxed-cut-cv'), z = parseInt(document.querySelector('.pxed-viewbar b').textContent.slice(1)), [ox, oy] = (c.dataset.m || '0,0').split(',').map(Number);
  const W = c.width / z, H = c.height / z, d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data, a = [];
  for (let y = oy; y < H - oy; y++) for (let x = ox; x < W - ox; x++) { const o = ((y * z + (z >> 1)) * c.width + x * z + (z >> 1)) * 4; a.push(d[o + 3] ? ((d[o] << 24 | d[o + 1] << 16 | d[o + 2] << 8 | d[o + 3]) >>> 0) : 0); }
  return { w: W - 2 * ox, h: H - 2 * oy, a }; })()"""
def diff(a, b): return sum(1 for x, y in zip(a, b) if x != y) + abs(len(a) - len(b))
def blur(pg): pg.evaluate("document.activeElement && document.activeElement.blur()")
def frames_seen(pg, n=8):
    """step through the cut frames with → (frame 1 first) and read each one"""
    out = []
    h0 = pg.locator('.pxed-cuttab th[data-f="0"]')
    if h0.count() and h0.is_visible(): h0.click(); pg.wait_for_timeout(250)  # a table edit leaves that frame on screen
    for k in range(n):
        out.append(pg.evaluate(CUTPX)); blur(pg); pg.keyboard.press('ArrowRight'); pg.wait_for_timeout(150)
    return out
def close_editor(pg):
    pg.evaluate("document.querySelector('dialog.pxed-dlg[open]') && document.querySelector('dialog.pxed-dlg[open]').close()"); pg.wait_for_timeout(300)
SW = '.pxed-rail .pxed-cutsheet'

with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1600, 'height': 900})
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.on('dialog', lambda d: d.accept())
    pg.goto(base); pg.wait_for_timeout(800)
    pg.evaluate("Object.keys(localStorage).filter(k => /^pxedCut/.test(k)).forEach(k => localStorage.removeItem(k))")
    rid = pg.evaluate(PICK); check('test data: HL-1 has a form-3 frames round of 8 frames', rid, rid)
    S = pg.evaluate(SHEET, [rid]); F = S['frames']
    check('test data: the sheet frames are not all the same', any(diff(F[0], f) for f in F[1:]))
    # a still: no switch
    pg.evaluate("async () => { const it = hub.items['HL-1']; pixelEditor(it, usedPic(it, 3)); await new Promise(s => setTimeout(s, 1500)); }")
    check('a still: no ทั้งแผ่น switch', pg.locator(SW).count() == 1 and not pg.locator(SW).is_visible())
    close_editor(pg)
    # A1: whole sheet, opened on frame 3
    pg.evaluate(OPENR, [rid, 2, 0])
    sw = pg.locator(SW)
    check('a sheet: switch ทั้งแผ่น right above ตัดชิ้น, on by default', sw.is_visible() and sw.get_attribute('aria-checked') == 'true' and 'ทั้งแผ่น' in sw.text_content())
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(700)
    check('cut mode on: the switch is locked', sw.is_disabled())
    h3 = pg.locator('dialog.pxed-dlg[open] h3').text_content()
    check('whole sheet: the editor moved to frame 1 (frame 1 = the picture the paint tools work on)', 'เฟรม 1/8' in h3, h3)
    seen = frames_seen(pg)
    d8 = [diff(seen[k]['a'], F[k]) for k in range(8)]
    check('A1: every cut frame k = sheet frame k, pixel for pixel (nothing moved yet)', seen[0]['w'] == S['fw'] and seen[0]['h'] == S['fh'] and d8 == [0] * 8, (seen[0]['w'], seen[0]['h'], d8))
    pg.screenshot(path=str(out / 'S1-sheet-cut.png'))
    # B1: move ตัว up 2 on frame 3 → frame 3 = sheet frame 3 two pixels higher, the others unchanged
    tab = pg.locator('.pxed-tabsw')
    if tab.get_attribute('aria-checked') != 'true': tab.click(); pg.wait_for_timeout(300)
    cb = pg.locator('.pxed-cuttab tr', has=pg.locator('th', has_text='ตัว')).locator('input').nth(2); cb.fill('2'); cb.press('Tab'); pg.wait_for_timeout(500); blur(pg)
    seen = frames_seen(pg)
    w, hh = S['fw'], S['fh']; f3 = seen[2]
    ow = (f3['w'] - w) // 2; oh = (f3['h'] - hh) // 2  # the area may have grown (same both sides)
    exp = [0] * (f3['w'] * f3['h'])
    for y in range(hh):
        for x in range(w):
            c = F[2][y * w + x]
            if c and 0 <= y - 2 + oh < f3['h']: exp[(y - 2 + oh) * f3['w'] + x + ow] = c
    check('B1: ตัว +2 on frame 3 = sheet frame 3 moved 2 px up (its own pixels, not frame 1\'s)', diff(f3['a'], exp) == 0, diff(f3['a'], exp))
    keep = [diff(seen[k]['a'], F[k]) for k in (0, 1, 3, 4, 5, 6, 7) if seen[k]['w'] == w]
    check('B1: the other frames stay their own sheet frame', len(keep) == 7 and keep == [0] * 7, keep)
    # bake
    n0 = pg.evaluate("hub.items['HL-1'].rounds.length")
    pg.locator('.pxed-bake').click(); pg.wait_for_timeout(2500)
    L = pg.evaluate("(() => { const r = hub.items['HL-1'].rounds.at(-1); return { n: hub.items['HL-1'].rounds.length, slot: r.slot, star: !!r.star, form: r.form, note: r.note, orig: r.orig, meta: r.meta, file: r.file }; })()")
    m = L['meta']
    check('bake: one new frames round, not starred, form 3, note "ทั้งชุด 8 เฟรม"', L['n'] == n0 + 1 and L['slot'] == 'frames' and not L['star'] and L['form'] == 3 and 'ทั้งชุด 8 เฟรม' in L['note'] and '-sheet' in (L['orig'] or ''), (L['note'], L['orig']))
    check('bake: 8 frames, the sheet\'s own ms + ไป-กลับ (fresh state)', m['n'] == 8 and m['ms'] == S['ms'] and bool(m.get('pingpong')) == S['pp'], m)
    NEW = """async ([f]) => { const img = new Image(); img.src = fileUrl(f); await img.decode(); const c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = img.naturalHeight;
      const g = c.getContext('2d'); g.drawImage(img, 0, 0); return g.getImageData(0, 0, c.width, c.height).data.length / 4 === c.width * c.height ? [c.width, c.height] : null; }"""
    sp = S['pad'] or [0, 0, 0, 0]
    l, t = m['pad'][0] - sp[0], m['pad'][1] - sp[1]
    CROP = """async ([f, fw, l, t, w, h]) => { const img = new Image(); img.src = fileUrl(f); await img.decode(); const c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = img.naturalHeight;
      const g = c.getContext('2d'); g.drawImage(img, 0, 0); const out = []; for (let k = 0; k < 8; k++) { const d = g.getImageData(k * fw + l, t, w, h).data, a = []; for (let i = 0; i < d.length; i += 4) a.push(d[i + 3] ? ((d[i] << 24 | d[i + 1] << 16 | d[i + 2] << 8 | d[i + 3]) >>> 0) : 0); out.push(a); } return out; }"""
    got = pg.evaluate(CROP, [L['file'], m['fw'], l, t, w, hh])
    dd = [diff(got[k], F[k]) for k in (0, 1, 3, 4, 5, 6, 7)]
    check('bake: the saved frames 1, 2, 4–8 = the sheet frames exactly (pad = sheet pad + room)', dd == [0] * 7 and l >= 0 and t >= 0, (dd, m['pad']))
    check('no page errors', not errs, errs[:3])
    # D1: switch off = the old way (the frame on screen only)
    pg.evaluate(OPENR, [rid, 2, 0])
    sw = pg.locator(SW); sw.click(); pg.wait_for_timeout(200)
    check('D1: switch off is remembered', sw.get_attribute('aria-checked') == 'false' and pg.evaluate("localStorage.getItem('pxedCutSheet')") == '0')
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(700)
    seen = frames_seen(pg)
    dd = [diff(s['a'], F[2]) for s in seen]
    check('D1: switch off = every cut frame is the frame on screen (frame 3), like before set 380', dd == [0] * 8 and 'เฟรม 3/8' in pg.locator('dialog.pxed-dlg[open] h3').text_content(), dd)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(300)
    check('leaving cut mode unlocks the switch', not sw.is_disabled())
    sw.click(); pg.wait_for_timeout(200); close_editor(pg)
    # C2: fewer frames → the last one repeated · more → the first 8
    pg.evaluate("Object.keys(localStorage).filter(k => /^pxedCut:/.test(k)).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPENR, [rid, 0, 6]); pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(700)
    seen = frames_seen(pg)
    dd = [diff(seen[k]['a'], F[min(k, 5)]) for k in range(8)]
    check('C2: a 6-frame sheet → 8 frames, frames 7–8 = frame 6', dd == [0] * 8, dd)
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(300); close_editor(pg)
    pg.evaluate("Object.keys(localStorage).filter(k => /^pxedCut:/.test(k)).forEach(k => localStorage.removeItem(k))")
    pg.evaluate(OPENR, [rid, 0, 10]); pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(700)
    seen = frames_seen(pg, 9)
    dd = [diff(seen[k]['a'], F[k]) for k in range(8)]
    check('C2: a 10-frame sheet → the first 8 frames, then back to frame 1', dd == [0] * 8 and diff(seen[8]['a'], F[0]) == 0, dd)
    pg.screenshot(path=str(out / 'S2-sheet-10.png'))
    pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(300); close_editor(pg)
    # the switch never moves (set 376 H1): ← กลับไปวาด wraps to 2 lines at 1100 px, so the switch sits ABOVE the cut button
    moved = []
    for vw, vh in ((1600, 900), (1100, 800)):
        pg.set_viewport_size({'width': vw, 'height': vh}); pg.wait_for_timeout(300)
        pg.evaluate(OPENR, [rid, 0, 0]); b0 = pg.locator(SW).bounding_box()
        pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(500); b1 = pg.locator(SW).bounding_box()
        moved.append((vw, max(abs(b0[k] - b1[k]) for k in ('x', 'y', 'width'))))
        pg.locator('.pxed-cutb').click(); pg.wait_for_timeout(300); close_editor(pg)
    check('the ทั้งแผ่น switch stays put when cut mode turns on (1600 + 1100 px, ≤ 1 px)', all(m <= 1 for _, m in moved), moved)
    check('no page errors', not errs, errs[:3])
    b.close()
print(f'SUMMARY {sum(res)} / {len(res)}'); sys.exit(0 if all(res) else 1)
