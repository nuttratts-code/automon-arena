"""Set 364 (owner A1 B1 C1 D1): pixel editor tool "ย้ายส่วน" — drag a selected part to move it as one piece; it becomes its own layer
above / below the layer it came from; the hole it leaves is filled with the piece's edge colours stretched along the move
(switch "ทิ้งสีตามทางที่ย้าย", on by default; off = clear hole). This frame only.
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_set364.py <outdir>  (server on 127.0.0.1:5188)
Needs WN-1 with a ★ still (still step "แก้พิกเซล")."""
import sys
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]
BASE = "http://127.0.0.1:5188"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def walk(a, b):  # same Bresenham as walk() in app.js
    x0, y0 = a; x1, y1 = b; dx = abs(x1 - x0); dy = -abs(y1 - y0); sx = 1 if x0 < x1 else -1; sy = 1 if y0 < y1 else -1; err = dx + dy; out = []
    while True:
        out.append((x0, y0))
        if x0 == x1 and y0 == y1: break
        e2 = 2 * err
        if e2 >= dy: err += dy; x0 += sx
        if e2 <= dx: err += dx; y0 += sy
    return out
def expect(orig, W, H, box, dx, dy, trail, below):
    x0, y0, x1, y1 = box
    piece = {(x, y): orig[y * W + x] for y in range(y0, y1 + 1) for x in range(x0, x1 + 1) if orig[y * W + x][3]}
    main = list(orig)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1): main[y * W + x] = (0, 0, 0, 0)
    if trail:
        for sx, sy in walk((0, 0), (dx, dy))[:-1]:
            for (x, y), c in piece.items():
                tx, ty = x + sx, y + sy
                if 0 <= tx < W and 0 <= ty < H and (tx, ty) in piece: main[ty * W + tx] = c
    pl = [(0, 0, 0, 0)] * (W * H)
    for (x, y), c in piece.items():
        tx, ty = x + dx, y + dy
        if 0 <= tx < W and 0 <= ty < H: pl[ty * W + tx] = c
    out = [(0, 0, 0, 0)] * (W * H)
    for L in ([pl, main] if below else [main, pl]):
        for i, c in enumerate(L):
            if c[3]: out[i] = c
    return out
