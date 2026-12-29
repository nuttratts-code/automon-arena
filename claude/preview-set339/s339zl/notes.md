# set 339zl (21 Dec 2026, PC) — owner OK on 339zk + find-cause "shop cards draw above popups"
## Owner's answers
- **A1:** the 4 old popups in the gold frame + gold inner buttons (C2) + soft shadow (339zk sheets 2–5) = OK.
- **B1:** Claude's own 339zk calls are accepted: buttons get L1 whatever their height (rune rows 102 px) · hover ×1.12 / pressed ×0.9 / disabled ×0.6 · popup frames keep the fade recipe (as the result card).
- **C1:** find the cause now · **D1:** fix it in s342h/g + shoot · **E1:** record here.
## Cause (evidence)
- The 3D shop cards set `c3.z_index = 1` (2 when hovered / picked): s342h/g scripts/ui/shop_card3d.gd:145 and :168.
- The popup (pop.gd) is added after prep in app.gd:167 ("above every screen") but keeps z_index 0. Godot sorts by z_index first, tree order only inside the same z, so the cards (z 1–2) drew over the popup and its dim veil.
- Same class of bug as the pause menu, fixed for that menu only in s347 r5 D1 (app.gd:188 `sysm.z_index = CANVAS_ITEM_Z_MAX`).
## Fix (s342h/g only, sample folder, not git)
app.gd, the line after `add_child(pop)`: `pop.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 1` — over cards (1–2), sell hint (5), merge fx (20); the pause menu (MAX) stays on top.
## Check
- 1920×1080 TH, s339zk_shot.gd pass 2 with the 339zk plates: exit 0, 6 shots, 0 SCRIPT ERROR / MISS.
- s339zl-1-pop-z.png: runes + legend popups before | after — the top edge and the title "สัญลักษณ์ในเกม" are whole now; the cards outside the popup now sit under the dim veil like the rest of the screen ✓.
- regression test: ไม่ได้ตรวจ (s342h/g is a sample folder; the check is the shot). 1600×900 + EN: ไม่ได้ตรวจ (same code path).
## Elsewhere
- r38port: shop_card3d.gd:75 `c3.z_index = 1`, pop has no z → most likely the same bug (not run). Carry this one line at the port (step 8).
- main: no 3D shop cards → not affected.
## Next (339zm)
Popups + strip look closed (A1 B1, strip ข L1). Port on the owner's order → r38port step 8 (carry rule R + L1 + the pop z line) → step 9 merge. Rule R + L1 → claude/ui-patterns.md at the port.
