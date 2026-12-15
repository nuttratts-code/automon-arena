"""Set 356d (owner A1 B1 C1 D1): frames step - "โคลนภาพ ★ เป็น 8 เฟรม" + "รีเฟรม 1 จากภาพ ★".
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_clone.py <outdir> <T>  (server on 127.0.0.1:5188)
Needs HL-3 with a ★ form-1 still (no ⇋) and HL-1 with frames round r3da772aa (PixelLab sheet, meta.pad)."""
import io, json, os, sys, urllib.request, urllib.parse
from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops, ImageOps
OUT, T = sys.argv[1], sys.argv[2]
BASE = "http://127.0.0.1:5188"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def png(f):
    return Image.open(io.BytesIO(urllib.request.urlopen(BASE + "/f/" + "/".join(urllib.parse.quote(x) for x in f.split("/"))).read())).convert("RGBA")
def same(a, b):
    return ImageChops.difference(a, b).getbbox() is None
def star_still(it):
    return [r for r in it["rounds"] if r["slot"] in ("still", "cut") and r.get("star") and (r.get("form") or 1) == 1 and not r["archived"]][-1]
def padded(s, fw, fh, l, t, mirror=False):
    e = Image.new("RGBA", (fw, fh)); e.paste(ImageOps.mirror(s) if mirror else s, (l, t)); return e
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1366, "height": 860})
    errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    hub = lambda: pg.evaluate("fetch('/api/hub').then(r=>r.json())")
    pg.goto(BASE + "/"); pg.wait_for_timeout(1000)
    pg.evaluate("hub.settings.showFrames=true; ui.tab='chars'; ui.step='frames'; ui.form=1; openItem('HL-3')"); pg.wait_for_timeout(800)
    n0 = len(hub()["items"]["HL-3"]["rounds"])
    btn = pg.locator(".clonebar button")
    check("clone button shows on the frames step", btn.count() == 1 and "8 เฟรม" in btn.text_content(), btn.count())
    btn.click(); pg.wait_for_timeout(2500)
    it = hub()["items"]["HL-3"]; r = it["rounds"][-1]; s = star_still(it)
    check("one new frames round", len(it["rounds"]) == n0 + 1 and r["slot"] == "frames" and r.get("form") == 1 and r.get("move") == "idle", r["slot"])
    check("clone is NOT starred (owner D1)", r["star"] is False)
    S = png(s["file"]); m = r.get("meta", {})
    check("meta = 8 frames, still + pad 12/12/12/2, 150 ms", m.get("n") == 8 and m.get("cols") == 8 and m.get("pad") == [12, 12, 12, 2] and m.get("fw") == S.width + 24 and m.get("fh") == S.height + 14 and m.get("ms") == 150, m)
    im = png(r["file"])
    check("all 8 frames = the ★ still at the pad offset", all(same(im.crop((i * m["fw"], 0, (i + 1) * m["fw"], m["fh"])), padded(S, m["fw"], m["fh"], 12, 12)) for i in range(8)))
    check("page selects the new round", pg.evaluate("ui.sel") == r["id"])
    pg.screenshot(path=f"{OUT}/clone_step.png")
    # ⇋ differs: the still is flipped after the clone → re-frame mirrors the still into the unflipped sheet
    pg.evaluate("(() => { const it = hub.items['HL-3']; usedPic(it, 1).flip = true; return save(); })()"); pg.wait_for_timeout(600)
    pg.evaluate(f"ui.sel='{r['id']}'; render()"); pg.wait_for_timeout(1200)
    rf = pg.locator(".tools button", has_text="รีเฟรม 1 จากภาพ ★")
    check("re-frame button enabled on a padded sheet", rf.count() == 1 and rf.is_enabled())
    rf.click(); pg.wait_for_timeout(2500)
    it = hub()["items"]["HL-3"]; r2 = it["rounds"][-1]; im2 = png(r2["file"])
    check("re-frame = new round, star follows the source (off)", r2["id"] != r["id"] and r2["slot"] == "frames" and r2["star"] is False and r2["meta"] == m)
    check("frame 1 = still mirrored (still ⇋ on, sheet off)", same(im2.crop((0, 0, m["fw"], m["fh"])), padded(S, m["fw"], m["fh"], 12, 12, True)))
    check("frames 2-8 untouched", same(im2.crop((m["fw"], 0, im2.width, im2.height)), im.crop((m["fw"], 0, im.width, im.height))))
    # starred PixelLab sheet: re-frame keeps the ★ on the new round
    old = [x for x in hub()["items"]["HL-1"]["rounds"] if x["id"] == "r3da772aa"][0]
    pg.evaluate(f"(async () => {{ hub = await api('/api/star?item=HL-1&round=r3da772aa&on=1', {{ method: 'POST' }}); openItem('HL-1'); ui.step='frames'; ui.sel='r3da772aa'; render(); }})()"); pg.wait_for_timeout(1500)
    pg.locator(".tools button", has_text="รีเฟรม 1 จากภาพ ★").click(); pg.wait_for_timeout(2500)
    it = hub()["items"]["HL-1"]; r3 = it["rounds"][-1]; S1 = png(star_still(it)["file"]); im3 = png(r3["file"]); io_ = png(old["file"]); m3 = old["meta"]
    check("starred source → new round starred, old one not", r3["star"] is True and not [x for x in it["rounds"] if x["id"] == "r3da772aa"][0]["star"])
    check("HL-1 frame 1 = ★ still, rest = old sheet", same(im3.crop((0, 0, m3["fw"], m3["fh"])), padded(S1, m3["fw"], m3["fh"], m3["pad"][0], m3["pad"][1], bool(star_still(it).get("flip")) != bool(old.get("flip"))))
          and same(im3.crop((m3["fw"], 0, im3.width, im3.height)), io_.crop((m3["fw"], 0, io_.width, io_.height))))
    # a sheet without pad (from a video) → button disabled
    nopad = pg.evaluate("(() => { for (const it of Object.values(hub.items)) for (const r of it.rounds) if (r.slot === 'frames' && r.meta && !r.meta.pad && !r.archived && isImage(r.file)) return [it.id, r.id, r.form || 1]; return null; })()")
    if nopad:
        pg.evaluate(f"ui.form={nopad[2]}; openItem('{nopad[0]}'); ui.step='frames'; ui.sel='{nopad[1]}'; render()"); pg.wait_for_timeout(1200)
        check("no pad → re-frame disabled", pg.locator(".tools button", has_text="รีเฟรม 1 จากภาพ ★").is_disabled(), nopad)
    check("files written only inside the test root", os.path.isfile(os.path.join(T, "art", "hub", "files", *r3["file"][4:].split("/"))))
    check("no page errors", not errs, errs[:2])
    b.close()
print(f"SUMMARY {sum(res)} / {len(res)}")
