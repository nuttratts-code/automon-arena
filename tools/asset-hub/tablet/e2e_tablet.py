"""Set 308c: e2e checks for hub-tablet.html on the local test server (mock db + assets).
Usage: python tools/asset-hub/tablet/e2e_tablet.py <outdir>   (starts testserver.mjs itself on :5199, needs python playwright)
Checks: clean pencil (L elbow), shapes, fill all vs joined, alpha lock, box + loop select, move / copy / nudge / flip / turn / paste,
2-finger tap undo, 3-finger tap redo, long-press eyedropper, mirror view mapping, grey + ★ underlay, save; shots 1280x800 · 800x1280 · 390x844."""
import os, subprocess, sys, time, json, urllib.request
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '_e2e_out')
os.makedirs(OUT, exist_ok=True)
res = []
def check(name, ok, info=''):
    res.append(ok); print(('PASS ' if ok else 'FAIL ') + name + (('  ' + str(info)) if info and not ok else ''))

srv = subprocess.Popen(['node', os.path.join(HERE, 'testserver.mjs')], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
try:
    for _ in range(50):
        try: urllib.request.urlopen('http://localhost:5199/pics.json', timeout=1); break
        except Exception: time.sleep(0.2)
    HELP = r"""
    window.T = {
      at(x, y) { const r = document.getElementById('stage').getBoundingClientRect(); const sx = flipOn() ? E.ox + (E.w - x - 0.5) * E.z : E.ox + (x + 0.5) * E.z; return [r.left + sx, r.top + E.oy + (y + 0.5) * E.z]; },
      px(x, y) { const i = (y * E.w + x) * 4; return [E.data[i], E.data[i + 1], E.data[i + 2], E.data[i + 3]]; },
      clearCorner(n) { for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) E.data.fill(0, (y * E.w + x) * 4, (y * E.w + x) * 4 + 4); E.base = new Uint8ClampedArray(E.data); E.undo = []; E.redo = []; changed(); },
      touch(type, id, x, y) { document.getElementById('stage').dispatchEvent(new PointerEvent(type, { pointerId: id, pointerType: 'touch', clientX: x, clientY: y, bubbles: true, isPrimary: id === 11, button: 0, buttons: type === 'pointerup' ? 0 : 1 })); },
      opaque() { for (let y = 0; y < E.h; y++) for (let x = 0; x < E.w; x++) if (E.data[(y * E.w + x) * 4 + 3] > 0) return [x, y]; return null; },
      transparent() { for (let y = E.h - 1; y >= 0; y--) for (let x = E.w - 1; x >= 0; x--) if (E.data[(y * E.w + x) * 4 + 3] === 0) return [x, y]; return null; },
      btn(txt) { const b = [...document.querySelectorAll('#side button')].find((e) => e.textContent.includes(txt)); if (!b) throw new Error('no button ' + txt); b.click(); },
    };"""
    with sync_playwright() as pw:
        br = pw.chromium.launch()
        pg = br.new_page(viewport={'width': 1280, 'height': 800}, device_scale_factor=1)
        errs = []
        pg.on('pageerror', lambda e: errs.append(str(e)))
        pg.on('console', lambda m: errs.append(m.text) if m.type == 'error' else None)
        pg.goto('http://localhost:5199/')
        pg.wait_for_selector('.tile')
        pg.evaluate(HELP)
        pg.evaluate("openEditor(S.pics.find((p) => !p.flip && p.form === 1))")
        pg.wait_for_function("E && document.getElementById('cv') && E.fitted")
        pg.evaluate("T.clearCorner(8); setTool('pen'); E.color = '#ff0000'; E.pp = true; renderSide();")
        def mdrag(pts, pause=0):
            x, y = pg.evaluate(f"T.at({pts[0][0]}, {pts[0][1]})"); pg.mouse.move(x, y); pg.mouse.down()
            for a, b in pts[1:]:
                x, y = pg.evaluate(f"T.at({a}, {b})"); pg.mouse.move(x, y, steps=3)
            pg.mouse.up()
        def px(x, y): return pg.evaluate(f"T.px({x}, {y})")
        # B2 clean pencil
        mdrag([(1, 1), (2, 1), (2, 2)])
        check('clean pencil drops the L elbow', px(2, 1)[3] == 0 and px(1, 1)[0] == 255 and px(2, 2)[0] == 255, [px(1, 1), px(2, 1), px(2, 2)])
        pg.evaluate("doUndo(); E.pp = false;")
        mdrag([(1, 1), (2, 1), (2, 2)])
        check('pencil without clean keeps the elbow', px(2, 1)[3] == 255)
        pg.evaluate("doUndo(); E.pp = true;")
        check('undo restores', px(1, 1)[3] == 0)
        # E4 shapes
        pg.evaluate("setTool('line')"); mdrag([(0, 0), (4, 2)])
        n_line = pg.evaluate("(() => { let n = 0; for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) if (T.px(x, y)[3]) n++; return n; })()")
        check('line tool draws a 5-px line', n_line == 5, n_line); pg.evaluate("doUndo()")
        pg.evaluate("setTool('rect')"); mdrag([(1, 1), (4, 4)])
        n_rect = pg.evaluate("(() => { let n = 0; for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) if (T.px(x, y)[3]) n++; return n; })()")
        check('rect tool draws a 12-px outline', n_rect == 12 and px(2, 2)[3] == 0, n_rect); pg.evaluate("doUndo()")
        pg.evaluate("setTool('ellipse')"); mdrag([(0, 0), (6, 4)])
        sym = pg.evaluate("(() => { let n = 0, bad = 0; for (let y = 0; y <= 4; y++) for (let x = 0; x <= 6; x++) { const a = T.px(x, y)[3] > 0; if (a) n++; if (a !== (T.px(6 - x, y)[3] > 0) || a !== (T.px(x, 4 - y)[3] > 0)) bad++; } return [n, bad]; })()")
        check('ellipse tool draws a symmetric ring', sym[0] >= 10 and sym[1] == 0 and px(3, 2)[3] == 0, sym); pg.evaluate("doUndo()")
        # B4 fill all vs joined
        pg.evaluate("setTool('pen')"); mdrag([(0, 0)]); mdrag([(3, 0)])
        pg.evaluate("setTool('fill'); E.color = '#0000ff'; E.fillAll = false;"); mdrag([(0, 0)])
        check('joined fill changes one spot', px(0, 0)[2] == 255 and px(3, 0)[0] == 255)
        pg.evaluate("doUndo(); E.fillAll = true;"); mdrag([(0, 0)])
        check('fill all changes every spot of that colour', px(0, 0)[2] == 255 and px(3, 0)[2] == 255)
        pg.evaluate("doUndo(); doUndo(); doUndo(); E.fillAll = false;")
        # E1 alpha lock
        ox, oy = pg.evaluate("T.opaque()")
        before = px(ox, oy)
        pg.evaluate("setTool('pen'); E.color = '#00ff00'; E.lock = true;")
        mdrag([(5, 5)]); mdrag([(ox, oy)])
        check('alpha lock: no paint on clear pixels', px(5, 5)[3] == 0)
        check('alpha lock: paints on coloured pixels', px(ox, oy)[:3] == [0, 255, 0], [before, px(ox, oy)])
        pg.evaluate("doUndo(); E.lock = false; E.color = '#ff0000';")
        # B1 select box → move by drag → place
        mdrag([(1, 1)])
        pg.evaluate("setTool('sel')"); mdrag([(0, 0), (2, 2)])
        check('box select makes a 3x3 selection', pg.evaluate("E.sel ? E.sel.reduce((a, b) => a + b, 0) : 0") == 9)
        pg.screenshot(path=os.path.join(OUT, 'sel_1280.png'))
        mdrag([(1, 1), (3, 1), (5, 1)])
        check('drag inside the selection lifts a floating piece', pg.evaluate("!!E.float && E.float.x === 4"), pg.evaluate("E.float && [E.float.x, E.float.y]"))
        pg.screenshot(path=os.path.join(OUT, 'float_1280.png'))
        pg.evaluate("T.btn('✓ วาง')")
        check('place: piece at the new spot, old spot clear', px(5, 1)[0] == 255 and px(1, 1)[3] == 0 and not pg.evaluate("!!E.float"))
        pg.evaluate("doUndo()")
        check('undo puts the move back', px(1, 1)[0] == 255 and px(5, 1)[3] == 0)
        # copy + nudge + place, then paste from the clip
        mdrag([(0, 0), (1, 1)])
        pg.evaluate("T.btn('⧉ ก๊อป'); for (let i = 0; i < 2; i++) document.querySelector('#side .nudge button[aria-label=\"เลื่อนขวา\"]').click();")
        pg.evaluate("T.btn('✓ วาง')")
        check('copy + 2 nudges keeps the original', px(1, 1)[0] == 255 and px(3, 1)[0] == 255, [px(1, 1), px(3, 1)])
        pg.evaluate("T.btn('📋 วางชิ้นที่ก๊อป')")
        check('paste makes a floating piece', pg.evaluate("!!E.float"))
        fw = pg.evaluate("[E.float.w, E.float.h]")
        pg.evaluate("T.btn('⟳ หมุน 90°')")
        check('turn 90 swaps width and height', pg.evaluate("[E.float.w, E.float.h]") == fw[::-1] or fw[0] == fw[1])
        pg.evaluate("T.btn('⇋ กลับซ้าย-ขวา'); T.btn('✕ ยกเลิก')")
        check('cancel drops a pasted piece', not pg.evaluate("!!E.float") and px(3, 1)[0] == 255)
        # loop select
        pg.evaluate("setTool('lasso')"); mdrag([(0, 0), (6, 0), (6, 6), (0, 6), (0, 1)])
        n_l = pg.evaluate("E.sel ? E.sel.reduce((a, b) => a + b, 0) : 0")
        check('loop select covers the drawn area', 40 <= n_l <= 60, n_l)
        pg.evaluate("dropSel(); setTool('pen');")
        # B3 gestures: 2-finger tap = undo, 3-finger tap = redo, long press = eyedropper
        mdrag([(6, 0)])
        u = pg.evaluate("E.undo.length")
        pg.evaluate("(() => { const [a, b] = T.at(20, 20), [c, d] = T.at(30, 20); T.touch('pointerdown', 11, a, b); T.touch('pointerdown', 12, c, d); T.touch('pointerup', 11, a, b); T.touch('pointerup', 12, c, d); })()")
        check('two-finger tap = undo', pg.evaluate("E.undo.length") == u - 1 and px(6, 0)[3] == 0)
        pg.evaluate("(() => { const p = [T.at(20, 20), T.at(30, 20), T.at(25, 30)]; p.forEach(([x, y], i) => T.touch('pointerdown', 21 + i, x, y)); p.forEach(([x, y], i) => T.touch('pointerup', 21 + i, x, y)); })()")
        check('three-finger tap = redo', px(6, 0)[3] == 255)
        pg.evaluate("E.color = '#123456'")
        cx, cy = pg.evaluate(f"T.at({ox}, {oy})")
        want = pg.evaluate(f"(() => {{ const p = T.px({ox}, {oy}); return rgbHex(p[0], p[1], p[2]); }})()")
        snap = pg.evaluate("Array.from(E.data).join(',')")
        pg.evaluate(f"T.touch('pointerdown', 31, {cx}, {cy})"); time.sleep(0.7); pg.evaluate(f"T.touch('pointerup', 31, {cx}, {cy})")
        check('long press picks the colour', pg.evaluate("E.color") == want, [pg.evaluate("E.color"), want])
        check('long press leaves no paint', pg.evaluate("Array.from(E.data).join(',')") == snap)
        # E2 mirror view: the pointer still lands on the right file pixel
        pg.evaluate("T.btn('⇋ กลับภาพดู'); E.color = '#ff00aa';")
        check('mirror view on + badge', pg.evaluate("E.viewFlip && document.getElementById('stb').textContent.includes('กลับข้าง')"))
        mdrag([(7, 7)])
        check('mirror view maps the pointer', px(7, 7)[:3] == [255, 0, 170], px(7, 7))
        # E3 grey + underlay
        pg.evaluate("document.getElementById('greySw').click(); document.getElementById('ghostSw').click();")
        check('grey + underlay switches on', pg.evaluate("E.grey && E.ghostOn && !!E.ghost"))
        pg.screenshot(path=os.path.join(OUT, 'views_1280.png'))
        pg.evaluate("document.getElementById('greySw').click(); document.getElementById('ghostSw').click(); T.btn('⇋ กลับภาพดู');")
        # save
        pg.evaluate("save()")
        pg.wait_for_function("!E.dirty", timeout=5000)
        check('save writes one edits row', pg.evaluate("window.__store.edits.size") == 1)
        # layout shots + overflow audit
        pg.evaluate("setTool('sel'); selectAll(); liftSel(false);")
        for w, h, tag in [(1280, 800, 'tablet_land'), (800, 1280, 'tablet_port'), (390, 844, 'phone')]:
            pg.set_viewport_size({'width': w, 'height': h}); time.sleep(0.3)
            pg.screenshot(path=os.path.join(OUT, f'{tag}.png'))
            a = pg.evaluate("(() => { const o = { small: [], hscroll: document.documentElement.scrollWidth > innerWidth + 1 }; for (const e of document.querySelectorAll('#side button, #bar button')) { const r = e.getBoundingClientRect(); if (r.width >= 1 && (r.height < 24 || r.width < 24)) o.small.push(e.textContent.trim().slice(0, 14) + ':' + Math.round(r.width) + 'x' + Math.round(r.height)); } return o; })()")
            check(f'layout {tag}: no sideways scroll, tap targets >= 24 px', not a['hscroll'] and not a['small'], a)
        pg.evaluate("cancelFloat()")
        check('no page errors', not errs, errs[:5])
        br.close()
finally:
    srv.terminate()
    try: os.remove(os.path.join(HERE, 'last_upload.png'))
    except OSError: pass
print(f'SUMMARY {sum(res)} / {len(res)}')
