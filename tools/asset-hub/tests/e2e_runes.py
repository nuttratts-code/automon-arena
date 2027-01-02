"""Set 420 (owner A1 B1 C1 D1 D2 D3): the rune objects tab: 53 cards, two drawings each, one pick, new drawing, names, note, filters, saved by itself.
Set 421 (owner A1 B1 C1 D1): grouped by tribe or by effect, one group alone, a rune moved to another tribe.
usage (test server, HUB_ROOT = test copy that has claude/preview-set418): python tests/e2e_runes.py <outdir> [base]. Starts by clearing the copy's own picks."""
import json, os, sys, urllib.error, urllib.request
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]; BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5188"; os.makedirs(OUT, exist_ok=True)
DIR = os.path.join(os.environ["HUB_ROOT"], "art", "hub", "runes") # no HUB_ROOT = stop: never the owner's real hub
for n in ("latest.json", "history.jsonl"):
    if os.path.exists(os.path.join(DIR, n)): os.remove(os.path.join(DIR, n))
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print("PASS" if ok else "FAIL", n, "" if ok else info)
get = lambda: {r["id"]: r for r in json.loads(urllib.request.urlopen(BASE + "/api/runes").read())["runes"]}
def post(body, origin=BASE):
    q = urllib.request.Request(BASE + "/api/runes", json.dumps(body).encode(), {"Content-Type": "application/json", **({"Origin": origin} if origin else {})})
    try: return urllib.request.urlopen(q).status
    except urllib.error.HTTPError as e: return e.code
