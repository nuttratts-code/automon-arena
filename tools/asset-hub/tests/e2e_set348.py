"""Set 348 (claude/plan-set348.md): hub-code fixes A1 B1 C1 D1 + F1 F2 F4 F6 checked in the page.
Run on the TEST copy only (README "Testing on a test copy"), server started with HUB_CODEX_FAKE=<fixture png> + CODEX_HOME=<empty temp>:
  python tests/e2e_set348.py <outdir> [base_url]   (default http://127.0.0.1:5189) · needs SF-3 with a form-3 ★ still (owner data).
Never point it at the real hub."""
import sys, os, json, urllib.request
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]
BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5189"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def wait(pg, ms=300): pg.wait_for_timeout(ms)
def server_hub(): return json.load(urllib.request.urlopen(BASE + "/api/hub"))
OPEN = "(async()=>{const it=hub.items['SF-3'];const r=usedPic(it,3);delete r.dstep;await pixelEditor(it,r)})()"
SOLIDS = "(()=>{const cv=document.querySelector('.pxed-cv'),d=cv.getContext('2d').getImageData(0,0,cv.width,cv.height).data;let n=0;for(let i=0;i<d.length;i+=4)if(d[i+3]===255)n+=d[i]+d[i+1]+d[i+2]+1;return n})()"  # solid pixels + their colour sum
OPAQUE = "(()=>{const cv=document.querySelector('.pxed-cv'),d=cv.getContext('2d').getImageData(0,0,cv.width,cv.height).data;let n=0;for(let i=3;i<d.length;i+=4)if(d[i]===255)n++;return n})()"  # solid only (the faint ★ ghost is not)
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1600, "height": 900})
    errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.on("dialog", lambda d: d.accept())
    pg.goto(BASE + "/"); wait(pg, 1200)
    pg.evaluate("try{localStorage.setItem('hubGrey','0');localStorage.setItem('pxedSteps','1')}catch{}; greyOn=false; applyGrey()")
    def close_editor():
        for _ in range(6):
            if not pg.evaluate("document.getElementById('dlg').open"): return
            pg.keyboard.press("Escape"); wait(pg, 200)

    tabs, act, prop = pg.locator(".ds-step"), (lambda i=0: pg.locator(".ds-act button").nth(i)), pg.locator(".ds-prop")
    def section(name, fn):  # one broken section (e.g. on old code) fails its own check and the rest still run
        try: fn()
        except Exception as e:
            check(f"{name} section ran", False, str(e).split(chr(10))[0][:120])
            for _ in range(4):
                try:
                    if pg.evaluate("document.getElementById('dlg').open"): pg.evaluate("document.getElementById('dlg').close()")
                except Exception: pass
            pg.goto(BASE + "/"); wait(pg, 1200)
    # ---- B1 (F8): messages show inside the open editor
    def sec0():
        pg.evaluate(OPEN); wait(pg, 1200)
        pg.evaluate("toast('ทดสอบข้อความ'); saveFlash('ทดสอบบันทึก')"); wait(pg, 100)
        check("B1 toast + save flash live inside the open dialog (top layer)", pg.evaluate("(()=>{const d=document.getElementById('dlg');return d.open&&d.contains(document.getElementById('toast'))&&d.contains(document.getElementById('saveFlash'))})()"))
        check("B1 toast is shown and on screen", pg.evaluate("(()=>{const t=document.getElementById('toast'),r=t.getBoundingClientRect();return t.classList.contains('show')&&r.width>0&&r.bottom<=innerHeight})()"))
        pg.screenshot(path=f"{OUT}/s348_b1_toast.png")


    section('B1 (F8)', sec0)
    # ---- C1 (F11): ขาวดำ greys the picture, not the marks
    def sec1():
        pg.evaluate("greyOn=true; applyGrey()"); wait(pg, 150)
        f = pg.evaluate("[getComputedStyle(document.querySelector('.pxed-cv')).filter, getComputedStyle(document.querySelector('.pxed-ov')).filter]")
        check("C1 picture canvas grey, marks canvas not", "grayscale" in f[0] and f[1] == "none", f)
        act().click(); wait(pg, 400); prop.locator("button", has_text="รับ").first.click(); wait(pg, 400)  # step 1 lines
        tabs.nth(1).click(); wait(pg); act().click(); wait(pg, 600)  # step 2: clean + jaggies point by point
        col = pg.evaluate("(()=>{const o=document.querySelector('.pxed-ov'),d=o.getContext('2d').getImageData(0,0,o.width,o.height).data;let n=0;for(let i=0;i<d.length;i+=4)if(d[i+3]&&Math.max(d[i],d[i+1],d[i+2])-Math.min(d[i],d[i+1],d[i+2])>80)n++;return n})()")
        check("C1 point marks drawn in colour on the marks canvas", prop.is_visible() and col > 20, col)
        pg.mouse.move(5, 5); pg.screenshot(path=f"{OUT}/s348_c1_grey_marks.png")
        pg.evaluate("greyOn=false; applyGrey()")


    section('C1 (F11)', sec1)
    # ---- F4: a proposal is never accepted into the piece tab
    def sec2():
        pg.keyboard.press("Escape"); wait(pg, 200)
        act().click(); wait(pg, 600)
        had = prop.is_visible()
        pg.keyboard.press("Control+a"); pg.keyboard.press("Control+c"); wait(pg, 250)
        on_piece = pg.locator(".pxed-piecebar").is_visible()
        pc0 = pg.evaluate(OPAQUE)
        if prop.is_visible(): prop.locator("button", has_text="รับ").first.click(); wait(pg, 300)
        check("F4 proposal open while the piece tab shows → accept refused, piece unchanged", had and on_piece and pg.evaluate(OPAQUE) == pc0 and "กลับไปแท็บภาพจริงก่อน" in pg.locator("#toast").inner_text(), (had, on_piece))
        pg.locator(".pxed-tabs button", has_text="ภาพจริง").click(); wait(pg, 200)
        close_editor()


    section('F4', sec2)
    # ---- F6: accepted pixels never go into a hidden layer (same jaggy point, one layer vs. chosen layer hidden → same visible change)
    def sec3():
        def jag_delta(hide):
            pg.evaluate(OPEN); wait(pg, 1200)
            if hide:
                pg.keyboard.press("Control+a"); pg.keyboard.press("Control+c"); wait(pg, 200); pg.keyboard.press("Enter"); wait(pg, 150); pg.keyboard.press("Enter"); wait(pg, 200)
                pg.locator(".pxed-eye").first.click(); wait(pg, 150)  # hide the new top layer = the chosen one
            nl = pg.locator(".pxed-lname").count()
            pg.locator(".ds-step").nth(0).click(); wait(pg); act().click(); wait(pg, 400); prop.locator("button", has_text="รับ").first.click(); wait(pg, 400)
            pg.locator(".ds-step").nth(1).click(); wait(pg); act().click(); wait(pg, 500)
            pg.keyboard.press("Escape"); wait(pg, 200); act().click(); wait(pg, 500)
            for _ in range(12):
                if prop.locator("button", has_text="รับจุดนี้").is_enabled(): break
                prop.locator("button[aria-label='จุดถัดไป']").click(); wait(pg, 120)
            pg.mouse.move(5, 5); n0 = pg.evaluate(SOLIDS)
            prop.locator("button", has_text="รับจุดนี้").click(); wait(pg, 400); pg.keyboard.press("Escape"); wait(pg, 200)
            pg.mouse.move(5, 5); n1 = pg.evaluate(SOLIDS)
            close_editor()
            return nl, n1 - n0
        one, hid = jag_delta(False), jag_delta(True)
        check("F6 chosen layer hidden: an accepted point changes the picture exactly like on one layer", one[0] == 1 and hid[0] == 2 and one[1] == hid[1] and one[1] != 0, (one, hid))


    section('F6', sec3)
    # ---- F1: an upload in the editor keeps every other server change
    def sec4():
        pg.evaluate(OPEN); wait(pg, 1200)
        h = server_hub(); h["items"]["HL-1"]["rounds"][0]["note"] = "set348 marker"
        req = urllib.request.Request(BASE + "/api/hub", data=json.dumps(h).encode(), method="POST", headers={"Content-Type": "application/json", "Origin": BASE})
        urllib.request.urlopen(req)
        pic = pg.evaluate("usedPic(hub.items['SF-3'],3).file")
        root = os.environ.get("HUB_ROOT", "")
        pg.locator(".pxed-sk input[type=file]").first.set_input_files(os.path.join(root, "art", "hub", "files", *pic.split("/")[1:])); wait(pg, 1200)
        pg.evaluate("hub.items['HL-2'].note2 = 1; delete hub.items['HL-2'].note2; save()"); wait(pg, 800)  # a whole-hub save from the page
        check("F1 Claude's server change on another item survives an editor upload + page save", server_hub()["items"]["HL-1"]["rounds"][0].get("note") == "set348 marker")
        check("F1 the editor still holds the same item object (in place)", pg.evaluate("hub.items['SF-3'].rounds.some(x=>x.slot==='sketch'&&x.form===3)"))
        close_editor()


    section('F1', sec4)
    # ---- F2: the GPT job lands after the editor closes
    def sec5():
        pg.evaluate(OPEN); wait(pg, 1200)
        n_sk = pg.evaluate("hub.items['SF-3'].rounds.filter(x=>x.slot==='sketch').length")
        pg.locator(".pxed-skacts button.primary").click(); wait(pg, 300)
        close_editor()
        for _ in range(30):
            wait(pg, 1000)
            if pg.evaluate("hub.items['SF-3'].rounds.filter(x=>x.slot==='sketch').length") > n_sk: break
        srv = server_hub()
        check("F2 the finished round is in the page after the editor closed, rev in step", pg.evaluate("hub.items['SF-3'].rounds.filter(x=>x.slot==='sketch').length") == n_sk + 1 and pg.evaluate("hub.rev") == srv["rev"], (n_sk, srv["rev"]))
        pg.evaluate("hub.items['HL-1'].rounds[0].note = 'after F2'; save()"); wait(pg, 800)
        check("F2 the next page edit saves (no 409)", server_hub()["items"]["HL-1"]["rounds"][0].get("note") == "after F2")


    section('F2', sec5)
    # ---- D1 (F13): a failed run shows once, never again on reopen
    def sec6():
        pg.evaluate("""(()=>{const f0=window.fetch;window.fetch=(u,o)=>String(u).startsWith('/api/sketch')&&!(o&&o.method)?Promise.resolve(new Response(JSON.stringify({can:true,why:'',ver:'x',job:{item:'SF-3',form:3,state:'error',msg:'boom',t:'T1'}}),{status:200})):f0(u,o)})()""")
        pg.evaluate("skRuns.mine.add('T1')")
        pg.evaluate(OPEN); wait(pg, 1200)
        s1 = pg.locator(".pxed-skstate").inner_text()
        close_editor(); pg.evaluate(OPEN); wait(pg, 1200)
        s2 = pg.locator(".pxed-skstate").inner_text()
        check("D1 the error shows after that run, then not on the next open", "ร่างไม่สำเร็จ: boom" in s1 and "ไม่สำเร็จ" not in s2, (s1, s2))
        close_editor()
        pg.evaluate("skRuns.mine.add('T2'); window.fetch=((f0)=>(u,o)=>String(u).startsWith('/api/sketch')&&!(o&&o.method)?Promise.resolve(new Response(JSON.stringify({can:true,job:{item:'SF-3',form:3,state:'error',msg:'boom2',t:'T2'}}),{status:200})):f0(u,o))(window.fetch)")
        pg.evaluate("skWatch()"); wait(pg, 300)
        t1 = pg.locator("#toast").inner_text()
        pg.evaluate(OPEN); wait(pg, 1200)
        s3 = pg.locator(".pxed-skstate").inner_text()
        check("D1 editor closed: one toast, then not in the editor", "boom2" in t1 and "boom2" not in s3, (t1, s3))
        close_editor()

    section('D1 (F13)', sec6)
    check("no page errors", not errs, errs[:3])
    b.close()
print(f"SUMMARY {sum(res)} / {len(res)}")
sys.exit(0 if all(res) else 1)
