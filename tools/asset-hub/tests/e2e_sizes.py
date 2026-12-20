"""Set 393 (owner A1 B2 C1 D1): the size page — every creature x form, size only, shadow + feet from the shadow tab, export of both forms.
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
    check("6 tribes, both forms each", pg.evaluate("[...document.querySelectorAll('.sztribe')].map(s=>s.querySelectorAll('.szcv').length).join()") == "2,2,2,2,2,2")
    check("no boss, nothing but size to edit", pg.locator(".szwall input:not(.szn)").count() == 0 and pg.locator(".szwall .szname b", has_text="B1").count() == 0)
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
    pg.evaluate("(()=>{const s=hub.items['HL-5'].shadow;s.size=[9,9];s.round='x';render()})()"); pg.wait_for_timeout(3500)
    w = pg.locator(".szwarn:visible"); check("wrong-picture shadow is flagged", w.count() >= 1, w.count())
    pg.screenshot(path=f"{OUT}/sizes_warn.png"); pg.locator(".szwarn[title*='HL-5']:visible").first.click(); pg.wait_for_timeout(900)
    check("flag opens that creature's shadow step", pg.evaluate("[ui.item,ui.step,ui.tab].join()") == "HL-5,shadow,chars", pg.evaluate("[ui.item,ui.step,ui.tab].join()"))
    # views
    pg.locator("#tabs button[data-tab=team]").click(); pg.wait_for_timeout(800); pg.locator("button", has_text="ภาพเล็ก").click(); pg.wait_for_timeout(3500)
    ys = pg.evaluate("[...document.querySelectorAll('.sztribe')].every(s=>{const c=[...s.querySelectorAll('.szcv')];return c[0].height===c[1].height&&Math.abs(c[0].getBoundingClientRect().top-c[1].getBoundingClientRect().top)<1})")
    check("small view: both forms side by side on one line", ys); check("small view fits the width", pg.evaluate("document.documentElement.scrollWidth<=innerWidth"))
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
