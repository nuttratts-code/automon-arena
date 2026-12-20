"""Set 360 (owner A1 B1 C1 D1 G1): pixel editor "ดึงสี" — select spots (เลือกตามสี / เลือกทีละเม็ด / กรอบ / วาดล้อม),
then the selected pixels take their colours from the ★ still or another frame of the sheet (per colour: most common source colour at the same spots).
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_set360.py <outdir>  (server on 127.0.0.1:5188)
Makes its own creature T-1 (fixture_frames.py, set 394: 8 frames with meta.pad + a ★ still) - no owner picture is read or changed."""
import io, sys, urllib.request, urllib.parse
from collections import Counter
from playwright.sync_api import sync_playwright
from PIL import Image
import fixture_frames
OUT = sys.argv[1]
BASE = "http://127.0.0.1:5188"
fixture_frames.make(BASE)
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def png(f):
    return Image.open(io.BytesIO(urllib.request.urlopen(BASE + "/f/" + "/".join(urllib.parse.quote(x) for x in f.split("/"))).read())).convert("RGBA")
def pull(tgt, srcf, mask):
    """expected result of A1 on one frame (lists of RGBA tuples): per target colour, the first most common source colour at the same spots"""
    votes = {}
    for i, on in enumerate(mask):
        t, s = tgt[i], srcf[i]
        if on and t[3] and s[3]:
            votes.setdefault(t[:3], Counter())[s[:3]] += 1
    mp = {}
    for a, c in votes.items():
        best, bn = None, 0
        for b, n in c.items():  # Counter keeps insertion order = scan order, like the JS Map
            if n > bn: best, bn = b, n
        if best != a: mp[a] = best
    return [((*mp[t[:3]], t[3]) if mask[i] and t[3] and t[:3] in mp else t) for i, t in enumerate(tgt)], mp
