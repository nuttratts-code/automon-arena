"""Set 313 (plan claude/archive/plan-set313.md): step 1 line slider (G1) + line sketch box beside the picture (H1) + "ร่างด้วย GPT" (D2, FAKE Codex).
Run on the TEST copy only (README "Testing on a test copy"), with a server started with HUB_CODEX_FAKE=<fixture png> and CODEX_HOME=<empty temp>:
  python tests/e2e_sketch.py <outdir> [base_url]   (default http://127.0.0.1:5189)
Never point it at the real hub: the GPT button would call the real Codex there. Needs SF-3 with a ★ form-3 still (owner data)."""
import sys
from playwright.sync_api import sync_playwright, expect
OUT = sys.argv[1]
BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5189"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def wait(pg, ms=300): pg.wait_for_timeout(ms)
AUDIT = """(()=>{const o={small:[],tiny:[]},vis=e=>{const r=e.getBoundingClientRect(),s=getComputedStyle(e);return r.width>=1&&r.height>=1&&s.visibility!=='hidden'&&s.display!=='none'};
const top=document.querySelector('.pxed-sk');for(const e of top.querySelectorAll('button')){if(!vis(e))continue;const r=e.getBoundingClientRect();if(r.height<24||r.width<24)o.small.push((e.textContent||e.className).slice(0,14)+':'+Math.round(r.width)+'x'+Math.round(r.height))}
for(const e of top.querySelectorAll('*')){if(!vis(e)||![...e.childNodes].some(n=>n.nodeType===3&&n.textContent.trim()))continue;if(parseFloat(getComputedStyle(e).fontSize)<11)o.tiny.push(e.textContent.trim().slice(0,12))}
o.hscroll=document.documentElement.scrollWidth>innerWidth+1;return o})()"""
SOLID = "(()=>{const cv=document.querySelector('.pxed-cv'),g=cv.getContext('2d'),d=g.getImageData(0,0,cv.width,cv.height).data;let n=0;for(let i=3;i<d.length;i+=4)if(d[i])n++;return n})()"
with sync_playwright() as p:
    b = p.chromium.launch()
    for vw, vh, tag in [(1600, 900, "desk"), (1100, 800, "mid"), (390, 844, "phone")]:
        pg = b.new_page(viewport={"width": vw, "height": vh})
        errs = []
        pg.on("pageerror", lambda e: errs.append(str(e)))
        pg.on("dialog", lambda d: d.accept())  # the GPT confirm (fake Codex on the test server)
        pg.goto(BASE + "/"); wait(pg, 1200)
        pg.evaluate("try{localStorage.setItem('hubGrey','0');localStorage.setItem('pxedSteps','0');localStorage.removeItem('pxedSketch')}catch{}; greyOn=false; applyGrey()")
        pg.evaluate("(async()=>{const it=hub.items['SF-3'];it.rounds=it.rounds.filter(x=>x.slot!=='sketch');const r=usedPic(it,3);delete r.dstep;await pixelEditor(it,r)})()")  # page copy only: owner sketches exist since set 315, the test needs the empty box first
        wait(pg, 1500)  # set 317: was inside the comment above, so it never ran
        box, sw = pg.locator(".pxed-sk"), pg.locator(".pxed-head .switch", has_text="ภาพร่างเส้นข้างภาพ")
        check(f"{tag} sketch box on by default + its switch on", box.is_visible() and sw.get_attribute("aria-checked") == "true")
        if tag != "phone":
            sb, cb = box.bounding_box(), pg.locator(".pxed-stage").bounding_box()
            check(f"{tag} box sits beside the picture (same row, right of the stage)", sb and cb and sb["x"] >= cb["x"] + cb["width"] - 1 and abs(sb["y"] - cb["y"]) < 40, (sb, cb))
        # set 315 (owner A1): the edit area must stay big (a 280 px canvas at 1600 slipped through set 313) + fit with no scroll when opened
        # set 364j (owner B1): layout v2 hides ทำตามขั้น by default → size is checked in that default; both side panels on = smaller canvas, logged in handoff งานรอรวม
        dsw = pg.locator(".pxed-head .switch", has_text="ทำตามขั้น")  # editor opened with it off (pxedSteps 0)
        cvb, stg = pg.locator(".pxed-cv").bounding_box(), pg.evaluate("(()=>{const s=document.querySelector('.pxed-stage');return [s.scrollWidth-s.clientWidth,s.scrollHeight-s.clientHeight]})()")
        need = {"desk": 500, "mid": 200, "phone": 250}[tag]
        check(f"{tag} edit area big enough (canvas >= {need} px) and fits without scrolling", cvb and cvb["width"] >= need and stg[0] <= 0 and stg[1] <= 0, (cvb and round(cvb["width"]), stg))
        dsw.click(); wait(pg, 300)  # ทำตามขั้น on for the ghost-switch / step checks below
        if tag == "desk":
            # ---- G1: step 1 slider
            rng = pg.locator(".ds-lnrange")
            n = int(rng.get_attribute("max")) + 1
            check(f"{tag} step 1 slider: several stops, starts at น้อย", n >= 3 and rng.input_value() == "0", n)
            pg.locator(".ds-act button").first.click(); wait(pg, 300)
            t0 = pg.locator(".ds-prop b").text_content()
            k0 = pg.evaluate("document.querySelector('.ds-prop .small').textContent")
            rng.fill(str(n - 1)); wait(pg, 300)
            k1 = pg.evaluate("document.querySelector('.ds-prop .small').textContent")
            check(f"{tag} moving the slider re-proposes at once (blinking, level in the title)", pg.locator(".ds-prop").is_visible() and f"{n}/{n}" in pg.locator(".ds-prop b").text_content() and k0 != k1, (t0, k0, k1))
            check(f"{tag} value text shows level + line pixels", f"ระดับ {n}/{n}" in pg.locator(".ds-lnval").text_content())
            rng.fill("0"); wait(pg, 300)
            pg.locator(".ds-prop button", has_text="ยกเลิก").click(); wait(pg, 300)
            before = pg.evaluate(SOLID)  # ★ ghost is off (round opened without dstep)
            pg.locator(".ds-act button").first.click(); wait(pg, 300)
            pg.locator(".ds-prop button", has_text="รับ").first.click(); wait(pg, 400)
            ghost = pg.locator(".pxed-ds .switch", has_text="ภาพ ★ จางๆ")
            if ghost.get_attribute("aria-checked") == "true": ghost.click(); wait(pg, 200)
            after = pg.evaluate(SOLID)
            check(f"{tag} รับ applies the lines (level น้อย)", after < before and not pg.locator(".ds-prop").is_visible(), (before, after))
            pg.keyboard.press("Control+z"); wait(pg, 300)
            check(f"{tag} one Ctrl+Z undoes the whole line step", pg.evaluate(SOLID) == before)
            pg.keyboard.press("Control+y"); wait(pg, 300)
            pg.mouse.move(5, 5); pg.screenshot(path=f"{OUT}/sketch_{tag}_slider.png")
            # ---- H1 + D2: empty box, GPT (fake) run, picture shown full-size, facing like the ★ layer
            check(f"{tag} empty box explains what to do", pg.locator(".pxed-skempty").is_visible())
            gb = pg.locator(".pxed-skacts button", has_text="ร่างด้วย GPT")
            expect(gb).to_be_enabled(timeout=8000)
            gb.click()
            expect(pg.locator(".pxed-skimg")).to_be_visible(timeout=60000); wait(pg, 800)
            nw = pg.evaluate("document.querySelector('.pxed-skimg').naturalWidth")
            check(f"{tag} GPT sketch appears in the box at full resolution (not pixel-scaled)", nw >= 512, nw)
            check(f"{tag} info line says GPT + form", "GPT" in pg.locator(".pxed-skinfo").text_content() and "ร่าง 3" in pg.locator(".pxed-skinfo").text_content())
            r = pg.evaluate("(()=>{const r=hub.items['SF-3'].rounds.filter(x=>x.slot==='sketch').pop();return r&&{by:r.by,star:r.star,form:r.form,lic:r.licence}})()")
            check(f"{tag} saved as a sketch round by gpt, form 3, not starred, AI licence", r and r["by"] == "gpt" and r["form"] == 3 and not r["star"] and r["lic"].startswith("AI"), r)
            mir = pg.evaluate("document.querySelector('.pxed-cv').classList.contains('flipx')===document.querySelector('.pxed-skimg').classList.contains('flipx')")
            check(f"{tag} sketch faces the same way as the stage (hub flip)", mir)
            pg.mouse.move(5, 5); pg.screenshot(path=f"{OUT}/sketch_{tag}_box.png")
            for k in range(2, 7):
                pg.locator(".ds-step").nth(k - 1).click(); wait(pg, 120)
                if not box.is_visible(): break
            check(f"{tag} box stays beside the picture in every step", box.is_visible())
            pg.locator(".pxed-skpaper").click(); wait(pg, 200)
            check(f"{tag} click = big view", pg.locator(".pxed-skbig").is_visible())
            pg.screenshot(path=f"{OUT}/sketch_{tag}_big.png")
            pg.keyboard.press("Escape"); wait(pg, 200)
            check(f"{tag} Esc closes only the big view (editor stays open)", not pg.locator(".pxed-skbig").is_visible() and pg.locator(".pxed-cv").is_visible())
            # owner upload (any picture)
            pg.locator(".pxed-sk input[type=file]").first.set_input_files(sys.argv[3] if len(sys.argv) > 3 else f"{OUT}/sketch_{tag}_slider.png"); wait(pg, 800)
            check(f"{tag} upload by hand = newest sketch (อัปโหลดเอง)", "อัปโหลดเอง" in pg.locator(".pxed-skinfo").text_content())
            # off / remembered
            sw.click(); wait(pg, 150)
            check(f"{tag} switch hides the box", not box.is_visible() and pg.evaluate("localStorage.getItem('pxedSketch')") == "0")
            pg.locator("button:visible", has_text="ปิด").last.click()  # visible only: the replace-colour bar has its own hidden "ปิด" (set 357e); wait(pg, 300)
            pg.evaluate("(async()=>{const it=hub.items['SF-3'];await pixelEditor(it,usedPic(it,3))})()"); wait(pg, 1200)
            check(f"{tag} off is remembered on the next open", not pg.locator(".pxed-sk").is_visible())
            pg.locator(".pxed-head .switch", has_text="ภาพร่างเส้นข้างภาพ").click(); wait(pg, 150)
        a = pg.evaluate(AUDIT)
        check(f"{tag} box: no small buttons / tiny text / sideways page scroll", not a["small"] and not a["tiny"] and not a["hscroll"], a)
        if tag != "desk":
            box.scroll_into_view_if_needed(); pg.screenshot(path=f"{OUT}/sketch_{tag}.png")
        check(f"{tag} no page errors", not errs, errs[:3])
        pg.close()
    b.close()
print(f"SUMMARY {sum(res)} / {len(res)}")
sys.exit(0 if all(res) else 1)
