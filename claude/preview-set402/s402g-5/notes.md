# set 402g, spot 5 (22 Dec 2026, PC) — symbols popup (legend): now / A1 / A2. Samples only, s342h/g and game code untouched
**PICKED A1 (owner, 22 Dec: "เลือกไอคอนและกรอบจริง").** Not ported; when = open question 2 of section L.
Claude's own calls inside A1, not commented on by the owner: rarity name white under the card · mini cards without name / price / chips · EN words and tribe names · stars line without a place.
Sheets: s402g-5-compare.png = 3 variants side by side, TH over EN (x0.72) · s402g-5-pop-{th,en}.png = 1:1 (1920x1080).
Base = popup of s339zk (gold frame, L1 button, soft shadow), dark theme, newest sample s342h/g. Mini cards of A1 use the spot 1 pick (s402d-1/frames, darker footers); the screen behind does not.
## Variants
- now = popups.gd:547 as it is.
- A1 = the card's own tribe icons (glyphol_*, each cut to its ink, 22 high = the old shapes' height) · the real shop card scene at its own size (98x84, frame 92x80), no name / price / chips, rarity name under it · corrected text. Same five creatures as now (first of each rarity, all Steel).
- A2 = old pictures, corrected text only.
## Placement
Left edge of the first icon, first card and rarity name = the text's left edge · cards 108 apart (row 530 of 532) · gaps between the rows = the popup's own.
## Text (corrected against the game)
- Merge: shop-merge-rules S-3 = drag onto the same kind + same level, 3 needed, NOT automatic (shop.gd move() agrees). Old text said "automatic".
- Stars: level 1 shows no stars on cards or board (old text: "★ level 1", "under the picture"); place dropped, because it differs: bench card = top right, board = above the stat chips.
- Tribe, A2: icons on cards are WHITE, so a shape cannot be matched to its icon by words; only the colour matches (= the card background). The A2 pictures also still put a star on level 1 and no frame on common.
- EN = sample wording and sample tribe names (Steel, Fire, Lightning, Wind, Spirit, Fiend): the game has none.
## Where the old tribe shapes still show (s342h/g, read in code, not played)
- Show: name screen (name_screen.gd:34) and continue screen (resume.gd:36) as decoration · rune offer's tribe choice (rune_offer.gd:211) · tribe list popup (popups.gd:346, via "back" on a tribe page) · enemy mini board in the enemy popup, only with the scouting rune (unit_view badge, popups.gd:508) · run-end top damage dealer (unit_view badge, run_end.gd:292) · this popup.
- Do not show: unit_card (never filled, kept off screen, prep.gd:1198) · live pane in battle (battle.gd _show_live hides it) · board foot marks (FLOOR_MARKS false) · drag preview (only its fallback).
- After A1 these screens would still use shapes nothing explains; swapping them to the icons = a separate job.
## Findings for the owner
- In s342h/g the popup has NO button: LegendBtn is visible = false and nothing else opens it (set 347 E1: "?" = shortcut to How to play, which is parked). r38port still has the button.
- "Temporary art: Dungeon Crawl Stone Soup" left as is in all variants, but every creature now has a hub picture (0 missing); art.json still carries tiles for runes. Not changed.
- A1 is 67 UI taller (426 of 480): fits TH + EN, little room left for more rows.
## Checks
6 runs (1920x1080, 1600x900, 844x390; TH + EN): 6 DONE, 0 SCRIPT ERROR, 0 MISS · x3 zoom of A1 TH at 1600x900 looked at: icons, frames, text sharp, left edges in line · 844x390 A1 TH looked at: fits, no scroll · hint text contrast 7.2 · tells: 1 (dots in the star line, was there before) · genre check: board covered by the popup as before, close button size unchanged · design-critique ไม่ได้ตรวจ (skill not in this session) · light theme not in scope.
## Rebuild
Folder S: s402g5_shot.gd (from .gd.txt), run.sh (edit S), s402g5_sheet.py → `bash run.sh "" 1920x1080` → `PS339=<preview-set339> python <preview-set339>/s339zk/s339zk_sheet.py S <s342h/g> out bake` → `bash run.sh -2 1920x1080 1600x900` → `PS339=… python s402g5_sheet.py S <s342h/g> out sheet`.
