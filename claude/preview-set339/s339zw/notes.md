# set 339zw (22 Dec 2026, PC) — food offer page + card red built in s342h/g · sell text box samples
Continues ../s339zv/notes.md "Next (339zw)". Owner's picks there: card red only (no move) · R2 gold cards · W1 อาหาร · E1 fixes + English OK. Sell box: the owner left S1 / S2 / S3 open → all shown.

## 1 Built (test copy s339zp/g first, then s342h/g; both hold the same files now) — s339zw-1-built.png
Order: ../s339zv/apply.py → ../s339zv/apply_card.py → apply.py <game> [<game that already imported the 4 plates>]. s342h/g got the imported textures copied, no headless import beside the owner's open editor. Undo = *.bak-s339zw, then *.bak-s339zv.
- R2: `SKIN.card(panel, pad)` in pop_skin.gd (the button plate, open_seams), used by rune_offer.gd `_card` with pad 9.
- W1: 7 offer texts + m_offer_first in ui_th.json. English m_offer_first added: "Pick your free food first (or press "Take none")".
- Found and fixed while building:
  - The 4 painted plates (s339zm_btn, btn_s, pop_560, pop_780) had lost their mipmap setting: 339zv copied only the .png, r38port's .import has mipmaps on. Without it the gold lines were bright on one side and nearly gone on another at 844x390. On again: even lines everywhere; at 844x390 a little dimmer than the 339zv sample, at 1920 the same (200 of 737,000 pixels differ by > 40).
  - English "Pick, then choose a tribe" made its card 10 px wider than the other two (415 / 405 / 406). Side margin of the pick button 12 → 8 → 408 / 408 / 406, gaps 19 / 19.
- Checks: UI + project tests 39/39 in both games, 7 SCRIPT ERROR lines in the test log = the same 7 as in a run before the change. Shots: dark 1920 TH + EN, light 1366 TH + EN, dark 844x390 TH + EN, 667x375 TH, 0 SCRIPT ERROR. Pointer over a button lights it. x3 zoom of lines + corners.
- ไม่ได้ตรวจ: full gate · button held down · design-critique (skill not in this session) · the owner's running game (started before the change → press Play again).

## 2 Sell text box — s339zw-2-sell-box.png (samples only, nothing built)
A real drag (mouse events) held over the shop, boxes swapped at run time (s339zw_sell.gd.txt, sheet_sell.py + sheet_built.py).
- **S1** box left, its centre on the centre line of the Reroll / Lock column, height as now. Weak spot: a creature dragged far left still covers it.
- **S2** box in the middle, drawn over the creature. Always readable, covers the creature being sold.
- **S3 (advice)** = S1 + drawn over the creature. Straight up from bench or board never meets the box; far left it stays readable.
- Two faults of the old box, fixed in all three: the text was off centre (19 px left, 12 px right at 1920 → 16 / 17) · light theme: dark text on the dark box (TH.c("ink")).
- Checked: TH + EN, +3 / +12 / +30, dark 1920, light 1366, dark 844x390, 0 SCRIPT ERROR.
- Build: prep.gd `_sell_hint`: cc inside a MarginContainer, margin_right = plate width − 2 × (Reroll centre x − plate left) · both NineFrames grow_left = grow_right = 7.7 (was 9.4 / 6.0) · labels font_color = pop_skin.gd INK. S2 / S3: drag_card.gd z_index = CANVAS_ITEM_Z_MAX − 1, `_sell_plate` z_as_relative = false, z_index = CANVAS_ITEM_Z_MAX.

## Shots: two traps
- A minimised shot window draws nothing → one flat colour, no error in the log. run.sh starts it off the screen (`--position 6000,200`), the scripts set NO_FOCUS and restore a minimised window.
- A scripted drag needs `InputEventMouseMotion.relative`; without it Godot never starts the drag and the script waits for ever.

## Verdict: 1 and 2 COMPLETE WITH NOTES · 3 (windows) not started, chat at 279k
Claude's own calls (ask): pick button side margin 8 · mipmaps on · the English m_offer_first text · centred text + light theme colour in the sell box.

## Next (339zx)
1. Sell box: the owner's pick → test copy → UI + project tests → s342h/g → shot.
2. Windows page = pop.gd + popups.gd, 12 windows: shop · runes · rune · tribes · tribe · diff · replays · mx (780 wide) · legend · gloss · log · runcode. The look is picked (339zk sample; 339zo A1 dark plate in both themes, C1 tribe icons everywhere; set 402 spots 4 + 5) and built in r38port. Sample first, in the test copy:
   - pop.gd from r38port (24 lines differ): keep the sample's 339zt height guard + width-first line.
   - popups.gd from r38port: as_dark wrapper, SC.tribe_icon, RuneName colours, legend cards; keep the sample's RAR_EN + shop_close.
   - Look at: frame rule 339ze (rune / tribe rows are code-drawn boxes, gold when there is something to press) · English (only the shop window has it) · light theme.
   - Words to ask with it: runes window, runes_empty, diff_boss / diff_foe and the last-chance message (scripts/shop.gd:760) still say รูน, the offer page says อาหาร.
3. For the port: a node test compares ui_th.json with src/game/run → the 8 changed Thai texts need the same words there (or plan-set346 step for them).
