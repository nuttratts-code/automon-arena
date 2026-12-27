"""Set 411zh (owner A4 B1 C3 D2): the effects tab — list, two grounds, stop / slow / step / slider / loop, pictures side by side, keys.
usage (test server, HUB_ROOT = test copy that has art/hub/files/_vfx): python tests/e2e_vfx.py <outdir> [base]"""
import json, os, sys, urllib.request
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]; BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5188"; os.makedirs(OUT, exist_ok=True)
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print("PASS" if ok else "FAIL", n, "" if ok else info)
get = lambda u: json.loads(urllib.request.urlopen(BASE + u).read())
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1600, "height": 900}); errs = []; pg.set_default_timeout(5000)
    pg.on("pageerror", lambda e: errs.append(str(e))); pg.on("console", lambda m: errs.append(m.text) if m.type == "error" else None)
    rev = get("/api/hub")["rev"]; items = get("/api/vfx")["items"]
    pg.goto(BASE); pg.wait_for_timeout(1000); pg.locator("#tabs button[data-tab=vfx]").click()
    def ready(): # the page's CSP forbids wait_for_function (eval)
        for _ in range(400):
            if pg.evaluate("!!vfx.set && !vfx.note"): return
            pg.wait_for_timeout(25)
        raise SystemExit("FAIL pictures did not load: " + pg.evaluate("vfx.note"))
    ready(); st = lambda: pg.evaluate("({pos:vfxFrame(),on:vfx.on,n:vfxTake().n,hit:vfxTake().hit,id:vfx.id,bg:vfx.bg})")
    pic = lambda: pg.evaluate("vfx.ui.canvas.toDataURL().length + ':' + vfx.ui.canvas.toDataURL().slice(5000,5200)")
    check("every recorded effect has a button", len(items) >= 21 and pg.locator(".vfxnames button").count() == len(items), len(items))
    a = st(); pg.wait_for_timeout(400); c = st(); check("plays by itself", a["on"] and c["pos"] != a["pos"], (a, c))
    place = lambda: pg.evaluate("[...document.querySelectorAll('.vfxctl button, .vfxtop button, .vfxbar input')].map(e=>{const r=e.getBoundingClientRect();return [r.x,r.y,r.width].map(Math.round).join()}).join('|')")
    home = place()
    pg.locator(".vfxplay").click(); a = st(); pg.wait_for_timeout(300); check("stop holds the picture", not a["on"] and st()["pos"] == a["pos"]); check("button says เล่น", pg.locator(".vfxplay").inner_text() == "เล่น")
    pg.get_by_label("ไป 1 ภาพ").click(); check("one picture on", st()["pos"] == (a["pos"] + 1) % a["n"]); pg.get_by_label("ถอย 1 ภาพ").click(); check("one picture back", st()["pos"] == a["pos"])
    pg.keyboard.press("ArrowRight"); check("arrow key = one picture", st()["pos"] == (a["pos"] + 1) % a["n"])
    pg.keyboard.press("Space"); check("space plays, also with a button in focus", st()["on"]); pg.keyboard.press("Space"); check("space stops", not st()["on"])
    pg.evaluate("(()=>{const r=vfx.ui.bar;r.value=vfxTake().hit;r.dispatchEvent(new Event('input'))})()"); check("slider jumps to the hit", st()["pos"] == a["hit"] and "จังหวะที่โดน" in pg.locator(".vfxtime").inner_text(), pg.locator(".vfxtime").inner_text())
    off = pg.evaluate("(()=>{const r=vfx.ui.bar.getBoundingClientRect(),m=vfx.ui.mark.getBoundingClientRect(),t=vfxTake();return Math.abs(m.x+1-(r.x+8+(r.width-16)*t.hit/(t.n-1)))})()"); check("mark sits at the hit", off < 1.5, off)
    was = pic(); pg.locator(".vfxseg button[data-v=arena]").click(); ready(); check("other ground: same moment, other picture", st()["pos"] == a["hit"] and st()["bg"] == "arena" and pic() != was)
    def speed(v): # pictures per second of real time
        pg.locator(f".vfxseg button[data-v='{v}']").click(); return pg.evaluate("new Promise(ok=>{vfx.pos=0;vfx.on=true;const t=performance.now();setTimeout(()=>ok(vfx.pos/(performance.now()-t)*1000),800)})")
    for v, want in ((1, 60), (0.5, 30), (0.25, 15), (0.1, 6)):
        g = speed(v); check(f"speed {v}", abs(g - want) < want * 0.15 + 0.5, g)
    pg.locator(".vfxseg button[data-v='1']").click()
    pg.get_by_role("switch", name="เล่นวน").click(); pg.keyboard.press("Home"); pg.wait_for_timeout(int(a["n"] / 60 * 1000) + 700); s = st(); check("no loop: ends on the last picture", not s["on"] and s["pos"] == s["n"] - 1, s)
    pg.locator(".vfxplay").click(); pg.wait_for_timeout(150); check("play again starts from the front", st()["on"] and st()["pos"] < 40, st())
    pg.get_by_role("switch", name="เล่นวน").click(); check("controls never moved", place() == home, (home, place()))
    pg.locator(".vfxseg button[data-v=sheet]").click(); n = pg.locator(".vfxstill").count(); check("pictures side by side", 10 <= n <= 12 and not pg.locator(".vfxstage").is_visible(), n); pg.screenshot(path=OUT + "/sheet_1600.png")
    want = int(pg.locator(".vfxstill").nth(4).get_attribute("data-i")); pg.locator(".vfxstill").nth(4).click(); check("a still opens the player on that picture", st()["pos"] == want and not st()["on"] and pg.locator(".vfxstage").is_visible())
    bad = []
    for bg in ("plain", "arena"):
        pg.locator(f".vfxseg button[data-v={bg}]").click()
        for e in items:
            pg.locator(f".vfxnames button[data-id={e['id']}]").click(); ready()
            if not st()["on"] or st()["id"] != e["id"]: bad.append((bg, e["id"]))
    check("every effect loads and plays on both grounds", not bad, bad)
    # quick clicks through the list: only the last one stays
    for e in items[:6]: pg.locator(f".vfxnames button[data-id={e['id']}]").click()
    ready(); check("quick clicks end on the last effect", st()["id"] == items[5]["id"] and pg.evaluate("vfx.set.length===vfxTake().n && vfx.set.every(Boolean)"))
    pg.locator("#tabs button[data-tab=chars]").click(); pg.wait_for_timeout(300); x = pg.evaluate("vfx.pos"); pg.keyboard.press("Space"); pg.wait_for_timeout(300); check("rests while another tab is open", pg.evaluate("vfx.pos") == x)
    pg.locator("#tabs button[data-tab=vfx]").click(); pg.wait_for_timeout(500); check("comes back to the same effect and plays", st()["id"] == items[5]["id"] and pg.evaluate("vfx.pos") != x)
    for w, hh in ((1600, 900), (1100, 760), (390, 800)):
        pg.set_viewport_size({"width": w, "height": hh})
        for i, name in (("fire3", "strike"), ("buff_atk", "small")):
            pg.locator(f".vfxnames button[data-id={i}]").click(); ready(); pg.evaluate("vfx.on=false;vfx.pos=vfxTake().hit+12;vfxPaint()"); pg.wait_for_timeout(200); pg.screenshot(path=f"{OUT}/{name}_{w}.png", full_page=w < 700)
        check(f"no sideways scroll at {w}", pg.evaluate("document.documentElement.scrollWidth<=innerWidth"), pg.evaluate("document.documentElement.scrollWidth"))
    # one picture missing: the message stays, a press on the name loads again
    seen = len(errs); pg.route("**/_vfx/fire2/arena_010.webp", lambda r: r.fulfill(status=404)); pg.locator(".vfxnames button[data-id=fire2]").click(); pg.wait_for_timeout(1500)
    check("missing picture: the message stays", "โหลดภาพไม่ครบ" in pg.locator(".vfxtime").inner_text(), pg.locator(".vfxtime").inner_text()); 
    pg.locator(".vfxseg button[data-v=sheet]").click(); pg.locator(".vfxnames button[data-id=fire2]").click(); pg.wait_for_timeout(1500); check("missing picture: the stills view says so too", "โหลดภาพไม่ครบ" in pg.locator(".vfxsheet").inner_text(), pg.locator(".vfxsheet").inner_text()); pg.locator(".vfxseg button[data-v=play]").click(); pg.unroute("**/_vfx/fire2/arena_010.webp"); del errs[seen:]
    pg.locator(".vfxnames button[data-id=fire2]").click(); ready(); check("pressed again: loads", st()["on"] and st()["id"] == "fire2")
    check("hub data untouched", get("/api/hub")["rev"] == rev); check("no page errors", not errs, errs[:3])
    b.close()
print(f"SUMMARY {sum(res)}/{len(res)}"); sys.exit(0 if all(res) else 1)
