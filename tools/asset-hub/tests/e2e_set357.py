"""Set 357 (owner A1 B1 C1 D1 + 357 B1 C1 D1 E1): pixel editor colour spotlight + replace colour.
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_set357.py <outdir>  (server on 127.0.0.1:5188)
Needs WN-1 with a frames round (8 frames) and a ★ still."""
import io, sys, urllib.request, urllib.parse
from playwright.sync_api import sync_playwright
from PIL import Image
OUT = sys.argv[1]
BASE = "http://127.0.0.1:5188"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def png(f):
    return Image.open(io.BytesIO(urllib.request.urlopen(BASE + "/f/" + "/".join(urllib.parse.quote(x) for x in f.split("/"))).read())).convert("RGBA")
def hx(s):
    return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))
def count(im, c):
    return sum(1 for p in im.get_flattened_data() if p[3] and p[:3] == c)
YEL = "(()=>{const c=document.querySelector('.pxed-ov'),d=c.getContext('2d').getImageData(0,0,c.width,c.height).data;let n=0;for(let i=0;i<d.length;i+=4)if(d[i]===0&&d[i+1]===0&&d[i+2]===0&&d[i+3]===255)n++;return n})()"
PINK = "(()=>{const c=document.querySelector('.pxed-cv'),d=c.getContext('2d').getImageData(0,0,c.width,c.height).data;let n=0;for(let i=0;i<d.length;i+=4)if(d[i]===255&&d[i+1]===45&&d[i+2]===149)n++;return n})()"
EDITOR = "dialog.pxed-dlg[open]"
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1600, "height": 900})
    errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.on("dialog", lambda d: d.accept())
    hub = lambda: pg.evaluate("fetch('/api/hub').then(r=>r.json())")
    pg.goto(BASE + "/"); pg.wait_for_timeout(1000)
    r0 = [r for r in hub()["items"]["WN-1"]["rounds"] if r["slot"] == "frames" and r.get("meta", {}).get("n") == 8][-1]
    pg.evaluate(f"hub.settings.showFrames=true; ui.tab='chars'; ui.step='frames'; openItem('WN-1'); ui.sel='{r0['id']}'; render()"); pg.wait_for_timeout(1200)
    pg.evaluate(f"(()=>{{const it=hub.items['WN-1']; pixelEditor(it, it.rounds.find(r=>r.id==='{r0['id']}'), {{frame:0}})}})()"); pg.wait_for_timeout(1500)
    sw = pg.locator(f"{EDITOR} .pxed-pal:not(.pxed-mypal) .pxed-sw")
    box = pg.locator(f"{EDITOR} .pxed-rep")
    check("editor opens with no spotlight (first colour chosen, no blink)", sw.count() >= 3 and pg.locator(f"{EDITOR} .pxed-sw.spot").count() == 0 and box.is_hidden() and pg.evaluate(YEL) == 0, sw.count())
    A = sw.nth(1).get_attribute("title")[:7]; B = sw.nth(2).get_attribute("title")[:7]
    sw.nth(1).click(); pg.wait_for_timeout(150)
    check("click a swatch = spotlight on + replace bar", pg.locator(f"{EDITOR} .pxed-sw.spot").count() == 1 and box.is_visible(), A)
    check("click still sets the draw colour", pg.locator(f"{EDITOR} .pxed-cur + .small").first.text_content() == A)
    one = box.locator("button", has_text="แทนที่เฉพาะเฟรมนี้"); allb = box.locator("button", has_text="แทนที่ทุกเฟรม")
    check("frames: 2 replace buttons, disabled while new = old", one.count() == 1 and allb.count() == 1 and one.is_disabled() and allb.is_disabled())
    yel = []
    for _ in range(4): yel.append(pg.evaluate(YEL)); pg.wait_for_timeout(230)
    check("357c: spotlight = steady black frames on the marks canvas (no blink)", min(yel) > 0 and len(set(yel)) == 1, yel)
    check("357b A1: picture keeps its real colours (no pink)", pg.evaluate(PINK) == 0)
    grp = pg.evaluate(f"[...document.querySelectorAll('{EDITOR} .pxed-pal:not(.pxed-mypal) .pxed-grp')].map(g=>[g.querySelector('.pxed-grpl').textContent,[...g.querySelectorAll('.pxed-sw')].map(b=>b.title.slice(1,7))])")
    lum = lambda x: 0.299 * int(x[0:2], 16) + 0.587 * int(x[2:4], 16) + 0.114 * int(x[4:6], 16)
    check("357b B1 C1 D1: colour rows by group, dark → light, ≤ 40", len(grp) >= 1 and all(all(lum(a) <= lum(b) for a, b in zip(cs, cs[1:])) for _, cs in grp) and sum(len(cs) for _, cs in grp) <= 40, [(n, len(cs)) for n, cs in grp])
    sheet = png(r0["file"]); m = r0["meta"]
    frames = [sheet.crop((i * m["fw"], 0, (i + 1) * m["fw"], m["fh"])) for i in range(8)]
    nA = [count(f, hx(A)) for f in frames]
    info = box.locator(".pxed-repinfo").text_content()
    check("bar counts the pixels of this frame", f"{nA[0]} เม็ด" in info, (info, nA[0]))
    sw.nth(2).click(button="right"); pg.wait_for_timeout(150)
    check("right click (spotlight on) = new colour, spotlight stays", pg.locator(f"{EDITOR} .pxed-cur + .small").first.text_content() == B and pg.locator(f"{EDITOR} .pxed-sw.spot").get_attribute("title")[:7] == A and not one.is_disabled())
    pg.screenshot(path=f"{OUT}/s357_spot.png")
    one.click(); pg.wait_for_timeout(300)
    info = box.locator(".pxed-repinfo").text_content()
    check("replace this frame: 0 left, spotlight kept", box.is_visible() and "0 เม็ด" in info, info)
    pg.keyboard.press("Control+KeyZ"); pg.wait_for_timeout(200)
    check("undo brings the colour back", f"{nA[0]} เม็ด" in box.locator(".pxed-repinfo").text_content())
    allb.click(); pg.wait_for_timeout(400)
    check("replace every frame: spotlight off", box.is_hidden() and pg.locator(f"{EDITOR} .pxed-sw.spot").count() == 0)
    k = next(i for i in range(1, 8) if nA[i]) if any(nA[1:]) else None
    check("colour also in another frame (test data)", k is not None, nA)
    pg.keyboard.press("Control+KeyZ"); pg.wait_for_timeout(200)
    pg.locator(f"{EDITOR} .pxed-frs button").nth(k).click(); pg.wait_for_timeout(300)
    swk = pg.locator(f"{EDITOR} .pxed-pal:not(.pxed-mypal) .pxed-sw[title^='{A}']")
    check(f"one undo brings frame {k + 1} back too", swk.count() == 1)
    if swk.count(): swk.click(); pg.wait_for_timeout(150)
    check(f"frame {k + 1} count after undo", f"{nA[k]} เม็ด" in box.locator(".pxed-repinfo").text_content(), box.locator(".pxed-repinfo").text_content())
    pg.keyboard.press("Escape"); pg.wait_for_timeout(200)
    check("Esc closes the spotlight, not the editor", box.is_hidden() and pg.locator(EDITOR).count() == 1)
    pg.keyboard.press("Control+KeyY"); pg.wait_for_timeout(200)
    check(f"redo on frame {k + 1} redoes every frame", pg.locator(f"{EDITOR} .pxed-pal:not(.pxed-mypal) .pxed-sw[title^='{A}']").count() == 0)
    pg.locator(f"{EDITOR} button", has_text="บันทึกและใช้เลย").click(); pg.wait_for_timeout(2000)
    r1 = [r for r in hub()["items"]["WN-1"]["rounds"] if r["slot"] == "frames"][-1]
    check("save adds a new frames round", r1["id"] != r0["id"])
    s1 = png(r1["file"]); okf = True
    for i in range(8):
        f1 = s1.crop((i * m["fw"], 0, (i + 1) * m["fw"], m["fh"]))
        exp = [((*hx(B), q[3]) if q[3] and q[:3] == hx(A) else q) for q in frames[i].get_flattened_data()]
        if list(f1.get_flattened_data()) != exp: okf = False; print("  frame", i + 1, "differs")
    check("saved sheet = every frame with old colour -> new, nothing else changed", okf)
    # still picture: one button, Esc order
    st = [r for r in hub()["items"]["WN-1"]["rounds"] if r["slot"] in ("still", "cut") and r.get("star") and not r.get("archived")][-1]
    pg.evaluate(f"(()=>{{const it=hub.items['WN-1']; pixelEditor(it, it.rounds.find(r=>r.id==='{st['id']}'))}})()"); pg.wait_for_timeout(1500)
    sw = pg.locator(f"{EDITOR} .pxed-pal:not(.pxed-mypal) .pxed-sw"); sw.nth(0).click(); pg.wait_for_timeout(150)
    vis = box.locator("button:visible", has_text="แทนที่")
    check("still: one replace button only", vis.count() == 1 and vis.text_content() == "แทนที่", vis.count())
    pg.locator(f"{EDITOR} .pxed-pal:not(.pxed-mypal) .pxed-sw").nth(0).click(); pg.wait_for_timeout(150)
    check("click the same swatch again = spotlight off", box.is_hidden())
    pg.screenshot(path=f"{OUT}/s357_still.png")
    check("no page errors", not errs, errs)
    b.close()
print(f"{sum(res)}/{len(res)} passed")
sys.exit(0 if all(res) else 1)
