# set 402f, spot 4 (22 Dec 2026, PC) — rune popup rows (name + rarity): now / A1 / A2. Samples only, s342h/g and game code untouched
**PICKED A1 (owner, 22 Dec: "ระดับเป็นสีของมัน")** = rarity word in the rune-card colours. Not ported; when = open question 2 of section L.
Sheets: s402f-4-pop-{th,en}.png = whole popup 1:1 (1920x1080) · s402f-4-rows-zoom.png = rows x2, TH | EN.
Base = popup of s339zk (gold frame, gold L1 buttons, soft shadow; OK'd 339zl A1 B1), dark theme, with the 339zl z fix (popup over the cards). The screen behind the dim veil is the s339zk prep screen, not the spot 1 + 3 picks.
Rows: T1 common x2 · T3 rare · X2 legend, worn · S8 common, not worn (red line), so all three rarities and all sub-lines show.
## Variants
- now = name + rarity in one white bold label (popups.gd:198) · A1 = rarity in its own colour, the rule of the rune card (popups.gd:237): common grey #9aa9b3, rare blue #7fb2f0, legend gold #f0c860 · A2 = rarity always grey #9aa9b3.
- Place, size (14) and weight unchanged; two labels, the gap = the old space.
## Measured (1920)
- Contrast of the rarity word on its row: grey 6.2–6.5 · blue 6.8–6.9 · gold 9.4–9.8.
- Pixel diff against now: only the rarity word changes, 0 px elsewhere in the popup.
## Findings for the owner
- Common looks the same in A1 and A2 (its own colour IS grey). They differ on rare and legend only.
- A1 legend gold = exactly the money colour (dark r-legend = gold = #f0c860), and near the gold row frames.
- Already there, all three variants: the top tone mark of "ร่ำรวย" touches the row's top line (two text lines are taller than the 46-high row's inner space). Not changed.
- The English texts of this popup are sample wording: the game has none (ui_en.json lacks them; rune names wait for set 346). ui_en.json calls runes "food" in b_runes / b_runes_full, this sample says "runes" as the Thai popup does.
## Checks
4 runs (1920x1080, 1600x900; TH + EN): 4 DONE, 0 SCRIPT ERROR, 0 MISS · x3 zoom at 1600x900 looked at · tells: library §4 ไม่ได้ตรวจ (only text colour changed) · design-critique ไม่ได้ตรวจ (skill not in this session) · phone sizes ไม่ได้ตรวจ · light theme not in scope.
## Rebuild
Folder S: s402f4_shot.gd (from .gd.txt), run.sh (edit S), s402f4_sheet.py → `bash run.sh "" 1920x1080` → `PS339=<preview-set339> python <preview-set339>/s339zk/s339zk_sheet.py S <s342h/g> out bake` → `bash run.sh -2 1920x1080 1600x900` → `PS339=… python s402f4_sheet.py S <s342h/g> out sheet`.
