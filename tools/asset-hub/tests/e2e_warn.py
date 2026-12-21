"""Set 399 (owner A1 B1 C1): the two hub warnings - cut work not baked yet when บันทึกและใช้เลย is pressed, ★ frames older than the picture in use.
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_warn.py <outdir> [base]
Makes its own creature T-1 (fixture_frames.py) - no owner picture is read or changed."""
import io, sys, urllib.parse, urllib.request
from PIL import Image, ImageChops
from playwright.sync_api import sync_playwright
import fixture_frames
OUT = sys.argv[1]; BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5188"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def png(f):
    return Image.open(io.BytesIO(urllib.request.urlopen(BASE + "/f/" + "/".join(urllib.parse.quote(x) for x in f.split("/"))).read())).convert("RGBA")
same = lambda a, b: a.size == b.size and ImageChops.difference(a, b).getbbox(alpha_only=False) is None
fixture_frames.make(BASE)
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1600, "height": 900})
    errs = []; pg.on("pageerror", lambda e: errs.append(str(e))); pg.on("dialog", lambda d: d.accept())
    def rounds(slot=None):
        rs = pg.evaluate("fetch('/api/hub').then(r=>r.json())")["items"]["T-1"]["rounds"]
        return [r for r in rs if slot is None or r["slot"] == slot]
    star = lambda slot: [r for r in rounds(slot) if r["star"]][-1]
    def step(s, extra=""):
        pg.evaluate(f"ui.tab='chars'; ui.step='{s}'; ui.form=1; openItem('T-1'); ui.step='{s}'; {extra} render()"); pg.wait_for_timeout(500)
    bar = pg.locator(".job.skipfr"); ask = pg.locator("dialog.ask")
    def edit(slot="still"):  # open the pixel editor on the picture in use
        pg.evaluate(f"pixelEditor(hub.items['T-1'], pick(hub.items['T-1'], '{slot}', 1))"); pg.wait_for_timeout(700)
    def dot(k=0):  # one pencil pixel in the empty top-left corner
        cv = pg.locator(".pxed-cv"); bx = cv.bounding_box(); z = bx["width"] / cv.evaluate("e => e.width") * pg.evaluate("parseInt(document.querySelector('.pxed b').textContent.slice(1))")
        pg.mouse.click(bx["x"] + (1.5 + k) * z, bx["y"] + 1.5 * z); pg.wait_for_timeout(200)
    cut = pg.locator(".pxed-cutb"); saveb = pg.locator(".pxed-head button", has_text="บันทึกและใช้เลย")
    def part():  # cut work = a second part
        pg.locator("dialog.pxed-dlg button", has_text="+ ชิ้นใหม่").click(); pg.wait_for_timeout(200)
    pg.goto(BASE + "/"); pg.wait_for_timeout(1000)
    pg.evaluate("hub.settings.showFrames = true; save()"); pg.wait_for_timeout(400)

    # --- no warning while the ★ frames are the newer ones
    for s in ("still", "frames", "shadow"):
        step(s); check(f"no bar on {s} while the frames are newer", bar.count() == 0)
    # feet + shadow + size set on the ★ sheet
    fr0 = star("frames"); m = fr0["meta"]
    pg.evaluate(f"(()=>{{const it=hub.items['T-1']; it.shadow={{feet:[0.5,0.9],oval:{{on:false,dx:0,dy:0,w:1,h:0.4,a:1}},cast:{{len:1,str:0.5,ox:0,oy:0,blur:0.3,k:null}},size:[{m['fw']},{m['fh']}],round:'{fr0['id']}',frames:{{'2':{{feet:[0.4,0.8],cast:{{len:1,str:0.5}}}}}}}}; it.scale={{k:4,size:[{m['fw']},{m['fh']}],round:'{fr0['id']}'}}; return save()}})()"); pg.wait_for_timeout(300)

    # --- ① plain drawing: no question, as before
    edit(); dot(); saveb.click(); pg.wait_for_timeout(1200)
    check("drawing only: no question, saved ★", ask.count() == 0 and len(rounds("still")) == 2 and star("still")["id"] == rounds("still")[-1]["id"], len(rounds("still")))

    # --- ② the still is newer now
    for s in ("still", "frames", "shadow"):
        step(s); check(f"bar on {s} when the still is newer", bar.count() == 1)
    step("still"); pg.screenshot(path=f"{OUT}/bar_1600.png")
    y0 = pg.locator(".seg button", has_text="ร่าง 3").first.bounding_box()
    pg.locator(".seg button", has_text="ร่าง 3").first.click(); pg.wait_for_timeout(300)
    y1 = pg.locator(".seg button", has_text="ร่าง 3").first.bounding_box()
    check("form 3 has no bar + the ร่าง switch stays put", bar.count() == 0 and abs(y1["y"] - y0["y"]) <= 1, [bar.count(), y0, y1])
    pg.evaluate("ui.item = null; ui.tab = 'chars'; ui.boardForm = 1; render()"); pg.wait_for_timeout(600)
    tile = pg.locator(".tile[title^='T-1 ']")
    check("board tile badge", tile.count() == 1 and tile.locator(".badge.skipfr").count() == 1, tile.count())
    check("only T-1 has the badge", pg.locator(".badge.skipfr").count() == pg.evaluate("Object.values(hub.items).filter(it => skippedFrames(it, 1) || skippedFrames(it, 3)).length"))
    if tile.count(): tile.scroll_into_view_if_needed()
    pg.screenshot(path=f"{OUT}/board_1600.png")
    pg.evaluate("hub.settings.showFrames = false; render()"); check("frames hidden = no badge", pg.locator(".badge.skipfr").count() == 0); pg.evaluate("hub.settings.showFrames = true; render()")
    for w in (1100, 390):
        pg.set_viewport_size({"width": w, "height": 900}); step("still"); pg.screenshot(path=f"{OUT}/bar_{w}.png")
        bb = bar.bounding_box(); btn = bar.locator("button").bounding_box()
        check(f"bar fits at {w}", bb["x"] >= 0 and bb["x"] + bb["width"] <= w and btn["x"] + btn["width"] <= bb["x"] + bb["width"] + 1, bb)
    pg.set_viewport_size({"width": 1600, "height": 900})

    # --- ② button, shadow still on the old ★ sheet: same picture, feet + per-frame shadows kept
    step("frames"); bar.locator("button").click(); pg.wait_for_timeout(1500)
    fr1 = star("frames"); it = pg.evaluate("hub.items['T-1']")
    check("button = new ★ round, same pixels + meta", fr1["id"] != fr0["id"] and same(png(fr1["file"]), png(fr0["file"])) and fr1["meta"] == fr0["meta"], fr1["note"])
    check("bar gone, shadow tab uses the frames", bar.count() == 0 and pg.evaluate("shadowSource(hub.items['T-1'],1).id") == fr1["id"])
    check("same sheet: feet + per-frame shadow kept", it["shadow"]["feet"] == [0.5, 0.9] and "2" in it["shadow"].get("frames", {}) and it["shadow"]["round"] == fr1["id"], it["shadow"])
    # feet set on the still move by the padding
    st = star("still")
    pg.evaluate(f"(()=>{{const it=hub.items['T-1']; it.shadow.feet=[0.5,1]; it.shadow.size=[48,48]; it.shadow.round='{st['id']}'; delete it.shadow.frames; it.scale={{k:4,size:[48,48],round:'{st['id']}'}}; return save()}})()"); pg.wait_for_timeout(300)
    edit(); dot(1); saveb.click(); pg.wait_for_timeout(1200); step("shadow"); bar.locator("button").click(); pg.wait_for_timeout(1500)
    it = pg.evaluate("fetch('/api/hub').then(r=>r.json())")["items"]["T-1"]; L, Tp = m["pad"][0], m["pad"][1]
    want = [round((24 + L) / m["fw"], 4), round((48 + Tp) / m["fh"], 4)]
    check("feet set on the still move by meta.pad (saved)", it["shadow"]["feet"] == want and it["shadow"]["size"] == [m["fw"], m["fh"]] and it["scale"] == {"k": 4, "size": [m["fw"], m["fh"]], "round": it["shadow"]["round"]}, [it["shadow"]["feet"], want])

    # --- ① cut work not baked: three answers
    edit(); dot(2); cut.click(); pg.wait_for_timeout(400); part(); n = len(rounds())
    saveb.click(); pg.wait_for_timeout(400); pg.screenshot(path=f"{OUT}/ask_1600.png")
    check("question with 3 buttons", ask.count() == 1 and ask.locator("button").all_text_contents() == ["บันทึกทั้งภาพและเฟรม", "บันทึกเฉพาะภาพ", "ยกเลิก"])
    ask.locator("button", has_text="ยกเลิก").click(); pg.wait_for_timeout(300)
    check("ยกเลิก = nothing saved, editor open, still in cut mode", len(rounds()) == n and pg.locator("dialog.pxed-dlg[open]").count() == 1 and cut.get_attribute("aria-pressed") == "true" and saveb.is_enabled())
    saveb.click(); pg.wait_for_timeout(300); pg.keyboard.press("Escape"); pg.wait_for_timeout(300)
    check("Esc = ยกเลิก, editor stays", ask.count() == 0 and len(rounds()) == n and pg.locator("dialog.pxed-dlg[open]").count() == 1)
    cut.click(); pg.wait_for_timeout(300); saveb.click(); pg.wait_for_timeout(300)
    check("asks on the paint page too (after ← กลับไปวาด)", ask.count() == 1)
    pg.set_viewport_size({"width": 390, "height": 800}); pg.wait_for_timeout(200); pg.screenshot(path=f"{OUT}/ask_390.png"); bb = ask.bounding_box()
    check("question fits at 390", bb["x"] >= 0 and bb["x"] + bb["width"] <= 390, bb); pg.set_viewport_size({"width": 1600, "height": 900})
    nf = len(rounds("frames")); ns = len(rounds("still"))
    ask.locator("button", has_text="บันทึกทั้งภาพและเฟรม").click(); pg.wait_for_timeout(2500)
    s2, f2 = star("still"), rounds("frames")[-1]
    check("both saved: ★ still + frames (no ★), one round each", len(rounds("still")) == ns + 1 and len(rounds("frames")) == nf + 1 and not f2["star"], [ns, nf])
    check("frames are the newer round", f2["t"] > s2["t"], [s2["t"], f2["t"]])
    a, sh = png(s2["file"]), png(f2["file"]); pd = f2["meta"]["pad"]
    check("frame 1 = the saved picture (drawn pixel too)", same(sh.crop((pd[0], pd[1], pd[0] + a.width, pd[1] + a.height)), a))
    check("hub shows the new frames round", pg.evaluate("ui.step") == "frames" and pg.evaluate("ui.sel") == f2["id"] and pg.locator("dialog[open]").count() == 0)

    # --- "บันทึกเฉพาะภาพ" + already baked = no question
    edit(); dot(3); cut.click(); pg.wait_for_timeout(400); part(); saveb.click(); pg.wait_for_timeout(300); nf = len(rounds("frames")); old = s2["id"]
    ask.locator("button", has_text="บันทึกเฉพาะภาพ").click(); pg.wait_for_timeout(1500)
    check("บันทึกเฉพาะภาพ = still only", len(rounds("frames")) == nf and star("still")["id"] != old)
    check("the cut work stays with the old picture", pg.evaluate(f"JSON.parse(localStorage.getItem('pxedCut:T-1:{old}:s')).parts.length") == 2)
    edit(); cut.click(); pg.wait_for_timeout(400); part(); pg.locator(".pxed-bake").click(); pg.wait_for_timeout(2000)
    check("บันทึกเป็นเฟรม still works by itself", len(rounds("frames")) == nf + 1)
    edit(); cut.click(); pg.wait_for_timeout(400); cut.click(); pg.wait_for_timeout(300); ns = len(rounds("still"))
    pg.evaluate("document.querySelector('.pxed-cv').scrollIntoView()"); dot(4); saveb.click(); pg.wait_for_timeout(1500)
    check("baked cut work = no question", ask.count() == 0 and len(rounds("still")) == ns + 1)

    # --- frames sheet, whole-sheet cut
    pg.evaluate("(async()=>{const it=hub.items['T-1'], r=pick(it,'frames',1,'idle'); await pixelEditor(it, r, {frame: 0})})()"); pg.wait_for_timeout(900); dot(5); cut.click(); pg.wait_for_timeout(600); part(); cut.click(); pg.wait_for_timeout(300); nf = len(rounds("frames"))
    saveb.click(); pg.wait_for_timeout(300); check("frames sheet: asks", ask.count() == 1)
    ask.locator("button", has_text="บันทึกทั้งภาพและเฟรม").click(); pg.wait_for_timeout(3000); fs = rounds("frames")
    check("frames sheet: edited sheet ★ + cut sheet", len(fs) == nf + 2 and fs[-2]["star"] and not fs[-1]["star"] and "ทั้งชุด" in fs[-1]["note"], fs[-1]["note"])
    check("no page errors", not errs, errs)
    b.close()
print(f"SUMMARY {sum(res)} / {len(res)}")
sys.exit(0 if all(res) else 1)
