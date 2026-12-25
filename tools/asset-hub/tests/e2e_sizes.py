"""Set 393 (owner A1 B2 C1 D1) + set 395 (A3 B1 C1 D1, move creatures and rows): the size page — every creature x form, size only, shadow + feet from the shadow tab, export of both forms.
usage (test server on 5188, HUB_ROOT = test copy): python tests/e2e_sizes.py <outdir>"""
import json, os, sys, urllib.request
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]; BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5188"; os.makedirs(OUT, exist_ok=True)
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print("PASS" if ok else "FAIL", n, "" if ok else info)
hub = lambda: json.loads(urllib.request.urlopen(BASE + "/api/hub").read())
CTL = "[aria-label='เพิ่มขนาด {0}']"
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width": 1600, "height": 950}); errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.goto(BASE); pg.wait_for_timeout(1200); pg.locator("#tabs button[data-tab=team]").click(); pg.wait_for_timeout(4500)
    n = len([1 for i in hub()["items"].values() if i["kind"] == "character" and not i.get("boss")])
    check("one cell per creature and form", pg.locator(".szcell").count() == n * 2, pg.locator(".szcell").count())
    HOME = pg.evaluate("szRows().map(r=>r.id)")
    check("6 tribes, both forms each, tribe order", len(HOME) == 12 and pg.evaluate("[...document.querySelectorAll('.szstrip')].map(s=>s.dataset.row)") == HOME)
    check("no boss, nothing but size to edit", pg.locator(".szwall input:not(.szn)").count() == 0 and pg.locator(".szwall .szname b", has_text="B1").count() == 0)
    # set 407p: the guide line, on every row, over the creatures, its lower edge 140 px above the ground line (plain floor = both lines have one known colour)
    LINE = """()=>[...document.querySelectorAll('.szcv')].map(c=>{const d=c.getContext('2d').getImageData(0,0,c.width,c.height).data,W=c.width,n=(y,r,g,b)=>{let k=0;for(let x=0;x<W;x++){const i=(y*W+x)*4;if(Math.abs(d[i]-r)<3&&Math.abs(d[i+1]-g)<3&&Math.abs(d[i+2]-b)<3)k++}return k/W};
      const pink=[],gr=[];for(let y=0;y<c.height;y++){if(n(y,255,79,216)===1)pink.push(y);gr.push(n(y,171,171,165))}const top=Math.max(...gr);return [pink.length,gr.findIndex(v=>v>top*.8)-pink[pink.length-1]-1]})"""
    def guide(name, lw):
        was = pg.evaluate("(()=>{const w=teamCfg().showBg;teamCfg().showBg=false;render();return w})()"); pg.wait_for_timeout(3000); g = pg.evaluate(LINE)
        check(f"{name}: guide line 140 px over the ground on all rows, in front of the creatures", len(g) == 12 and all(x == [lw, 140] for x in g), g)
        pg.evaluate("(w)=>{teamCfg().showBg=w;render()}", was); pg.wait_for_timeout(3000)
    guide("big view", 3)
    # cells sit under their creature: column centre = picture column centre
    off = pg.evaluate("(()=>{const r=document.querySelector('.szrow'),c=r.querySelector('canvas').getBoundingClientRect();return Math.max(...[...r.querySelectorAll('.szctl')].map((x,i)=>{const q=x.getBoundingClientRect();return Math.abs(q.left+q.width/2-(c.left+c.width*(i+.5)/8))}))})()")
    check("buttons centred under the creature", off < 2, off)
    ink = "(i)=>{const c=document.querySelectorAll('.szcv')[i],d=c.getContext('2d').getImageData(0,0,c.width,c.height).data;let a=0;for(let k=0;k<d.length;k+=40)a=(a*31+d[k])%1000000007;return a}"
    for f, sk, idx in ((1, "scale", 0), (3, "scale3", 1)):
        lab = f"HL-5 {hub()['items']['HL-5'].get('name') or ''} ร่าง {f}"; plus = pg.locator(CTL.format(lab))
        k0 = hub()["items"]["HL-5"][sk]["k"]; sh0 = json.dumps([hub()["items"]["HL-5"].get("shadow"), hub()["items"]["HL-5"].get("shadow3")]); i0 = pg.evaluate(ink, idx); y0 = plus.bounding_box()
        plus.click(); plus.click(); pg.wait_for_timeout(1200); it = hub()["items"]["HL-5"]
        check(f"form {f}: + twice = +0.2, saved on its own form", abs(it[sk]["k"] - k0 - 0.2) < 1e-6, it[sk])
        check(f"form {f}: picture redrawn", pg.evaluate(ink, idx) != i0)
        check(f"form {f}: button did not move", plus.bounding_box() == y0, (y0, plus.bounding_box()))
        check(f"form {f}: shadow values untouched", json.dumps([it.get("shadow"), it.get("shadow3")]) == sh0)
        pg.keyboard.press("Control+z"); pg.wait_for_timeout(1200)
        check(f"form {f}: Ctrl+Z = one step back for the run of presses", abs(hub()["items"]["HL-5"][sk]["k"] - k0) < 1e-6, hub()["items"]["HL-5"][sk])
    pg.locator("button", has_text="ทำซ้ำ").click(); pg.wait_for_timeout(900); pg.locator("button", has_text="ย้อนกลับ").click(); pg.wait_for_timeout(900)
    inp = pg.locator(f"[aria-label='ขนาด {lab}']"); inp.fill("3.45"); inp.press("Enter"); pg.wait_for_timeout(1000)
    check("typed size saved", hub()["items"]["HL-5"]["scale3"]["k"] == 3.45, hub()["items"]["HL-5"]["scale3"])
    inp.fill("abc"); inp.press("Enter"); pg.wait_for_timeout(500)
    check("bad text refused", inp.input_value() == "3.45" and hub()["items"]["HL-5"]["scale3"]["k"] == 3.45, inp.input_value())
    # feet + shadow = the shadow tab's: same picture, same numbers (in the shown view)
    r = pg.evaluate("""async()=>{const bad=[];for(const it of Object.values(hub.items)){if(it.kind!=='character'||it.boss)continue;for(const f of [1,3]){const s=await szSprite(it,f);if(!s)continue;const src=shadowSource(it,f);if(src.id!==s.r.id)bad.push(it.id+f+' picture');const d=it[fk('shadow',f)],v=szShadow(it,f,s);if(!v.other&&!(d.frames&&d.frames[0])&&(Math.abs((s.mir?1-d.feet[0]:d.feet[0])-v.feet[0])>1e-6||d.feet[1]!==v.feet[1]||d.cast.len!==v.cast.len))bad.push(it.id+f+' values')}}return bad}""")
    check("feet, length and picture = shadow tab, all forms", r == [], r)
    # a shadow saved on another picture shows a button to the shadow tab
    good = hub()["items"]["HL-5"]["shadow"]
    pg.evaluate("(()=>{const s=hub.items['HL-5'].shadow;s.size=[9,9];s.round='x';render()})()"); pg.wait_for_timeout(3500)
    w = pg.locator(".szwarn:visible"); check("wrong-picture shadow is flagged", w.count() >= 1, w.count())
    pg.screenshot(path=f"{OUT}/sizes_warn.png"); pg.locator(".szwarn[title*='HL-5']:visible").first.click(); pg.wait_for_timeout(900)
    check("flag opens that creature's shadow step", pg.evaluate("[ui.item,ui.step,ui.tab].join()") == "HL-5,shadow,chars", pg.evaluate("[ui.item,ui.step,ui.tab].join()"))
    # set 395: creatures and whole rows move; view only
    pg.evaluate("(s)=>{hub.items['HL-5'].shadow=s;saveSoon()}", good); pg.wait_for_timeout(1200) # the wrong shadow above was this test's own
    pg.locator("#tabs button[data-tab=team]").click(); pg.wait_for_timeout(3500)
    rows = lambda: pg.evaluate("[...document.querySelectorAll('.szstrip')].map(s=>s.dataset.row)")
    cells = lambda r: pg.evaluate("(r)=>[...document.querySelectorAll('.szstrip')][r].querySelectorAll('.szname').length===8&&[...[...document.querySelectorAll('.szstrip')][r].querySelectorAll('.szname')].map(x=>x.getAttribute('aria-label').replace(/^ย้าย (\\S+).*ร่าง /,'$1/'))", r)
    saved = lambda: hub()["settings"].get("sizeRows")
    def at(r, j, dy=0.6): # point on a creature of row r, place j (scrolled into view)
        pg.locator(".szstrip").nth(r).scroll_into_view_if_needed(); q = pg.locator(".szcv").nth(r).bounding_box(); return q["x"] + (j + .5) * q["width"] / 8, q["y"] + q["height"] * dy
    def drag(a, b, shot=None):
        pg.mouse.move(*a); pg.mouse.down(); pg.mouse.move(a[0] + 12, a[1] + 8); pg.mouse.move(*b, steps=8); pg.wait_for_timeout(120)
        if shot: pg.screenshot(path=f"{OUT}/{shot}.png")
        pg.mouse.up(); pg.wait_for_timeout(1000)
    before = {k: {x: v.get(x) for x in ("tribe", "scale", "scale3", "shadow", "shadow3")} for k, v in hub()["items"].items()}
    r0, r1 = cells(0), cells(1); check("tribe order: nothing saved, reset off", saved() is None and pg.locator("button", has_text="คืนลำดับเดิม").is_disabled())
    i0 = pg.evaluate(ink, 0); pg.evaluate("window.scrollTo(0,0)"); drag(at(0, 2), at(1, 5), "move_creature")
    n0, n1 = cells(0), cells(1)
    check("drag a creature onto one in another row = the two swap, the rest stay", n0 == r0[:2] + [r1[5]] + r0[3:] and n1 == r1[:5] + [r0[2]] + r1[6:], (n0, n1))
    check("only that form moved, row picture redrawn, order saved", r0[2].replace("/1", "/3") in n1 and pg.evaluate(ink, 0) != i0 and saved() and saved()[0]["c"] == n0, saved())
    check("a moved one says its form", pg.locator(".szname.away i").all_inner_texts() == ["ร่าง 3", "ร่าง 1"], pg.locator(".szname.away i").all_inner_texts())
    k = r0[2].split("/")[0]; k0 = hub()["items"][k]["scale"]["k"]; k3 = hub()["items"][k]["scale3"]["k"]; pg.locator(f".szstrip >> nth=1 >> [aria-label^='เพิ่มขนาด {k} '][aria-label$='ร่าง 1']").click(); pg.wait_for_timeout(1000); it = hub()["items"][k]
    check("size pressed after a move goes to the right form", abs(it["scale"]["k"] - k0 - .1) < 1e-6 and it["scale3"]["k"] == k3, it["scale"])
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(900); check("Ctrl+Z takes the size back first", hub()["items"][k]["scale"]["k"] == k0 and cells(0) == n0)
    pg.reload(); pg.wait_for_timeout(1500); pg.locator("#tabs button[data-tab=team]").click(); pg.wait_for_timeout(3500); check("order kept after a reload", cells(0) == n0 and cells(1) == n1)
    a = at(0, 1); pg.mouse.move(*a); pg.mouse.down(); pg.mouse.move(a[0] + 300, a[1] + 20, steps=5); pg.wait_for_timeout(100); g = pg.locator(".szghost").count(); pg.keyboard.press("Escape"); pg.mouse.up(); pg.wait_for_timeout(300)
    check("Esc cancels a drag", g == 1 and pg.locator(".szghost").count() == 0 and cells(0) == n0)
    a = at(0, 1); drag(a, (a[0], 30)); check("a drop outside the rows does nothing", cells(0) == n0)
    # far row: hold at the bottom edge, the page scrolls along
    pg.evaluate("window.scrollTo(0,0)"); a = at(0, 0); pg.mouse.move(*a); pg.mouse.down(); pg.mouse.move(a[0], 944, steps=6); pg.wait_for_timeout(1500); y = pg.evaluate("scrollY"); pg.mouse.move(a[0], 500, steps=3); pg.wait_for_timeout(200)
    mk = pg.evaluate("[...document.querySelectorAll('.szstrip')].findIndex(s=>!s.querySelector('.szdrop').hidden)"); want = cells(mk)[0] if mk >= 0 else None; pg.mouse.up(); pg.wait_for_timeout(900)
    check("drag to a far row scrolls the page", y > 600 and mk > 1 and cells(0)[0] == want and cells(mk)[0] == n0[0], (y, mk, want))
    nm = pg.locator(".szstrip").nth(0).locator(".szname").nth(4); nm.focus(); c0, c1 = cells(0), cells(1); pg.keyboard.press("ArrowDown"); pg.wait_for_timeout(300)
    check("arrow keys on a name move it, focus follows", cells(1)[4] == c0[4] and cells(0)[4] == c1[4] and pg.evaluate("document.activeElement.getAttribute('aria-label')").startswith("ย้าย " + c0[4].split("/")[0]))
    # whole rows
    dn = pg.locator(".szstrip").nth(2).locator(".szmv").nth(1); dn.scroll_into_view_if_needed(); pg.wait_for_timeout(200); dn = pg.locator(f"[data-row='{rows()[2]}'] .szmv >> nth=1"); o, q = rows(), dn.bounding_box(); dn.click(); pg.wait_for_timeout(600); q2 = dn.bounding_box()
    check("▼ swaps the row with the next one", rows() == o[:2] + [o[3], o[2]] + o[4:], rows()); check("▼ stays under the pointer", abs(q["y"] - q2["y"]) < 2 and abs(q["x"] - q2["x"]) < 1, (q, q2))
    o = rows(); a = pg.locator(".szgrip").nth(4); a.scroll_into_view_if_needed(); qa, qb = a.bounding_box(), pg.locator(".szgrip").nth(5).bounding_box(); drag((qa["x"] + 20, qa["y"] + 20), (qb["x"] + 200, qb["y"] + 40), "move_row")
    check("drag a row name onto another row = the two rows swap", rows() == o[:4] + [o[5], o[4]] + o[6:], rows())
    check("▲ off on the first row, ▼ off on the last", pg.locator(".szmv").first.is_disabled() and pg.locator(".szmv").last.is_disabled() and pg.locator(".szmv:disabled").count() == 2)
    now = {k: {x: v.get(x) for x in ("tribe", "scale", "scale3", "shadow", "shadow3")} for k, v in hub()["items"].items()}
    check("moving changes no tribe, size or shadow", before == now, [(k, x, before[k][x], now[k][x]) for k in now for x in now[k] if before[k][x] != now[k][x]])
    lab = "[...document.querySelectorAll('.szgrip')].every(x=>x.scrollWidth<=x.clientWidth&&x.offsetHeight<64)"
    ok = pg.evaluate(lab); pg.evaluate("window.scrollTo(0,0)"); pg.screenshot(path=f"{OUT}/moved_big.png")
    for w in (1100, 390):
        pg.set_viewport_size({"width": w, "height": 900}); pg.wait_for_timeout(500); ok = ok and pg.evaluate(lab) and pg.evaluate("document.documentElement.scrollWidth<=innerWidth"); pg.screenshot(path=f"{OUT}/moved_{w}.png")
    check("row names fit, page has no sideways scroll at 1600 / 1100 / 390", ok); pg.set_viewport_size({"width": 1600, "height": 950}); pg.locator("button", has_text="ภาพเล็ก").click(); pg.wait_for_timeout(2500)
    o = rows(); pg.locator(f"[data-row='{o[0]}'] .szmv >> nth=1").click(); pg.wait_for_timeout(600); check("small view: ▼ swaps with the row right under it", rows() == [o[2], o[1], o[0]] + o[3:], rows()); pg.screenshot(path=f"{OUT}/moved_small.png")
    pg.evaluate("(()=>{const k=document.querySelector('.szname b').textContent;for(const q of ['scale','scale3'])hub.items[k][q].k=8;render()})()"); pg.wait_for_timeout(2500); nm = pg.locator(".szname").first; nm.focus(); pg.keyboard.press("ArrowDown"); pg.wait_for_timeout(700)
    hs = "[...document.querySelectorAll('.szcv')].map(c=>c.height)"; h1 = pg.evaluate(hs); pg.evaluate("render()"); pg.wait_for_timeout(2500); check("small view: row heights after a move = a fresh page", pg.evaluate(hs) == h1, (h1, pg.evaluate(hs)))
    pg.locator("button", has_text="ภาพใหญ่").click(); pg.wait_for_timeout(2500)
    pg.once("dialog", lambda d: d.dismiss()); pg.locator("button", has_text="คืนลำดับเดิม").click(); pg.wait_for_timeout(300); check("reset asks first", rows() != HOME)
    pg.once("dialog", lambda d: d.accept()); pg.locator("button", has_text="คืนลำดับเดิม").click(); pg.wait_for_timeout(1200)
    check("reset = tribe order, nothing saved", rows() == HOME and cells(0) == r0 and cells(1) == r1 and saved() is None)
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(1200); check("Ctrl+Z brings the order back", rows() != HOME and saved() is not None); pg.keyboard.press("Control+y"); pg.wait_for_timeout(1200); check("Ctrl+Y again", rows() == HOME and saved() is None)
    bad = pg.evaluate("""(()=>{const all=szRows().flatMap(r=>r.c).sort().join(),t=(v)=>szRows(v).flatMap(r=>r.c).sort().join()===all&&szRows(v).length===12;const r=szRows().map(x=>({id:x.id,c:x.c.slice()}));
      const dup=JSON.parse(JSON.stringify(r));dup[3].c[0]=dup[0].c[0];const gone=JSON.parse(JSON.stringify(r));gone[2].c[1]='ZZ-9/1';return [t(dup),t(gone),t(r.slice(0,4)),t([null,{id:5},{id:r[0].id,c:'x'}]),t('x'),t([])]})()""")
    check("a broken saved order never loses or doubles a creature", all(bad), bad)
    # views
    pg.locator("#tabs button[data-tab=team]").click(); pg.wait_for_timeout(800); pg.locator("button", has_text="ภาพเล็ก").click(); pg.wait_for_timeout(3500)
    ys = pg.evaluate("(()=>{const c=[...document.querySelectorAll('.szcv')];return c.every((x,i)=>i%2||(x.height===c[i+1].height&&Math.abs(x.getBoundingClientRect().top-c[i+1].getBoundingClientRect().top)<1))})()")
    check("small view: both forms side by side on one line", ys); check("small view fits the width", pg.evaluate("document.documentElement.scrollWidth<=innerWidth"))
    guide("small view", 5)
    pg.locator("button", has_text="ดูในสนาม 6 ตัว").click(); pg.wait_for_timeout(2500)
    check("6-slot view still there", pg.locator(".team-cv").count() == 1 and pg.locator(".fslot").count() == 6); pg.locator("button", has_text="ทุกตัว").first.click(); pg.wait_for_timeout(500)
    check("back to every creature", pg.locator(".szcell").count() == n * 2)
    ex = json.loads(urllib.request.urlopen(urllib.request.Request(BASE + "/api/export", method="POST", headers={"Origin": BASE})).read())
    u = json.load(open(os.path.join(os.environ["HUB_ROOT"], "godot/data/unit_shadows.json"), encoding="utf-8")) if os.environ.get("HUB_ROOT") else None
    check("export has a size for every creature in both forms", u is None or (len(u["scale"]) >= n and len(u["scale_f3"]) >= n and u["scale_f3"]["HL-5"]["k"] == 3.45), ex)
    if u is not None: # review set 393: a size pressed just before the export button must be in the export (the 600 ms autosave goes out first)
        print('library filed by the direct export:', ex.get('library')); pg.evaluate("hubRefresh()"); pg.wait_for_timeout(1000) # the direct export above may have moved the rev
        with pg.expect_response("**/api/export", timeout=120000):
            k1 = pg.evaluate("(()=>{const b=[...document.querySelectorAll('.szcell .szb[aria-label*=\"HL-5\"]')].filter(x=>x.ariaLabel.startsWith('เพิ่ม')).pop();b.click();document.getElementById('exportBtn').click();return hub.items['HL-5'].scale3.k})()")
        k2 = json.load(open(os.path.join(os.environ["HUB_ROOT"], "godot/data/unit_shadows.json"), encoding="utf-8"))["scale_f3"]["HL-5"]["k"]
        check("size pressed right before export is exported", k1 != 3.45 and k1 == k2, (k1, k2))
    check("no page errors", not errs, errs[:3]); b.close()
print(f"SUMMARY {sum(res)} / {len(res)}"); sys.exit(0 if all(res) else 1)
