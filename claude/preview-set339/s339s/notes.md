# s339s (8 Dec, PC) — lock pick mode · locks + button survive reroll · 3D chips (sample s342h/g only · r38port untouched · values same · no gate/publish)

Owner order: "press ล็อก first, then pick which cards to lock; a reroll keeps those locks, the button too".
Clashes shown first (owner went ahead): set 323 r36h B1 (one button locks the whole shop) · set 325 step 8 C1 (all locked → ปลดล็อก) · s339q L3 (lock button as before, nothing added).
Owner picks: **A1** pick mode, tap many, press again to end · **B2** only through the mode (no card lock button, no card padlock tap) · **C1** any card locked → closed padlock + ล็อกอยู่ / Locked · **D1** mode = button sunk + เสร็จ / Done, open padlock faint on unlocked cards · **E1** refilled bought slot = unlocked · **F1** locks end only when the player taps them off · **G1** locked 3D card chips dim like the still card.

## Done (backups *.bak-s339s beside each file)
- prep.gd: `lock_pick` + `_lock_press` / `_lock_pick_set` / `_lock_sink` (holds the s339p press look, deferred after button_up) · `any_locked()` drives the button (was `lock_all_on`; `_lock_all` left unused) · `tapped()` in pick mode = `app.do_lock(i)` on shop cards, other taps ignored · Fight ends the mode · `_fill_shop` passes `lock_pick`.
- shop_card.gd `fill(..., pick)`: unlocked card in pick mode → LockBig shows icon_lock_open_s336t.png at alpha PICK_ALPHA 0.55 (Claude's pick) · last_fill[8] → card3d.gd / shop_card3d.gd pass it on.
- unit_card.gd: CardLock button removed (B2) · slot_cell.gd: no drag-buy from the shop in pick mode.
- ui_th.json g_lock_on ล็อกอยู่ · g_lock_done เสร็จ · ui_en.json lock Lock · g_lock_on Locked · g_lock_done Done.
- Game rule untouched: shop.gd refill already keeps locked cards on reroll + new round (E1 F1 = current rule).

## Checked (probe tools/card3d_test/s339s_pick.gd, REAL mouse clicks, seed 4242, 1600×900 + 1920×1061)
- none → press ล็อก (pick, เสร็จ) → tap 2 + 4 locked → tap 4 off / on → เสร็จ (ล็อกอยู่) → tap card 1 opens the card, CardLock absent → buy locked card 2 → reroll: card 4 still locked, button still ล็อกอยู่ (L4 gone) → press again = pick mode → Fight ends it. Same at both sizes. Sheets s339s-1600-flow.png · s339s-1920-flow.png.
- G1: measured, no change needed. HP plate green: locked still (48,109,55) · locked 3D hovered near the chips (45,102,52) · unlocked 3D (86,145,78). A chip-light shader switch was tried and taken out again: it changed the card by ≤ 2 % (cause not proven, HARD RULE 5). The s339r "3D chips stay bright" look did not reproduce (re-ran s339r_m3: flat 84,130,56 vs 3D 85,131,54). Sheet s339s-1600-chips3d.png.

## Seen, not changed (owner call)
- Pick-mode sink (1 unit + ×0.85) is subtle on the shot — the text เสร็จ carries the mode.
- Faint open padlock (alpha 0.55) is hard to see on pale cards (Bhameleon, Steerhino).
- Icon-only buttons (6–8 slots) hide LockText → pick mode shows only the sink there.
