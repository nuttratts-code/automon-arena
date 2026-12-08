# s339t (lock) (8 Dec, PC) — back to ONE whole-shop lock button that holds its state (sample s342h/g only · r38port untouched · values same · no gate/publish)

Owner first asked for a redesign of the s339s pick-mode flow (2–3 mocks), then mid-turn ordered instead:
"ล็อค = ล็อคทั้งร้านที่มีอยู่ขณะนั้น และปุ่มก็ค้างไว้แบบนั้นจนกว่าจะปลด". (Folder name s339t-lock: "339t" was already used by the tribes rounds.)
Matches set 323 B1 (one button locks the whole shop) + set 325 C1 (ปลดล็อก). Replaces s339s A1 / B2-mode / D1 (pick mode, เสร็จ, faint padlock).
Owner picks: **A1** words ล็อก ↔ ปลดล็อก (EN Lock ↔ Unlock) · **B2** a bought slot refills UNLOCKED, button stays ปลดล็อก ·
**C2** while locked, reroll changes only the unlocked slots (= shop.gd refill rule, unchanged) · **D1** edit the sample game.

## Done (backups *.bak-s339t: prep.gd, ui_en.json)
- prep.gd `_lock_press`: off → lock every shop card + `lock_run = app.P` · on → unlock every card + `lock_run = null`.
  `lock_on()` = `is_same(lock_run, app.P)` → the button's own state, not the cards' (ends with the run). `_lock_look` reads it:
  closed padlock + ปลดล็อก / open padlock + ล็อก. Pick-mode code left inert (`lock_pick` stays false; s339s shop_card / slot_cell hooks no-op).
- ui_en.json: `unlock` = Unlock (was missing → fell back to Thai).
- Kept: s339r M3 locked-card look · s339q R1 reroll off when every slot holds a locked card · s339s B2 no lock button on the card.

## Checked (probe tools/card3d_test/s339t_lock.gd, REAL mouse clicks, seed 4242, 1600×900)
none (ล็อก) → press: 5/5 locked, ปลดล็อก, reroll off → tap card opens it → buy slot 2: empty slot, ปลดล็อก, reroll on →
reroll ×2: only slot 2 changes, unlocked; others stay locked; button stays ปลดล็อก → press: all unlocked, ล็อก → reroll: whole shop new →
press: new shop all locked. Sheet s339t-1600-flow.png. 1920 not run (owner: sample round).

## Port notes (not done here)
- Sample keeps the button state only in memory: a resumed run (save → load) starts with the button off. Real port = a run-state field
  (save format → ripple check).
- New round not clicked in the probe; shop.gd keeps locked cards on a new round (s339s), `lock_run` is the same P → button stays.
- Open for owner: lock button on the card detail stays removed (s339s B2) — bring back? A per-card lock would make "ปลดล็อก" with mixed cards normal.