EDITOR = "dialog.pxed-dlg[open]"
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1600, "height": 900})
    errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.on("dialog", lambda d: d.accept())
    hub = lambda: pg.evaluate("fetch('/api/hub').then(r=>r.json())")
    pg.goto(BASE + "/"); pg.wait_for_timeout(1000)
    r0 = [r for r in hub()["items"]["T-1"]["rounds"] if r["slot"] == "frames" and r.get("meta", {}).get("n") == 8 and r["meta"].get("pad")][-1]
    m = r0["meta"]; fw, fh = m["fw"], m["fh"]
    sheet = png(r0["file"]); F = [list(sheet.crop((i * fw, 0, (i + 1) * fw, fh)).get_flattened_data()) for i in range(8)]
    def open_ed(rid, k):
        pg.evaluate(f"(()=>{{const it=hub.items['T-1']; pixelEditor(it, it.rounds.find(r=>r.id==='{rid}'), {{frame:{k}}})}})()"); pg.wait_for_timeout(1500)
    pg.evaluate("hub.settings.showFrames=true; ui.tab='chars'; ui.step='frames'; openItem('T-1'); render()"); pg.wait_for_timeout(800)
    open_ed(r0["id"], 1)
    info = pg.evaluate("(()=>{const c=document.querySelector('.pxed-cv');const z=parseInt(document.querySelector('.pxed b').textContent.slice(1));return {cw:c.width,ch:c.height,z,mir:c.classList.contains('flipx')}})()")
    z = info["z"]; W = info["cw"] // z; H = info["ch"] // z; MIR = info["mir"]
    check("frame size = sheet frame", (W, H) == (fw, fh), (W, H, fw, fh))
    def scr(x, y):
        bb = pg.locator(".pxed-cv").bounding_box(); s = bb["width"] / W
        return (bb["x"] + bb["width"] - (x + 0.5) * s if MIR else bb["x"] + (x + 0.5) * s), bb["y"] + (y + 0.5) * s
    def click(x, y, shift=False):
        if shift: pg.keyboard.down("Shift")
        pg.mouse.click(*scr(x, y))
        if shift: pg.keyboard.up("Shift")
        pg.wait_for_timeout(80)
    tool = lambda t: pg.locator(f"{EDITOR} .pxed-rail .seg button", has_text=t).click()
    box = pg.locator(f"{EDITOR} .pxed-pull"); infoT = lambda: box.locator(".pxed-pullinfo").text_content()
    check("tools เลือกตามสี + เลือกทีละเม็ด exist", pg.locator(f"{EDITOR} .seg button", has_text="เลือกตามสี").count() == 1 and pg.locator(f"{EDITOR} .seg button", has_text="เลือกทีละเม็ด").count() == 1)
    check("no selection = no ดึงสี box", box.is_hidden())
    src = box.locator("select")
    check("source list = ★ + 8 frames, ★ first and chosen", src.locator("option").count() == 9 and src.input_value() == "star", src.input_value())
    f1 = F[1]; op = [i for i, q in enumerate(f1) if q[3]]
    # dot tool: click = in / out
    tool("เลือกทีละเม็ด"); a, c2 = op[len(op) // 3], op[2 * len(op) // 3]
    click(a % W, a // W); click(c2 % W, c2 // W)
    check("dot: 2 clicks = 2 pixels selected, box shows", box.is_visible() and infoT().startswith("2 เม็ด"), infoT())
    click(a % W, a // W)
    check("dot: click a selected pixel = out again", infoT().startswith("1 เม็ด"), infoT())
    pg.keyboard.press("Escape"); pg.wait_for_timeout(150)
    check("Esc drops the selection (box hides), editor stays", box.is_hidden() and pg.locator(EDITOR).count() == 1)
    # wand: pick a colour A of frame 2 whose pull from frame 1 really changes it
    cnt = Counter(q[:3] for q in f1 if q[3]); A = None
    for col, _ in cnt.most_common():
        mask = [1 if q[3] and q[:3] == col else 0 for q in f1]
        exp, mp = pull(f1, F[0], mask)
        if mp: A = col; break
    check("test data: a colour of frame 2 that differs from frame 1 at its spots", A is not None)
    iA = next(i for i, q in enumerate(f1) if q[3] and q[:3] == A)
    tool("เลือกตามสี"); click(iA % W, iA // W)
    check("wand: every pixel of that colour selected", infoT().startswith(f"{cnt[A]} เม็ด"), (infoT(), cnt[A]))
    other = next(i for i, q in enumerate(f1) if q[3] and q[:3] != A)
    click(other % W, other // W, shift=True)
    nB = cnt[f1[other][:3]]
    check("wand + Shift adds a 2nd colour", infoT().startswith(f"{cnt[A] + nB} เม็ด"), infoT())
    click(iA % W, iA // W)
    check("wand without Shift starts again", infoT().startswith(f"{cnt[A]} เม็ด"), infoT())
    src.select_option("1"); pg.wait_for_timeout(80)
    check("source = this frame → this-frame button off", box.locator("button", has_text="ดึงสีเฉพาะเฟรมนี้").is_disabled())
    src.select_option("0"); pg.wait_for_timeout(80)
    check("source = frame 1 → button on", not box.locator("button", has_text="ดึงสีเฉพาะเฟรมนี้").is_disabled())
    pg.screenshot(path=f"{OUT}/s360_pull.png")
    box.locator("button", has_text="ดึงสีเฉพาะเฟรมนี้").click(); pg.wait_for_timeout(300)
    swA = lambda: pg.locator(f"{EDITOR} .pxed-pal:not(.pxed-mypal) .pxed-sw[title^='#{A[0]:02x}{A[1]:02x}{A[2]:02x}']").count()
    check("pull this frame: colour A gone from the picture rows", swA() == 0)
    pg.keyboard.press("Control+KeyZ"); pg.wait_for_timeout(200)
    check("undo brings colour A back", swA() == 1)
    check("selection kept after the pull + undo", box.is_visible())
    box.locator("button", has_text="ดึงสีทุกเฟรม").click(); pg.wait_for_timeout(500)
    pg.locator(f"{EDITOR} button", has_text="บันทึกและใช้เลย").click(); pg.wait_for_timeout(2000)
    r1 = [r for r in hub()["items"]["T-1"]["rounds"] if r["slot"] == "frames"][-1]
    check("save adds a new frames round, meta kept", r1["id"] != r0["id"] and r1["meta"].get("pad") == m["pad"] and r1["meta"].get("n") == 8)
    s1 = png(r1["file"]); maskA = [1 if q[3] and q[:3] == A else 0 for q in f1]; bad = []
    for i in range(8):
        got = list(s1.crop((i * fw, 0, (i + 1) * fw, fh)).get_flattened_data())
        exp = F[0] if i == 0 else pull(F[i], F[0], maskA)[0]
        if got != exp: bad.append(i + 1)
    check("every frame: only the selected spots changed, colours = A1 vote from frame 1 · frame 1 untouched", not bad, bad)
    # ★ still as the source, every frame, undo on another frame brings all back
    open_ed(r1["id"], 0)
    pg.keyboard.press("Control+KeyA"); pg.wait_for_timeout(150)
    check("Ctrl+A selection also offers ดึงสี, source ★", box.is_visible() and box.locator("select").input_value() == "star")
    grab = lambda: pg.evaluate("(()=>{const c=document.querySelector('.pxed-cv');return c.toDataURL()})()")
    pg.mouse.move(5, 5); g0 = grab()
    box.locator("button", has_text="ดึงสีทุกเฟรม").click(); pg.wait_for_timeout(600)
    t = pg.locator(".toast, #toast").last.text_content() if pg.locator(".toast, #toast").count() else ""
    check("pull from ★ every frame runs (toast)", "ดึงสีจากภาพ ★" in t or "ตรงกับภาพ ★" in t, t)
    pg.keyboard.press("Control+KeyZ"); pg.wait_for_timeout(200); pg.mouse.move(5, 5)
    check("undo after ★ pull = frame 1 as before", grab() == g0)
    check("no page errors", not errs, errs)
    b.close()
print(f"{sum(res)}/{len(res)} passed")
sys.exit(0 if all(res) else 1)
