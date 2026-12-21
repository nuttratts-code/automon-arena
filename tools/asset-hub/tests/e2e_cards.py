"""Set 342 (owner A1 B1 C1 E1): shop card tab "การ์ดร้านค้า" — every creature drawn in its own shop card, picture placed by
drag / wheel / slider / arrows, Ctrl+Z, reset, form 1 and 3 apart (card / card3), export card / card_f3, server refuses bad values.
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_cards.py <outdir>  (server on 127.0.0.1:5188;
copy the real hub.json over the test copy first). Auto-fit numbers below = Godot PicBox.pic_rect measured in the real shop
(godot/tools/card3d_test/card_place_shot.gd, set 342) for HL-2 — they change only if the owner stars another HL-2 picture."""
import json
import sys
import urllib.request
from playwright.sync_api import sync_playwright

OUT = sys.argv[1]
BASE = "http://127.0.0.1:5188"
res = []


def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))


def near(a, b, eps=0.02):
    return a is not None and len(a) == len(b) and all(abs(x - y) <= eps for x, y in zip(a, b))


with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1600, "height": 1000})
    errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.goto(BASE + "/"); pg.wait_for_timeout(1200)
    for id_ in ("HL-1", "HL-2", "PL-1"):  # start clean (the test copy may carry an earlier run)
        pg.evaluate(f"delete hub.items['{id_}'].card; delete hub.items['{id_}'].card3")
    pg.evaluate("save()"); pg.wait_for_timeout(500)
    tab = pg.locator("#tabs button", has_text="การ์ดร้านค้า")
    check("tab button visible", tab.is_visible())
    tab.click(); pg.wait_for_timeout(2500)
    nchar = pg.evaluate("Object.values(hub.items).filter(it=>it.kind==='character'&&!it.boss).length")
    check("one card per creature in the grid", pg.locator(".card-tile").count() == nchar, (pg.locator(".card-tile").count(), nchar))
    cv = pg.locator(".card-cv")
    check("editor canvas = card view at 6 px per unit (666 x 588)", pg.evaluate("[document.querySelector('.card-cv').width, document.querySelector('.card-cv').height]") == [666, 588])
    pg.screenshot(path=f"{OUT}/cards_1600.png")
    # auto fit = Godot PicBox (HL-2: Pic box at 4.96, 5.975; Godot rect 13, 0, 66, 66 in box units)
    pg.locator(".card-tile", has_text="HL-2").click(); pg.wait_for_timeout(800)
    r = pg.evaluate("cardSprite(usedPic(hub.items['HL-2'],1)).then(s=>cardPicRect(s.width,s.height,{x:0,y:0,k:1}))")
    check("untouched card = the game's auto fit (HL-2)", near(r, [13 + 4.96, 5.975, 66, 66]), r)
    check("title shows the picked creature", "HL-2" in pg.locator(".card-title").text_content())
    check("untouched creature has no card data", pg.evaluate("hub.items['HL-2'].card === undefined"))
    # drag (real mouse) moves; numbers follow
    box = cv.bounding_box()
    cx, cy = box["x"] + box["width"] / 2, box["y"] + box["height"] / 2
    pg.mouse.move(cx, cy); pg.mouse.down(); pg.mouse.move(cx + 30, cy - 18, steps=6); pg.mouse.up(); pg.wait_for_timeout(300)
    c = pg.evaluate("hub.items['HL-2'].card")
    unit = box["width"] / 111
    check("drag moves the picture (card units, 0.25 steps)", c and abs(c["x"] - 30 / unit) < 0.3 and abs(c["y"] + 18 / unit) < 0.3 and c["k"] == 1, c)
    check("x / y boxes show the values", pg.locator(".card-field input[aria-label='เลื่อนซ้ายขวา']").input_value() == str(c["x"]))
    # wheel = size around the feet
    pg.mouse.move(cx, cy); pg.mouse.wheel(0, -100); pg.wait_for_timeout(600)
    k1 = pg.evaluate("hub.items['HL-2'].card.k")
    check("wheel up makes it bigger", abs(k1 - 1.03) < 0.005, k1)
    x0 = pg.evaluate("hub.items['HL-2'].card.x")
    cv.focus(); pg.keyboard.press("ArrowRight"); pg.keyboard.press("Shift+ArrowLeft"); pg.wait_for_timeout(200)
    check("arrows: 1 unit, Shift 5", abs(pg.evaluate("hub.items['HL-2'].card.x") - (x0 + 1 - 5)) < 0.001, pg.evaluate("hub.items['HL-2'].card.x"))
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(200)
    check("Ctrl+Z undoes the last step", abs(pg.evaluate("hub.items['HL-2'].card.x") - (x0 + 1)) < 0.001)
    pg.keyboard.press("Control+y"); pg.wait_for_timeout(200)
    check("Ctrl+Y redoes it", abs(pg.evaluate("hub.items['HL-2'].card.x") - (x0 - 4)) < 0.001)
    # slider
    sl = pg.locator(".card-field input[type=range]")
    sl.fill("1.5"); sl.dispatch_event("change"); pg.wait_for_timeout(200)
    check("size slider sets k", abs(pg.evaluate("hub.items['HL-2'].card.k") - 1.5) < 0.001)
    pg.locator(".card-field input[aria-label='ขนาดภาพ (เท่าของขนาดพอดีเดิม)']").fill("9"); pg.locator(".card-field input[aria-label='ขนาดภาพ (เท่าของขนาดพอดีเดิม)']").dispatch_event("change"); pg.wait_for_timeout(200)
    check("size is clamped to 3", pg.evaluate("hub.items['HL-2'].card.k") == 3)
    check("placed card gets the mark in the grid", pg.locator(".card-tile", has_text="HL-2").locator(".card-mark").is_visible())
    pg.screenshot(path=f"{OUT}/cards_placed.png")
    # reset
    pg.locator("button", has_text="รีเซ็ตเป็นพอดีอัตโนมัติ").click(); pg.wait_for_timeout(200)
    check("reset = back to the auto fit (data removed)", pg.evaluate("hub.items['HL-2'].card === undefined"))
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(200)
    check("Ctrl+Z brings the placement back", pg.evaluate("hub.items['HL-2'].card && hub.items['HL-2'].card.k") == 3)
    # form 3 kept apart (owner B1)
    pg.locator(".seg button", has_text="ร่าง 3").click(); pg.wait_for_timeout(1500)
    pg.locator(".card-tile", has_text="HL-2").click(); pg.wait_for_timeout(500)
    pg.locator(".card-cv").focus(); pg.keyboard.press("ArrowUp"); pg.wait_for_timeout(200)
    c3 = pg.evaluate("[hub.items['HL-2'].card3, hub.items['HL-2'].card.k]")
    check("ร่าง 3 writes card3 only", c3[0] == {"x": 0, "y": -1, "k": 1} and c3[1] == 3, c3)
    check("ร่าง 3 title says so", "ร่าง 3" in pg.locator(".card-title").text_content())
    pg.screenshot(path=f"{OUT}/cards_form3.png")
    # saved to the server + export
    pg.wait_for_timeout(1200)
    srv = pg.evaluate("fetch('/api/hub').then(r=>r.json()).then(h=>[h.items['HL-2'].card, h.items['HL-2'].card3])")
    check("saved to hub.json", srv[0] and srv[0]["k"] == 3 and srv[1] == {"x": 0, "y": -1, "k": 1}, srv)
    ex = pg.evaluate("api('/api/export',{method:'POST'})")
    check("export ran", ex.get("file") == "godot/data/unit_shadows.json", ex)
    # bad values refused (HARD RULE 7)
    bad = pg.evaluate("""(async()=>{const h=await (await fetch('/api/hub')).json(); h.items['HL-2'].card={x:0,y:0,k:9};
      const r=await fetch('/api/hub',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(h)}); return r.status})()""")
    check("server refuses card k 9", bad == 400, bad)
    bad2 = pg.evaluate("""(async()=>{const h=await (await fetch('/api/hub')).json(); h.items['HL-2'].card={x:'a',y:0,k:1};
      const r=await fetch('/api/hub',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(h)}); return r.status})()""")
    check("server refuses a text x", bad2 == 400, bad2)
    check("card pieces served, bad names refused", pg.evaluate("Promise.all([fetch('/card/card_mask.png').then(r=>r.status), fetch('/card/..%2Fserver.mjs').then(r=>r.status)])") == [200, 400])
    check("no page errors (1600)", not errs, errs[:3])
    # phone width: one column, nothing wider than the screen
    pp = b.new_page(viewport={"width": 390, "height": 844})
    perr = []
    pp.on("pageerror", lambda e: perr.append(str(e)))
    pp.goto(BASE + "/"); pp.wait_for_timeout(1000)
    pp.locator("#tabs button", has_text="การ์ดร้านค้า").click(); pp.wait_for_timeout(2000)
    sw = pp.evaluate("[document.documentElement.scrollWidth, innerWidth]")
    check("390 px: no sideways scroll", sw[0] <= sw[1] + 1, sw)
    check("390 px: editor fits the width", pp.evaluate("document.querySelector('.card-cv').getBoundingClientRect().width") <= 390)
    pp.screenshot(path=f"{OUT}/cards_390.png", full_page=False)
    check("no page errors (390)", not perr, perr[:3])
    b.close()

# export file of the test copy (HUB_ROOT/godot/data/unit_shadows.json) — read through the server's export result path
try:
    import os
    root = os.environ.get("HUB_ROOT")
    if root:
        d = json.load(open(os.path.join(root, "godot", "data", "unit_shadows.json"), encoding="utf-8"))
        check("export: card[HL-2] k 3", d.get("card", {}).get("HL-2", {}).get("k") == 3, d.get("card", {}).get("HL-2"))
        check("export: card_f3[HL-2] = {0, -1, 1}", d.get("card_f3", {}).get("HL-2") == {"x": 0, "y": -1, "k": 1}, d.get("card_f3", {}).get("HL-2"))
        h0 = json.load(open(os.path.join(root, "art", "hub", "hub.json"), encoding="utf-8"))  # set 368: any creature the owner never touched, not a fixed id
        un = [k for k, it in h0["items"].items() if it.get("kind") == "character" and not it.get("boss") and not it.get("card")]
        check("export: untouched creatures absent", un and all(k not in d.get("card", {}) for k in un), un[:3])
except Exception as e:  # noqa: BLE001
    check("export file readable", False, e)
print(f"SUMMARY {sum(res)} / {len(res)}")
