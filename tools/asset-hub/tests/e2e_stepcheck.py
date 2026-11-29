"""Set 310 (owner I1 J1 K1 L1 L4 L6 L7 · A1 B2 C1 D1): step check panel "ตรวจตามขั้นตอน" in the pixel editor.
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_stepcheck.py <outdir> [base_url]  (default http://127.0.0.1:5188)
Needs HL-1 with a ★ form-3 still and a ★ frames round (owner data)."""
import sys
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]
BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5188"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def wait(pg, ms=300): pg.wait_for_timeout(ms)
with sync_playwright() as p:
    b = p.chromium.launch()
    for vw, vh in [(1600, 900), (1366, 768)]:
        pg = b.new_page(viewport={"width": vw, "height": vh})
        errs = []
        pg.on("pageerror", lambda e: errs.append(str(e)))
        pg.goto(BASE + "/"); wait(pg, 1200)
        pg.evaluate("try{localStorage.setItem('hubGrey','0')}catch{}; greyOn=false; applyGrey()")
        rid = pg.evaluate("(async()=>{const it=hub.items['HL-1'];const r=usedPic(it,3);delete r.checks;await pixelEditor(it,r);return r.id})()"); wait(pg, 1200)
        tag = f"{vw}"
        panel = pg.locator(".pxed-chk")
        check(f"{tag} panel in the editor", panel.count() == 1)
        check(f"{tag} ขาวดำ switch on top of the panel (J1)", panel.locator(".grey-sw").count() == 1 and pg.locator(".pxed-side .grey-sw").count() == 0)
        steps = pg.locator(".chk-step")
        check(f"{tag} 6 step buttons, step 6 off for a still", steps.count() == 6 and steps.nth(5).is_disabled())
        check(f"{tag} counter 0/5 on a still", "ตรวจแล้ว 0/5" in panel.inner_text())
        box = panel.bounding_box()
        check(f"{tag} panel fits on screen", box and box["x"] + box["width"] <= vw + 1 and box["y"] + box["height"] <= vh + 1, box)
        steps.nth(0).click(); wait(pg)
        check(f"{tag} step 1 opens the silhouette view", pg.locator(".chk-views button[aria-pressed=true]").inner_text() == "เงาดำ")
        dark = pg.evaluate("(()=>{const c=document.querySelector('.pxed-cv'),g=c.getContext('2d'),d=g.getImageData(0,0,c.width,c.height).data;let n=0,s=0;for(let i=0;i<d.length;i+=4)if(d[i+3]>200){n++;if(d[i]===16&&d[i+1]===16&&d[i+2]===16)s++}return s/n})()")
        check(f"{tag} silhouette view paints the body one dark colour", dark > 0.6, round(dark, 2))
        pg.locator(".chk-views button", has_text="ภาพจริง").click(); wait(pg)
        # ticks saved per round (A1)
        pg.locator(".chk-tick input").first.check(); wait(pg, 1300)
        saved = pg.evaluate(f"fetch('/api/hub').then(r=>r.json()).then(h=>h.items['HL-1'].rounds.find(r=>r.id==='{rid}').checks)")
        check(f"{tag} tick saved in hub.json on the round (A1)", saved == {"1.readable": True}, saved)
        # step 4 (value): grey view + rows
        steps.nth(3).click(); wait(pg)
        check(f"{tag} step 4 opens the grey view", pg.locator(".chk-views button[aria-pressed=true]").inner_text() == "ขาวดำ")
        check(f"{tag} step 4 lists the value checks", pg.locator(".chk-row").count() >= 6, pg.locator(".chk-row").count())
        warn = pg.locator("button.chk-row.warn")
        if warn.count():
            warn.first.click(); wait(pg)
            check(f"{tag} row press = red marks (aria-pressed)", warn.first.get_attribute("aria-pressed") == "true")
        pg.screenshot(path=f"{OUT}/stepcheck_still_s4_{tag}.png")
        # step 5 orphan helper: one point at a time, undo works
        steps.nth(4).click(); wait(pg)
        n0 = pg.evaluate("document.querySelector('.chk-row').innerText.match(/\\d+/)[0]")
        pg.locator(".chk-fix").first.click(); wait(pg, 400)
        prop = pg.locator(".chk-prop")
        check(f"{tag} proposal box opens", prop.is_visible())
        check(f"{tag} orphan: no accept-all (texture, set 298)", prop.locator("button", has_text="รับทั้งหมด").count() == 0)
        save_btn = pg.locator("button", has_text="บันทึกและใช้เลย")
        check(f"{tag} proposal does not touch the picture (save still off)", save_btn.is_disabled())
        pg.screenshot(path=f"{OUT}/stepcheck_proposal_{tag}.png")
        prop.locator("button", has_text="รับจุดนี้").click(); wait(pg, 600)
        n1 = pg.evaluate("document.querySelector('.chk-row').innerText.match(/\\d+/)[0]")
        check(f"{tag} accept one point → re-check counts one less", int(n1) == int(n0) - 1, (n0, n1))
        check(f"{tag} accepted fix = unsaved edit (D1)", save_btn.is_enabled())
        pg.keyboard.press("Escape"); wait(pg, 300)
        check(f"{tag} Esc closes the proposal first", pg.locator(".chk-prop").is_hidden() and pg.locator("dialog[open]").count() == 1)
        pg.locator(".pxed-cv").focus(); pg.keyboard.press("Control+z"); wait(pg, 700)
        n2 = pg.evaluate("document.querySelector('.chk-row').innerText.match(/\\d+/)[0]")
        check(f"{tag} Ctrl+Z undoes the accepted point", int(n2) == int(n0), (n0, n2))
        # step 2 corner helper: accept all, the L corner is gone
        steps.nth(1).click(); wait(pg)
        fix = pg.locator(".chk-fix", has_text="ลบเม็ดมุม")
        if fix.count():
            fix.click(); wait(pg, 400)
            pg.locator(".chk-prop button", has_text="รับทั้งหมด").click(); wait(pg, 700)
            check(f"{tag} corner helper: accept all removes the L corners", "ไม่มีมุมขอบตัว L" in pg.locator(".chk-list").inner_text(), pg.locator(".chk-list").inner_text()[:80])
            pg.locator(".pxed-cv").focus(); pg.keyboard.press("Control+z"); wait(pg, 600)
        check(f"{tag} no stray 'null' text in the panel", "null" not in panel.inner_text())
        # step 5 arena view = real-size preview
        steps.nth(4).click(); wait(pg)
        pg.locator(".chk-views button", has_text="พื้นลาน").click(); wait(pg)
        check(f"{tag} arena view shows 1× and 2× previews", pg.locator(".chk-prev canvas").count() == 2)
        # step 1 flip view: drawing still lands on the right pixel
        steps.nth(0).click(); wait(pg); pg.locator(".chk-views button", has_text="กลับข้าง").click(); wait(pg)
        fl = pg.evaluate("document.querySelector('.pxed-cv').classList.contains('flipx') !== !!mirrorOf(usedPic(hub.items['HL-1'],3))")
        check(f"{tag} flip view mirrors the stage", fl)
        rev0 = pg.evaluate("fetch('/api/hub').then(r=>r.json()).then(h=>h.rev)")
        pg.evaluate("document.querySelector('dialog').close()"); wait(pg, 200)
        # frames round: step 6 on
        ok = pg.evaluate("(async()=>{const it=hub.items['HL-1'];const r=it.rounds.filter(x=>x.slot==='frames'&&x.star&&!x.archived&&x.meta).pop();if(!r)return false;await pixelEditor(it,r,{frame:0});return true})()"); wait(pg, 1500)
        if ok:
            check(f"{tag} frames: step 6 on, counter /6", not steps.nth(5).is_disabled() and "/6" in panel.inner_text())
            steps.nth(5).click(); wait(pg, 500)
            txt = pg.locator(".chk-list").inner_text()
            check(f"{tag} step 6 lists flicker + feet + volume", all(k in txt for k in ["กระพริบ", "เท้า", "ขนาดตัว"]), txt[:120])
            pg.screenshot(path=f"{OUT}/stepcheck_frames_s6_{tag}.png")
            check(f"{tag} last step: no 'null' in the nav", "null" not in panel.inner_text())
        else: check(f"{tag} HL-1 ★ frames round exists", False)
        check(f"{tag} checking writes nothing but the tick", pg.evaluate("fetch('/api/hub').then(r=>r.json()).then(h=>h.rev)") == rev0)
        check(f"{tag} no page errors", not errs, errs[:2])
        pg.close()
    b.close()
print(f"SUMMARY {sum(res)} / {len(res)}")
sys.exit(0 if all(res) else 1)
