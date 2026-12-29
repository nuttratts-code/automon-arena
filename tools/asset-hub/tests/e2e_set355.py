"""Set 355 (owner A1 B1 C1): idle frames hidden everywhere (switch "แสดงเฟรม" = hub.settings.showFrames brings them back,
the Godot export drops per-frame shadows while off) + team tab picture picker (tribe tabs, search, click = into the picked slot).
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_set355.py <outdir>  (server on 127.0.0.1:5188)
Needs 48 team creatures (6 tribes x 8) and at least one creature with a ★ frames round (live data)."""
import json
import os
import sys
import urllib.request
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]
BASE = "http://127.0.0.1:5188"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def post(path):
    return json.loads(urllib.request.urlopen(urllib.request.Request(BASE + path, method="POST")).read())
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1600, "height": 1000}); errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.goto(BASE + "/"); pg.evaluate("localStorage.removeItem('hubShowOld')"); pg.reload(); pg.wait_for_timeout(1200)
    # make sure the test copy starts with frames hidden (the owner's default)
    pg.evaluate("delete hub.settings.showFrames; applyFrames(); save(); render()"); pg.wait_for_timeout(500)
    fid = pg.evaluate("Object.values(hub.items).find((it)=>it.kind==='character'&&!it.boss&&pick(it,'frames',1,'idle'))?.id || ''")
    check("test data has a creature with ★ frames", fid != "", fid)
    sw = pg.locator("#framesBtn")
    check("frames switch off by default", sw.get_attribute("aria-checked") == "false")
    check("status filter has no frame steps", pg.locator("#main select option[value='f-frames']").count() == 0)
    check("flow bar has 6 steps", pg.locator(".flowbar").first.locator("i").count() == 6)
    pg.evaluate(f"ui.tab='chars'; ui.step='frames'; openItem('{fid}')"); pg.wait_for_timeout(1000)
    steps = pg.locator(".pipe button b").all_text_contents()
    check("no เฟรม step", "เฟรม" not in steps and pg.evaluate("ui.step") != "frames", steps)
    pg.evaluate("ui.step='shadow'; render()"); pg.wait_for_timeout(1500)
    check("shadow tab works on the still (no frame strip)", pg.locator(".fstrip-wrap, .frame-strip").count() == 0 and pg.evaluate(f"shadowSource(hub.items['{fid}'],1).slot") in ("still", "cut"))
    pg.screenshot(path=f"{OUT}/s355_shadow.png")
    # export B1: no per-frame shadows while off
    post("/api/export")  # writes inside HUB_ROOT (the test copy) only
    ex = json.load(open(os.environ["HUB_ROOT"] + "/godot/data/unit_shadows.json", encoding="utf-8"))
    check("export: no per-frame shadows while frames hidden", not any("frames" in u for u in list(ex["units"].values()) + list(ex["units_f3"].values())))
    # team tab picker (reload first: the export above may bump hub.rev on the server, a stale page save would be refused)
    pg.reload(); pg.wait_for_timeout(1200)
    pg.evaluate("ui.sizeView = 'field'"); pg.locator("#tabs button", has_text="ปรับขนาด").click(); pg.wait_for_timeout(2500)
    check("no play/pause button while frames hidden", pg.locator(".teamplay").count() == 0)
    check("no select menu in the panel", pg.locator(".insp select").count() == 0)
    check("6 tribe rows", pg.locator(".tpick-row").count() == 6, pg.locator(".tpick-row").count())
    n = pg.locator(".tpick-tile").count()
    check("48 tiles", n == 48, n)
    check("every tile has a picture", pg.locator(".tpick-tile .tpick-img").count() == n)
    pg.screenshot(path=f"{OUT}/s355_team_full.png", full_page=True)
    pg.locator(".fslot").nth(0).click(); pg.wait_for_timeout(300)
    k = pg.evaluate("ui.teamSel")
    check("title names the picked slot", f"ช่อง {k + 1}" in pg.locator(".tpick-title").text_content())
    pg.locator(".tpick-tabs button[data-t='demon']").click(); pg.wait_for_timeout(300)
    check("tribe tab = 1 row of 8", pg.locator(".tpick-row").count() == 1 and pg.locator(".tpick-tile").count() == 8)
    pg.locator(".tpick-q").fill("WN-7"); pg.wait_for_timeout(300)
    check("search WN-7 = 1 tile", pg.locator(".tpick-tile").count() == 1)
    pg.locator(".tpick-tile").first.click(); pg.wait_for_timeout(1500)
    ids = pg.evaluate("teamCfg().ids")
    check("click puts WN-7 in the picked slot", ids[k] == "WN-7", ids)
    check("tile marked as picked + slot badge", pg.locator(".tpick-tile.on").count() == 1 and f"ช่อง" in pg.locator(".tpick-tile.on .tpick-in").text_content())
    check("panel name follows", "WN-7" in pg.locator(".insp-name").text_content())
    pg.wait_for_timeout(900)
    saved = json.loads(urllib.request.urlopen(BASE + "/api/hub").read())["settings"]["team"]["ids"]
    check("saved to hub.json", saved[k] == "WN-7", saved)
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(800)
    check("Ctrl+Z puts the old creature back", pg.evaluate("teamCfg().ids")[k] == ids[k] or pg.evaluate("teamCfg().ids")[k] != "WN-7")
    pg.locator(".tpick-q").fill("ไม่มีตัวนี้แน่"); pg.wait_for_timeout(300)
    check("no match message", pg.locator(".tpick-grid", has_text="ไม่พบตัวที่ค้นหา").count() == 1)
    pg.locator(".tpick-q").fill(""); pg.locator(".tpick-tabs button[data-t='all']").click(); pg.wait_for_timeout(300)
    pg.locator(".tpick-head button", has_text="เอาออกจากช่องนี้").click(); pg.wait_for_timeout(800)
    check("clear button empties the slot", pg.evaluate("teamCfg().ids")[k] == "")
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(500)
    # switch on: frames come back
    sw.click(); pg.wait_for_timeout(1500)
    check("switch on", sw.get_attribute("aria-checked") == "true" and pg.evaluate("hub.settings.showFrames") is True)
    check("play button back on the team tab", pg.locator(".teamplay").count() == 1)
    pg.evaluate(f"ui.tab='chars'; openItem('{fid}')"); pg.wait_for_timeout(1000)
    check("เฟรม step back", "เฟรม" in pg.locator(".pipe button b").all_text_contents())
    check("flow bar 8 steps", pg.locator(".flowbar").first.locator("i").count() == 8)
    sw.click(); pg.wait_for_timeout(1200)
    check("switch off again", pg.evaluate("hub.settings.showFrames") is None and "เฟรม" not in pg.locator(".pipe button b").all_text_contents())
    for w in (1100, 390):
        pg.set_viewport_size({"width": w, "height": 900}); pg.evaluate("ui.sizeView = 'field'"); pg.locator("#tabs button", has_text="ปรับขนาด").click(); pg.wait_for_timeout(1500)
        pg.screenshot(path=f"{OUT}/s355_team_{w}.png", full_page=True)
        sx = pg.evaluate("document.documentElement.scrollWidth <= innerWidth + 1")
        check(f"{w}: no sideways scroll", sx)
    check("no page errors", not errs, errs[:3])
    b.close()
print(f"SUMMARY {sum(res)} / {len(res)}")
