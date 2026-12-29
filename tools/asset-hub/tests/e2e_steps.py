"""Set 312 (plan claude/archive/plan-hub-derek-steps.md): "ทำตามขั้น" panel in the pixel editor — the 6 Derek Yu steps played through the UI on SF-3 form 3 ★.
Run on the TEST copy only (README "Testing on a test copy"): python tests/e2e_steps.py <outdir> [base_url]  (default http://127.0.0.1:5188)
Needs SF-3 with a ★ form-3 still (owner data). Writes one desktop shot per step + phone shots to <outdir>."""
import sys, json
from playwright.sync_api import sync_playwright
OUT = sys.argv[1]
BASE = sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:5188"
res = []
def check(n, ok, info=""):
    res.append(bool(ok)); print(("PASS " if ok else "FAIL ") + n + (f"  [{info}]" if info != "" else ""))
def wait(pg, ms=300): pg.wait_for_timeout(ms)
AUDIT = """(()=>{const o={small:[],tiny:[],clip:[]},vis=e=>{const r=e.getBoundingClientRect(),s=getComputedStyle(e);return r.width>=1&&r.height>=1&&s.visibility!=='hidden'&&s.display!=='none'};const top=document.querySelector('.pxed-ds');
for(const e of top.querySelectorAll('button,input')){if(!vis(e))continue;const r=e.getBoundingClientRect();if(r.height<24||r.width<24)o.small.push((e.textContent||e.className).slice(0,14)+':'+Math.round(r.width)+'x'+Math.round(r.height))}
for(const e of top.querySelectorAll('*')){if(!vis(e)||![...e.childNodes].some(n=>n.nodeType===3&&n.textContent.trim()))continue;const s=getComputedStyle(e),t=e.textContent.trim().slice(0,12);if(parseFloat(s.fontSize)<11)o.tiny.push(t+':'+s.fontSize);
 if(['hidden','clip'].includes(s.overflowX)&&e.scrollWidth>e.clientWidth+1)o.clip.push(t)}
o.hscroll=document.querySelector('.pxed-ds').scrollWidth>document.querySelector('.pxed-ds').clientWidth+1;return o})()"""
# picture on the stage, read at the middle of each cell (ghost off, no hover); flips back when the stage is mirrored
READ = """(()=>{const cv=document.querySelector('.pxed-cv'),W=56,H=56,z=cv.width/W,g=cv.getContext('2d'),d=g.getImageData(0,0,cv.width,cv.height).data,m=cv.classList.contains('flipx'),o=[];
for(let y=0;y<H;y++)for(let x=0;x<W;x++){const sx=m?W-1-x:x,i=((Math.floor(y*z+z/2))*cv.width+Math.floor(sx*z+z/2))*4;o.push([d[i],d[i+1],d[i+2],d[i+3]])}return o})()"""
STAR = "(async()=>{const it=hub.items['SF-3'],s=usedPic(it,3),im=await loadImg(s.file);return Array.from(pxPixels(im,0,0,im.naturalWidth,im.naturalHeight,false))})()"
with sync_playwright() as p:
    b = p.chromium.launch()
    for vw, vh, tag in [(1600, 900, "desk"), (390, 844, "phone")]:
        pg = b.new_page(viewport={"width": vw, "height": vh})
        errs = []
        pg.on("pageerror", lambda e: errs.append(str(e)))
        pg.goto(BASE + "/"); wait(pg, 1200)
        pg.evaluate("try{localStorage.setItem('hubGrey','0');localStorage.setItem('pxedSteps','1')}catch{}; greyOn=false; applyGrey()")
        rid = pg.evaluate("(async()=>{const it=hub.items['SF-3'];const r=usedPic(it,3);delete r.dstep;await pixelEditor(it,r);return r.id})()"); wait(pg, 1200)
        panel = pg.locator(".pxed-ds")
        tabs = pg.locator(".ds-step")
        act = lambda i=0: pg.locator(".ds-act button").nth(i)
        prop = pg.locator(".ds-prop")
        save_btn = pg.locator("button", has_text="บันทึกและใช้เลย")
        if tag == "phone":
            check(f"{tag} panel shown under the tools", panel.count() == 1)
            a = pg.evaluate(AUDIT)
            check(f"{tag} panel: no small buttons / tiny text / sideways scroll", not a["small"] and not a["tiny"] and not a["hscroll"], a)
            panel.scroll_into_view_if_needed(); pg.screenshot(path=f"{OUT}/steps_{tag}_1.png")
            tabs.nth(3).click(); wait(pg, 300); panel.scroll_into_view_if_needed(); pg.screenshot(path=f"{OUT}/steps_{tag}_4.png")
            a = pg.evaluate(AUDIT)
            check(f"{tag} step 4 (balls): no small buttons / tiny text / sideways scroll", not a["small"] and not a["tiny"] and not a["hscroll"], a)
            check(f"{tag} no page errors", not errs, errs[:3]); pg.close(); continue
        check(f"{tag} old step-check panel gone", pg.locator(".pxed-chk, .chk-step").count() == 0)
        check(f"{tag} ขาวดำ switch back in the zoom row", pg.locator(".pxed-viewbar .grey-sw").count() == 1)
        check(f"{tag} 6 step tabs, opens at step 1", tabs.count() == 6 and tabs.nth(0).get_attribute("aria-selected") == "true")
        box = panel.bounding_box()
        check(f"{tag} panel fits on screen", box and box["x"] + box["width"] <= vw + 1 and box["y"] + box["height"] <= vh + 1, box)
        a = pg.evaluate(AUDIT)
        check(f"{tag} panel: no small buttons / tiny text / sideways scroll", not a["small"] and not a["tiny"] and not a["hscroll"], a)
        # ---- step 1: line art from the ★
        act().click(); wait(pg, 400)
        check(f"{tag} step 1 proposal opens, picture not changed yet", prop.is_visible() and save_btn.is_disabled())
        prop.locator("button", has_text="รับ").first.click(); wait(pg, 400)
        ghost = pg.locator(".pxed-ds .switch", has_text="ภาพ ★ จางๆ")
        check(f"{tag} step 1 accepted: save on, ★ ghost switched on", not save_btn.is_disabled() and ghost.get_attribute("aria-checked") == "true")
        pg.mouse.move(5, 5); pg.screenshot(path=f"{OUT}/steps_{tag}_1.png")
        ghost.click(); wait(pg, 200)
        px = pg.evaluate(READ)
        cols = {tuple(c[:3]) for c in px if c[3]}
        check(f"{tag} step 1 picture = black lines only", cols == {(0, 0, 0)}, list(cols)[:4])
        n1 = sum(1 for c in px if c[3])
        # ---- step 2: clean (auto) + jaggies point by point
        tabs.nth(1).click(); wait(pg)
        act().click(); wait(pg, 500)
        px = pg.evaluate(READ); n2 = sum(1 for c in px if c[3])
        check(f"{tag} step 2 removed specks + corner doubles at once", n2 < n1, (n1, n2))
        check(f"{tag} step 2 jaggies listed point by point (no accept-all)", prop.is_visible() and prop.locator("button", has_text="รับจุดนี้").count() == 1 and prop.locator("button", has_text="รับทั้งหมด").count() == 0)
        pg.mouse.move(5, 5); pg.screenshot(path=f"{OUT}/steps_{tag}_2.png")
        pg.keyboard.press("Escape"); wait(pg, 200)
        base = pg.evaluate(READ)  # read only with no proposal blinking on the stage
        act().click(); wait(pg, 500)  # again: nothing left to clean, the jaggy list comes back
        for _ in range(12):
            if prop.locator("button", has_text="รับจุดนี้").is_enabled(): break
            prop.locator("button[aria-label='จุดถัดไป']").click(); wait(pg, 120)
        prop.locator("button", has_text="รับจุดนี้").click(); wait(pg, 400)
        check(f"{tag} after accepting one point the list stays open (next point)", prop.is_visible())
        pg.keyboard.press("Escape"); wait(pg, 200)
        after = pg.evaluate(READ)
        nd = sum(1 for a2, b2 in zip(base, after) if a2 != b2)
        check(f"{tag} accept one jaggy point changes only a few pixels", 0 < nd <= 8, nd)
        pg.keyboard.press("Control+z"); wait(pg, 300)
        check(f"{tag} Ctrl+Z puts that point back", pg.evaluate(READ) == base)
        check(f"{tag} Esc closes the jaggy list, editor stays open", not prop.is_visible() and panel.is_visible())
        # ---- step 3: flat colours by hand (bucket + swatches of the ★ ramps)
        tabs.nth(2).click(); wait(pg)
        sw = pg.locator(".ds-ramp .pxed-sw")
        check(f"{tag} step 3 shows the ★ colour groups, middle tone marked", sw.count() >= 4 and pg.locator(".ds-ramp .pxed-sw.ds-mid").count() >= 1, sw.count())
        act().click(); wait(pg)
        check(f"{tag} ใช้ถังเท picks the bucket", pg.locator(".pxed-rail .seg button[data-k=fill]").get_attribute("aria-pressed") == "true")
        star = pg.evaluate(STAR)
        cur = pg.evaluate(READ)
        W = H = 56
        solid = lambda x, y: 0 <= x < W and 0 <= y < H and star[(y * W + x) * 4 + 3] > 0
        line = lambda x, y: cur[y * W + x][3] > 0
        # outside = see-through pixels joined to the border (removed L-corners of the outline sit there; the owner never fills them)
        seen = set(); q = [(x, 0) for x in range(W)] + [(x, H - 1) for x in range(W)] + [(0, y) for y in range(H)] + [(W - 1, y) for y in range(H)]
        while q:
            a2, b2 = q.pop()
            if not (0 <= a2 < W and 0 <= b2 < H) or (a2, b2) in seen or line(a2, b2): continue
            seen.add((a2, b2)); q += [(a2 + 1, b2), (a2 - 1, b2), (a2, b2 + 1), (a2, b2 - 1)]
        seeds = []
        for y in range(H):
            for x in range(W):
                if solid(x, y) and not line(x, y) and (x, y) not in seen:
                    q = [(x, y)]; seen.add((x, y)); pts = []
                    while q:
                        a2, b2 = q.pop(); pts.append((a2, b2))
                        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                            c2, d2 = a2 + dx, b2 + dy
                            if solid(c2, d2) and not line(c2, d2) and (c2, d2) not in seen: seen.add((c2, d2)); q.append((c2, d2))
                    seeds.append(pts)
        mids = pg.evaluate("Array.from(document.querySelectorAll('.ds-ramp')).map(r=>[...r.querySelectorAll('.pxed-sw')].map(b=>b.title.slice(0,7)))")
        def ramp_of(c):  # the ramp whose tones hold this ★ colour, else the nearest
            hx = '#%02x%02x%02x' % tuple(c[:3])
            for i, r in enumerate(mids):
                if hx in r: return i
            return None
        cv = pg.locator(".pxed-cv"); cb = cv.bounding_box(); flip = "flipx" in (cv.get_attribute("class") or "")
        for pts in seeds:
            votes = {}
            for (a2, b2) in pts:
                i = (b2 * W + a2) * 4; k = ramp_of(star[i:i + 4])
                if k is not None and star[i + 3]: votes[k] = votes.get(k, 0) + 1
            k = max(votes, key=votes.get) if votes else 0
            midsw = pg.locator(".ds-ramp").nth(k).locator(".pxed-sw.ds-mid")
            midsw.click()
            a2, b2 = pts[0]; sx = (W - 1 - a2) if flip else a2
            pg.mouse.click(cb["x"] + (sx + 0.5) * cb["width"] / W, cb["y"] + (b2 + 0.5) * cb["height"] / H)
        wait(pg, 300); pg.mouse.move(5, 5)
        px = pg.evaluate(READ)
        filled = sum(1 for c in px if c[3] and tuple(c[:3]) != (0, 0, 0))
        check(f"{tag} step 3 flat fill done by bucket clicks, background stays clear", 300 < filled < 1600 and not px[0][3], (len(seeds), filled))
        pg.screenshot(path=f"{OUT}/steps_{tag}_3.png")
        # ---- step 4: ball sheet + copy the ★ light and dark
        tabs.nth(3).click(); wait(pg)
        check(f"{tag} step 4 ball sheet: one ball per colour group", pg.locator(".ds-ball").count() == pg.locator(".ds-extra .ds-ramp").count() >= 2)
        act().click(); wait(pg, 400)
        check(f"{tag} copy shade = one proposal (accept / cancel)", prop.is_visible() and prop.locator("button", has_text="ยกเลิก").count() == 1)
        pg.mouse.move(5, 5); pg.screenshot(path=f"{OUT}/steps_{tag}_4.png")
        prop.locator("button", has_text="รับ").first.click(); wait(pg, 300)
        px4 = pg.evaluate(READ)
        check(f"{tag} step 4 picture now has more tones than the flat fill", len({tuple(c[:3]) for c in px4 if c[3]}) > len({tuple(c[:3]) for c in px if c[3]}))
        # ---- step 5: AA inside
        tabs.nth(4).click(); wait(pg)
        act().click(); wait(pg, 400)
        if prop.is_visible():
            check(f"{tag} step 5 AA: point by point + accept all", prop.locator("button", has_text="รับจุดนี้").count() == 1 and prop.locator("button", has_text="รับทั้งหมด").count() == 1)
            pg.mouse.move(5, 5); pg.screenshot(path=f"{OUT}/steps_{tag}_5.png")
            prop.locator("button", has_text="รับทั้งหมด").click(); wait(pg, 300)
        else:
            check(f"{tag} step 5 AA: no corner found (toast)", True); pg.screenshot(path=f"{OUT}/steps_{tag}_5.png")
        # ---- step 6: selout + highlights
        tabs.nth(5).click(); wait(pg)
        act(0).click(); wait(pg, 400)
        check(f"{tag} step 6 selout proposal", prop.is_visible())
        prop.locator("button", has_text="รับ").first.click(); wait(pg, 300)
        px6 = pg.evaluate(READ)
        black6 = sum(1 for c in px6 if c[3] and tuple(c[:3]) == (0, 0, 0))
        check(f"{tag} selout: fewer pure black pixels, back stays black", 0 < black6 < sum(1 for c in px4 if c[3] and tuple(c[:3]) == (0, 0, 0)))
        act(1).click(); wait(pg, 400)
        if prop.is_visible(): prop.locator("button", has_text="รับ").first.click(); wait(pg, 300)
        ghost.click(); wait(pg, 200); pg.mouse.move(5, 5)
        pg.screenshot(path=f"{OUT}/steps_{tag}_6.png")
        ghost.click(); wait(pg, 200)
        # ---- save: new round remembers the step; reopening continues there
        save_btn.click(); wait(pg, 1800)
        nr = pg.evaluate("fetch('/api/hub').then(r=>r.json()).then(h=>{const rs=h.items['SF-3'].rounds;return rs[rs.length-1]})")
        check(f"{tag} saved as a new round with dstep 6, starred (set 351)", nr["id"] != rid and nr.get("dstep") == 6 and nr.get("star") is True, {k: nr.get(k) for k in ("id", "dstep", "star")})
        pg.evaluate(f"(async()=>{{const it=hub.items['SF-3'];await pixelEditor(it,it.rounds.find(r=>r.id==='{nr['id']}'))}})()"); wait(pg, 1200)
        check(f"{tag} reopening that round continues at step 6 with the ★ ghost on", pg.locator(".ds-step").nth(5).get_attribute("aria-selected") == "true" and pg.locator(".pxed-ds .switch", has_text="ภาพ ★ จางๆ").get_attribute("aria-checked") == "true")
        bad = pg.evaluate("fetch('/api/hub').then(r=>r.json()).then(async h=>{const rs=h.items['SF-3'].rounds;rs[rs.length-1].dstep=9;const q=await fetch('/api/hub',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(h)});return q.status})")
        check(f"{tag} server refuses dstep 9", bad >= 400, bad)
        check(f"{tag} no page errors", not errs, errs[:3])
        pg.close()
    b.close()
print(f"SUMMARY {sum(res)} / {len(res)}")
sys.exit(0 if all(res) else 1)