def code(path):
    try: return urllib.request.urlopen(BASE + path).status
    except urllib.error.HTTPError as e: return e.code
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1600, "height": 1000}); errs = []; pg.set_default_timeout(5000)
    pg.on("pageerror", lambda e: errs.append(str(e))); pg.on("console", lambda m: errs.append(m.text) if m.type == "error" else None)
    start = get(); two = [r for r in start.values() if "pic" in r["sets"][1]]
    check("53 runes, every one has a first picture", len(start) == 53 and all("pic" in r["sets"][0] for r in start.values()), len(start))
    check("the two passed ones start picked, nothing else", [k for k, r in start.items() if r["v"]["star"]] == ["T1", "S2"])
    check("T3 has two drawings (set 418n)", "pic" in start["T3"]["sets"][1] and not start["T3"]["passed"], start["T3"])
    def open_tab():
        pg.goto(BASE); pg.wait_for_timeout(500); pg.locator("#tabs button[data-tab=runes]").click(); pg.wait_for_selector(".rune")
    open_tab(); card = lambda i: pg.locator(f".rune[data-id={i}]"); n = lambda v: int(pg.locator(f".runeshow button[data-v={v}] b").inner_text())
    check("a card per rune, a button per picture", pg.locator(".rune").count() == 53 and pg.locator("button.runepic").count() == 53 + len(two))
    check("counts", (n("all"), n("none"), n("star"), n("redo"), n("old")) == (53, 51, 2, 0, 53))
    pg.evaluate("document.querySelectorAll('.runetray img').forEach(i => i.loading = 'eager')"); pg.wait_for_timeout(600)
    bad = pg.evaluate("[...document.querySelectorAll('.runetray img')].filter(i => !i.naturalWidth || ![1, 5].includes(i.getBoundingClientRect().width / i.naturalWidth)).map(i => i.src)")
    check("every picture loads at exactly x5 or x1", not bad, bad[:3])
    spots = lambda: pg.evaluate("[...document.querySelectorAll('.rune[data-id=T4] button, .rune[data-id=T4] input, .rune[data-id=T4] textarea, .runeshow button')].map(e => { const r = e.getBoundingClientRect(); return [r.x, r.y + scrollY, r.width, r.height].map(Math.round) })")
    c = card("T4"); c.evaluate("(e) => e.scrollIntoView({ block: 'center' })"); home = spots() # the page is scrolled first: the filter row stays at the top edge
    c.locator(".runepic").nth(1).click(); pg.wait_for_timeout(250)
    check("pick the second set", get()["T4"]["v"]["star"] == 2 and c.locator(".runepic.on").count() == 1 and n("star") == 3)
    c.locator(".runepic").nth(0).click(); pg.wait_for_timeout(250); check("only one picture per rune", get()["T4"]["v"]["star"] == 1 and c.locator(".runepic.on").count() == 1)
    c.locator(".runeredo").click(); pg.wait_for_timeout(250); v = get()["T4"]["v"]; check("new drawing takes the pick away", v["redo"] and v["star"] == 0 and n("redo") == 1, v)
    c.locator(".runename").fill("ตู้กาชา"); c.locator("input").nth(1).fill("Gacha"); c.locator("textarea").fill("ใหญ่ไป"); pg.wait_for_timeout(1100)
    v = get()["T4"]["v"]; check("names and note save while typing stops", (v["name"], v["en"], v["note"]) == ("ตู้กาชา", "Gacha", "ใหญ่ไป"), v)
    check("the old name stays in sight", "เดิม มองหา" in c.locator(".runewas").inner_text() and n("old") == 52)
    check("controls never moved", spots() == home, [x for x in zip(home, spots()) if x[0] != x[1]][:3])
    card("X8").locator(".runename").fill("ตู้กาชา"); check("same name twice is told on both", "ซ้ำกับ X8" in c.locator(".runewas").inner_text() and "ซ้ำกับ T4" in card("X8").locator(".runewas").inner_text())
    card("X8").locator(".runename").fill(""); card("X8").locator(".runename").blur(); pg.wait_for_timeout(300)
    check("an emptied name goes back to the current one", card("X8").locator(".runename").input_value() == start["X8"]["name"] and get()["X8"]["v"]["name"] == "")
    c.locator(".runename").fill("ก" * 30); check("16 letters, as in the game", len(c.locator(".runename").input_value()) == 16); c.locator(".runename").fill("ตู้กาชา"); c.locator(".runename").blur(); pg.wait_for_timeout(400)
    card("X2").locator("textarea").fill("ปิดหน้าทันที"); pg.reload(); pg.wait_for_timeout(500); check("typed text survives a reload right away", get()["X2"]["v"]["note"] == "ปิดหน้าทันที")
    open_tab(); c = card("T4"); check("shown again after a reload", c.locator(".runename").input_value() == "ตู้กาชา" and c.locator("textarea").input_value() == "ใหญ่ไป" and c.locator(".runeredo.on").count() == 1)
    pg.locator(".runeshow button[data-v=redo]").click(); check("filter: new drawing", pg.locator(".rune:visible").count() == 1)
    c.locator(".runepic").nth(0).click(); pg.wait_for_timeout(250); check("a card stays after its answer changes", c.is_visible()); pg.locator(".runeshow button[data-v=all]").click()
    r = get()["T4"]["v"]["rev"]; ok = {"star": 1, "redo": False, "name": "", "en": "", "note": ""}
    check("old rev refused", post({"id": "T4", "rev": r - 1, "v": ok}) == 409)
    for name, body in {"unknown rune": {"id": "ZZ", "rev": 0, "v": ok}, "no such picture": {"id": "D1", "rev": 0, "v": {**ok, "star": 2}}, "both answers": {"id": "D1", "rev": 0, "v": {**ok, "redo": True}},
                       "markup in a name": {"id": "D1", "rev": 0, "v": {**ok, "name": "<b>"}}, "name too long": {"id": "D1", "rev": 0, "v": {**ok, "name": "ก" * 17}}}.items(): check("server refuses: " + name, post(body) == 400)
    check("server refuses another site", post({"id": "D1", "rev": 0, "v": ok}, "http://evil.test") == 403 and post({"id": "D1", "rev": 0, "v": ok}, None) == 403)
    check("picture paths are closed", [code(x) for x in ("/rune/1/..%2Fcards.json", "/rune/3/T4.png", "/rune/2/T1.png", "/rune/1/Z9.png")] == [400] * 4)
    check("every change is kept", len(open(os.path.join(DIR, "history.jsonl"), encoding="utf-8").readlines()) >= 6)
    r = get()["D2"]["v"]["rev"]; check("a pasted tab is saved as a space", post({"id": "D2", "rev": r, "v": {**ok, "star": 0, "note": "a\tb"}}) == 200 and get()["D2"]["v"]["note"] == "a b")
    f = os.path.join(DIR, "latest.json"); keep = open(f, "rb").read(); open(f, "wb").write(b'{"runes": {"T4"')
    check("a damaged file is refused, never written over", post({"id": "D3", "rev": 0, "v": ok}) == 500 and open(f, "rb").read() == b'{"runes": {"T4"'); open(f, "wb").write(keep)
    open_tab(); pg.evaluate("{ const f = window.fetch; window.fetch = async (...a) => { const r = await f(...a); if (a[1]?.method === 'POST') await new Promise((ok) => setTimeout(ok, 1500)); return r; }; } 0")
    card("D4").locator("textarea").fill("หนึ่ง"); pg.wait_for_timeout(1000); card("D4").locator("textarea").fill("หนึ่งสอง"); pg.reload(); pg.wait_for_timeout(500)
    check("closing the page while a save runs keeps the last text", get()["D4"]["v"]["note"] == "หนึ่งสอง", get()["D4"]["v"])
    open_tab(); pg.evaluate("{ const f = window.fetch; window.fetch = async (...a) => { if (a[1]?.method === 'POST') await new Promise((ok) => setTimeout(ok, 600)); return f(...a); }; } 0")
    card("D5").locator(".runename").fill("ชื่อใหม่"); card("D5").locator(".runename").blur(); pg.evaluate("render()"); pg.wait_for_timeout(1500)
    check("a redraw waits for the save that runs", card("D5").locator(".runename").input_value() == "ชื่อใหม่")
    # set 421 (owner A1 B1 C1 D1): groups by tribe or by effect, one group alone, a rune moved by the owner
    pg.evaluate("location.reload()"); pg.wait_for_timeout(600); open_tab(); TR = {"steel": 10, "fire": 3, "storm": 3, "wind": 4, "spirit": 7, "demon": 8, "mid": 18}
    chip = lambda g: pg.locator(f".runeby .chips button[data-g='{g}']"); view = lambda v: pg.locator(f".runeview button[data-view={v}]")
    ids = lambda: pg.evaluate("[...document.querySelectorAll('.rune')].filter((e) => e.offsetParent).map((e) => e.dataset.id)")
    heads = lambda: pg.evaluate("[...document.querySelectorAll('main section')].filter((s) => s.offsetParent && s.querySelector('.rune')).map((s) => [s.querySelector('h3').textContent, s.querySelectorAll('.rune:not([hidden])').length])")
    TH = ["เหล็กกล้า", "เพลิงเผา", "สายฟ้า", "วายุ", "ภูติ", "อสูร", "กลาง"]
    check("opens by tribe, 53 cards in 7 groups", heads() == [[t, n_] for t, n_ in zip(TH, TR.values())], heads())
    now = get(); own = {"F1": "steel", "D1": "steel", "F2": "fire", "D2": "fire", "F3": "storm", "D3": "storm", "C1": "wind", "D4": "wind", "C6": "spirit", "D5": "spirit", "F6": "demon", "D6": "demon", "T8": "mid"}
    check("the runes that name a tribe are under that tribe", all(now[k]["tribe"] == t for k, t in own.items()))
    rar = pg.evaluate("[...document.querySelectorAll('main section')].filter((s) => s.querySelector('.rune')).map((s) => [...s.querySelectorAll('.rune')].map((e) => e.dataset.id))")
    check("in a tribe: common, rare, legend", all([now[i]["rarity"] for i in g] == sorted((now[i]["rarity"] for i in g), key=["common", "rare", "legend"].index) for g in rar))
    bar = lambda: pg.evaluate("[...document.querySelectorAll('.runeshow button, .runeview button')].map((e) => { const r = e.getBoundingClientRect(); return [r.x, r.y, r.width].map(Math.round).join(); })"); b0 = bar()
    chip("demon").click(); check("one tribe alone, its number is right", len(ids()) == 8 == int(chip("demon").locator("b").inner_text()) and len(heads()) == 1 and n("all") == 8, ids())
    pg.locator(".runeshow button[data-v=none]").click(); check("tribe and filter work together", len(ids()) == n("none") == int(chip("demon").locator("b").inner_text())); pg.locator(".runeshow button[data-v=all]").click()
    card("S7").locator("textarea").fill("พิมพ์ค้าง"); card("S7").locator("select").select_option("wind"); pg.wait_for_timeout(900); g = get()["S7"]["v"]
    check("a moved rune is saved, the text typed just before too", g["tribe"] == "wind" and g["note"] == "พิมพ์ค้าง", g)
    check("it leaves the tribe shown, both numbers follow", "S7" not in ids() and chip("demon").locator("b").inner_text() == "7" and chip("wind").locator("b").inner_text() == "5")
    chip("wind").click(); check("and is found in its new tribe", "S7" in ids() and card("S7").locator("textarea").input_value() == "พิมพ์ค้าง"); chip("").click()
    pg.evaluate("document.querySelector('.rune[data-id=X1]').scrollIntoView()"); y = pg.evaluate("scrollY"); card("X1").locator("select").select_option("fire"); pg.wait_for_timeout(400)
    check("the page stays where it is after a move", abs(pg.evaluate("scrollY") - y) < 2, (y, pg.evaluate("scrollY")))
    card("X1").locator("select").select_option("demon"); pg.wait_for_timeout(500); check("moved back = no move of its own is kept", get()["X1"]["v"]["tribe"] == "")
    check("the move is told", "ย้าย" in pg.locator("#saveFlash").inner_text() and "อสูร" in pg.locator("#saveFlash").inner_text(), pg.locator("#saveFlash").inner_text())
    pg.evaluate("scrollTo(0, 0)"); view("eff").click(); check("by effect as before", [x[0] for x in heads()][:2] == ["เงินและร้าน", "โจมตี"] and sum(x[1] for x in heads()) == 53 and len(heads()) == 9, heads())
    pg.evaluate("scrollTo(0, 5000)"); pg.wait_for_timeout(150); b1 = bar(); view("tribe").click(); pg.evaluate("scrollTo(0, 5000)"); chip("fire").click(); pg.wait_for_timeout(150)
    top = pg.evaluate("[document.querySelector('.runebar').getBoundingClientRect().bottom, document.querySelector('.rune[data-id=U5]').getBoundingClientRect().top]")
    check("from far down a group opens at its first card, the buttons stay under the pointer", 0 <= top[1] - top[0] < 80 and bar() == b1, (top, b1, bar())); view("eff").click(); pg.evaluate("scrollTo(0, 0)")
    pg.locator(".runeshow button[data-v=redo]").click(); e = pg.locator("main > p.dim").last; check("nothing to show is said right under the buttons", e.is_visible() == (len(ids()) == 0) and (not e.is_visible() or e.bounding_box()["y"] < 420), len(ids())); pg.locator(".runeshow button[data-v=all]").click()
    check("the buttons above never moved", bar() == b0, (b0, bar())); pg.screenshot(path=f"{OUT}/runes-eff.png")
    card("S7").locator("select").select_option("demon"); pg.wait_for_timeout(500); check("a move in this view changes only the tribe", get()["S7"]["v"]["tribe"] == "" and heads()[1] == ["โจมตี", 12])
    view("tribe").click(); r = get()["S7"]["v"]["rev"]
    check("an older page that sends no tribe keeps it", post({"id": "S8", "rev": 0, "v": {**ok, "star": 0, "tribe": "steel"}}) == 200 and post({"id": "S8", "rev": 1, "v": {**ok, "star": 0, "note": "เก่า"}}) == 200 and get()["S8"]["v"]["tribe"] == "steel")
    check("server refuses an unknown group", [post({"id": "S7", "rev": r, "v": {**ok, "star": 0, "tribe": t}}) for t in ("toString", "water", 3, ["steel"], None)] == [400] * 5)
    pg.route("**/api/runes", lambda rt: (lambda j: ([x.pop("tribe") for x in j["runes"]], rt.fulfill(json=j)))(rt.fetch().json())); open_tab()
    check("with a server from before set 421 the tab works by effect", len(heads()) == 9 and pg.locator(".runeview, .runemove").count() == 0); pg.unroute("**/api/runes"); open_tab()
    check("no page errors", not errs, errs[:3])
    for w in (1600, 1100, 390):
        pg.set_viewport_size({"width": w, "height": 900}); pg.wait_for_timeout(200); pg.screenshot(path=f"{OUT}/runes-{w}.png"); check(f"no sideways scroll at {w}", pg.evaluate("document.documentElement.scrollWidth <= innerWidth"))
        for y in (600, 6000): # just past the heading, and far down
            pg.evaluate(f"scrollTo(0, {y})"); pg.wait_for_timeout(150)
            check(f"filters in sight at the top edge at {w}, scrolled {y}", pg.evaluate("[...document.querySelectorAll('.runeshow button')].every((e, i) => { const r = e.getBoundingClientRect(), t = document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2); return (i || r.y < 12) && t && e.contains(t); })"))
        pg.evaluate("scrollTo(0, 0)")
    b.close()
print("SUMMARY", sum(res), "/", len(res))