ED = "dialog.pxed-dlg[open]"
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1600, "height": 900})
    errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.on("dialog", lambda d: d.accept())
    pg.goto(BASE + "/"); pg.wait_for_timeout(1000)
    pg.evaluate("localStorage.removeItem('pxedMvZ'); localStorage.removeItem('pxedMvTrail')")
    pg.evaluate("ui.tab='chars'; ui.step='still'; ui.sel=null; openItem('WN-1')"); pg.wait_for_timeout(1200)
    pg.locator(".actbar button", has_text="แก้พิกเซล").first.click(); pg.wait_for_timeout(1200)
    check("editor opens", pg.locator(f"{ED} .pxed-cv").count() == 1)
    info = pg.evaluate("(()=>{const c=document.querySelector('dialog.pxed-dlg[open] .pxed-cv');const z=parseInt(document.querySelector('dialog.pxed-dlg[open] .pxed b').textContent.slice(1));return {cw:c.width,ch:c.height,z,mir:c.classList.contains('flipx')}})()")
    z = info["z"]; W = info["cw"] // z; H = info["ch"] // z; MIR = info["mir"]
    def scr(x, y):
        bb = pg.locator(f"{ED} .pxed-cv").bounding_box(); s = bb["width"] / W
        return (bb["x"] + bb["width"] - (x + 0.5) * s if MIR else bb["x"] + (x + 0.5) * s), bb["y"] + (y + 0.5) * s
    def drag(a, c):
        pg.mouse.move(*scr(*a)); pg.mouse.down(); pg.mouse.move(*scr(*c), steps=8); pg.mouse.up(); pg.wait_for_timeout(120)
    def away():
        pg.mouse.move(5, 5); pg.wait_for_timeout(80)
    def pix():
        away()
        return [tuple(v) for v in pg.evaluate(f"(()=>{{const c=document.querySelector('dialog.pxed-dlg[open] .pxed-cv'),z={z},W={W},H={H};const d=c.getContext('2d').getImageData(0,0,c.width,c.height).data,o=[];for(let y=0;y<H;y++)for(let x=0;x<W;x++){{const i=((y*z+(z>>1))*c.width+x*z+(z>>1))*4;o.push([d[i],d[i+1],d[i+2],d[i+3]])}}return o}})()")]
    layers = lambda: pg.locator(f"{ED} .pxed-lyr .pxed-lname span").all_text_contents()
    tool = lambda t: pg.locator(f"{ED} .pxed-rail .seg button", has_text=t).first.click()
    row = pg.locator(f"{ED} .pxed-moverow")
    orig = pix()
    op = [i for i, c in enumerate(orig) if c[3]]
    xs = [i % W for i in op]; ys = [i // W for i in op]
    bx0, bx1, by0, by1 = min(xs), max(xs), min(ys), max(ys)
    box = (bx0, by0, bx1, by0 + (by1 - by0) // 2)  # upper half of the creature
    inside = next(i for i in op if box[0] <= i % W <= box[2] and box[1] <= i // W <= box[3]); ip = (inside % W, inside // W)
    check("tool ย้ายส่วน exists", pg.locator(f"{ED} .seg button", has_text="ย้ายส่วน").count() == 1)
    check("move row hidden with other tools", row.is_hidden())
    tool("ย้ายส่วน")
    check("move row shows with the tool: บน chosen + trail on by default",
          row.is_visible() and row.locator("button.on", has_text="บนภาพหลัก").count() == 1 and row.locator(".switch").get_attribute("aria-checked") == "true")
    L0 = layers()
    # A: trail on, above, up 2
    drag((box[0], box[1]), (box[2], box[3]))
    drag(ip, (ip[0], ip[1] - 2))
    check("while moving: piece floats (place / cancel row shows)", pg.locator(f"{ED} .pxed-float").is_visible())
    mid = pix()
    expA = expect(orig, W, H, box, 0, -2, True, False)
    check("preview while moving = result (trail + above)", mid == expA, sum(1 for a, c in zip(mid, expA) if a != c))
    pg.keyboard.press("Enter"); pg.wait_for_timeout(150)
    got = pix()
    check("A: up 2, trail on, above = expected pixels", got == expA, sum(1 for a, c in zip(got, expA) if a != c))
    check("A: hole is filled (no clear pixel where the creature was)", all(got[i][3] for i in op if box[1] <= i // W <= box[3] and box[0] <= i % W <= box[2]))
    L1 = layers()
    check("A: new layer 'ย้าย 1' right above ภาพหลัก, chosen", len(L1) == len(L0) + 1 and L1[0].startswith("ย้าย 1") and pg.locator(f"{ED} .pxed-lyr.on .pxed-lname span").text_content().startswith("ย้าย 1"), L1)
    pg.screenshot(path=f"{OUT}/set364_a_trail_above.png")
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(150)
    check("undo: one step brings the picture + layers back", pix() == orig and layers() == L0, layers())
    # B: trail off, below, right 3
    row.locator("button", has_text="ใต้ภาพหลัก").click(); row.locator(".switch").click(); pg.wait_for_timeout(80)
    check("switches: ใต้ on, trail off", row.locator("button.on", has_text="ใต้ภาพหลัก").count() == 1 and row.locator(".switch").get_attribute("aria-checked") == "false")
    drag((box[0], box[1]), (box[2], box[3]))
    drag(ip, (ip[0] + 3, ip[1]))
    pg.keyboard.press("Enter"); pg.wait_for_timeout(150)
    got = pix(); expB = expect(orig, W, H, box, 3, 0, False, True)
    check("B: right 3, trail off, below = expected pixels", got == expB, sum(1 for a, c in zip(got, expB) if a != c))
    check("B: hole left clear somewhere", any(not got[i][3] for i in op if box[1] <= i // W <= box[3] and box[0] <= i % W <= box[2]))
    L2 = layers()
    check("B: new layer below ภาพหลัก", len(L2) == len(L0) + 1 and L2[-1].startswith("ย้าย") and L2[-2].startswith("ภาพหลัก"), L2)
    pg.screenshot(path=f"{OUT}/set364_b_clear_below.png")
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(150)
    # C: Esc while moving = nothing changes
    drag((box[0], box[1]), (box[2], box[3])); drag(ip, (ip[0] + 1, ip[1] + 1))
    pg.keyboard.press("Escape"); pg.wait_for_timeout(150)
    check("C: Esc while moving = picture + layers unchanged", pix() == orig and layers() == L0)
    # D: a selection made with another tool carries into ย้ายส่วน; the old drag-out copy still works with เลือก ▭
    tool("เลือก ▭"); drag((box[0], box[1]), (box[2], box[3]))
    tool("ย้ายส่วน"); drag(ip, (ip[0], ip[1] + 1)); pg.wait_for_timeout(80)
    check("D: selection from เลือก ▭ is kept by ย้ายส่วน (drag moved it)", pg.locator(f"{ED} .pxed-float").is_visible())
    pg.keyboard.press("Escape"); pg.wait_for_timeout(100)
    check("D: Esc puts it back, editor stays open", pg.locator(ED).count() == 1 and pix() == orig)
    tool("เลือก ▭"); drag((box[0], box[1]), (box[2], box[3])); drag(ip, (ip[0] + 2, ip[1]))
    pg.keyboard.press("Enter"); pg.wait_for_timeout(150)
    got = pix()
    check("D: เลือก ▭ drag inside still = copy (original stays)", all(got[i] == orig[i] for i in op if not (box[0] <= i % W <= box[2] + 2 and box[1] <= i // W <= box[3])) and all(got[i][3] for i in op))
    check("D: move row hidden on เลือก ▭", row.is_hidden())
    # E: choices remembered for the next editor
    check("E: choices kept in this browser", pg.evaluate("localStorage.getItem('pxedMvZ')") == "below" and pg.evaluate("localStorage.getItem('pxedMvTrail')") == "0")
    check("no page errors", not errs, errs[:3])
    b.close()
print(f"{sum(res)}/{len(res)} passed")
