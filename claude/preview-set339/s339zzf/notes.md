# set 339zzf (23 Dec 2026, PC) — whole-game UI audit against TFT + tooltips · AUDIT DONE, NOTHING FIXED YET (chat hit 292k tokens)
Continues ../s339zze/notes.md. Picture: s339zzf-1-audit.png (current look / old-look windows / old-look screens).

## Owner's order (23 Dec)
"เช็คทุกจุดทุกหน้าทุกกรอบ … ดีไซน์ไหนยังไม่เข้ากับปัจจุบัน … เปรียบเทียบกับ TFT … ยึดดีไซน์มาจาก TFT ที่ได้มาเป็นหลัก … แก้ไอจุดคำอธิบายด้วย ไปศึกษามาว่าจุดไหนควรมี หรือไม่ต้องมี มันชี้ตรงไหนก็มีคำอธิบายไปหมด เหมือน AI ทำมาก … ให้สิทธิ์แก้ได้เต็มที่ แต่แยกไฟล์ Godot ตัวอย่าง"
- **A1** audit AND fix every page in one sample (one-page-at-a-time + the parked windows page are lifted for this job only).
- **B1** keep the core: gold frame = pressable / silver = not · two cut corners · 5 rarity colours · Fight without glow. Colour, ground, light, spacing, words, tooltips = free. Never: game values, creature art.
- **C1** bench cue = thin outline round the FREE slots, same light blue as the arena rings, no fog; a drop anywhere on the bench still adds (339zze A1 rule stays).
- **D1** one sonnet reader for the code: done, its table is below. Do not run it again.
- Full right to edit, so no per-round OK is needed; show before / after at the end.

## Folder (D:/GitHub/automon-scratch/s339zzf)
g = the sample to edit (copy of s342h/g; only the MCPRuntimeServer autoload line removed) · base = untouched copy for "before" shots · b_th = 56 before shots 1920x1061 TH dark · run.sh, sheet.py.
All windows and states in one run (56 s): `bash D:/GitHub/automon-scratch/s339zzf/run.sh res://tests/shots.gd D:/GitHub/automon-scratch/s339zzf/g th 1920x1061 <tag> --out D:/GitHub/automon-scratch/s339zzf/<dir> --dark`
Tests: ../s339zze/check.sh pattern with APPDATA = D:\GitHub\automon-scratch\s339zzf\appdata. New pictures need `--headless --import` first.

## Findings (shot = seen on a render · code = read in code)
| # | Where | Wrong now | TFT / our current look | Fix |
|---|---|---|---|---|
| 1 | All 12 windows (pop.gd) | flat teal box #1c2a33, thin blue line, 4 cut corners, grey scrollbar (shot) | dark plate, gold fade line, 2 cut corners (food offer, pause menu already) | port r38port pop.gd + popups.gd + pop_skin (owner picks 339zo A1 C1, 402 spots 4 + 5) |
| 2 | Tribe icons in tribes, tribe, legend, enemy, name, resume, run end | old square / triangle / circle shapes (shot) | white glyph icons of the cards | SC.tribe_icon; unit_view.gd badge top left as in r38port |
| 3 | Credits | BUG: shop + bench cards draw over the page (shot) | — | z_index = pop_skin Z in credits.gd + painted plate |
| 4 | Name + continue page | empty dark page, light-blue flat button, blue box (shot) | lobby = the world behind, one bright button | still of our arena behind + dark fade, PB.info plate, main button = fight_btn plate |
| 5 | Run end | third style: blue flat block, white underlines, small text lying on the picture, long red text (shot) | end screen = plates, own row, portraits | same places, PB plates; main = fight_btn; ids out of the text (pending 353d C1); red text shorter and quiet |
| 6 | Match details (mx) | round pills, blue boxes, very wide (shot) | tabs hang on the frame, active one lit | skin + no pills + SKIN tabs |
| 7 | Bench light while dragging | mint fog (bench_light.gd, TH ok) | cyan outline on legal cells, fill on the one under the pointer (research-set402 A2) | C1, design below |
| 8 | Green ring on a card / board tile on drop | TH "ok" green, code-drawn 4-cut box (slot_cell.gd:40) | cyan | cyan ring; merge = gold; painted, 2 cut corners |
| 9 | Message bar | full-width strip across the arena, 4 cut corners; "รายได้ +13 (รอบละ 13) · ร้านขึ้นเป็นระดับ 2" repeats the +13 float and Lv (shot) | one short centred plate, 0.2 s in / out | plate as wide as its text, red line when an error; drop the income text, keep the level-up |
| 10 | Text walls in windows | shop, runes, tribes, enemy explain how to click and drag (shot) | number tables, one sentence | texts below |
| 11 | รูน / อาหาร mixed | windows say รูน, offer + battle say อาหาร (shot) | — | อาหาร everywhere (owner C1, 23 Dec). In code texts too: scripts/runrunes.gd 168–201, 266, 408–410 |
| 12 | Battle clock + result chips | gold line but nothing to press (shot) | — | silver border (bake m338_lock_border to grey) |
| 13 | Battle unit panel | words ตี / ครั้ง / ไฟ / ฟ้า / เกราะ / ฮีล; the shop panel uses icons (shot) | icon + number | same icons (battle_team.gd ~1040–1200) |
| 14 | Hover boxes | plain Godot box, no shared look, 0.5 s (code) | opens above the thing, dark plate, thin line | tip_plate.gd for all that stay |
| 15 | English | 83 of 403 keys; หลัง / กลาง / หน้า on the floor, windows, run end, name, result, tribe names stay Thai (code) | — | floor labels + every key touched here; the rest = own job, wording is the owner's |
Good, leave: shop bar, cards, Fight, pause menu, food offer (its ground is the model), match result card, tribe rail, detail panel, side icons.
**No button opens these any more (code):** enemy (diff), symbols (legend), tribes list, glossary, replay list. They get the new plate for free; do not spend design time on them, ask the owner whether to drop them.

## Tooltips: rule = only what the screen does not already say
Sources: TFT hover = gold → income, streak → its gold, trait → effect ([esports.gg](https://esports.gg/news/teamfight-tactics/tft-tip-tuesday-how-to-utilize-the-ui-tools/)) · above the thing, never over the goods (research-set402 A2) · no tooltip that repeats a label, icon-only buttons yes ([SAP](https://www.sap.com/design-system/fiori-design-web/v1-151/foundations/best-practices/ui-elements/using-tooltips), [LogRocket](https://blog.logrocket.com/ux-design/designing-better-tooltips-improved-ux/), [Material](https://m3.material.io/components/tooltips/guidelines)). Read as search summaries, not whole pages.
| Spot | Now | Do |
|---|---|---|
| Reroll · Lock | repeat the word on the button | CUT (also scene lines 278, 403; prep.gd:454, 2543) |
| Odds strip | "โอกาสเจอ:" | CUT, a click opens the table |
| Gear | "เมนู" | CUT, everyone knows the icon |
| Tribe rail | "เผ่า" | CUT, a click opens the names |
| Battle speed · stop · ✕ | "แตะเพื่อเปลี่ยนความเร็ว 1× → 2× …", "⏸ หยุด" | CUT, first check that the speed is shown on the button |
| Food · Boss · Replay | one word, icon-only buttons | KEEP the name, small plate beside the icon |
| Gold | one long line | REWRITE: title "รอบหน้า +25", lines "ชนะ +2" and "เงินที่เหลือไม่ทบรอบ" |
| Wins · Lives | plate already | KEEP |
| ◆n worn food | can never show: mouse_filter = IGNORE (prep.gd:1743, 1793, battle.gd:592) | check whether the mark is drawn at all, then fix or delete |
Build: hover_tip.gd `attach(control, Callable → [icon or null, title, lines])`, tip_plate.gd must accept no icon; no tip during a drag.

## Texts (new keys start with g_, so the web text test stays quiet)
- Shop window = table: rows shop Lv now … +3, columns 5 rarities, current row lit. No how-to text. `SH.odds_at(lv)`, `SH.shop_levels()`.
- Food bag: title + rows, no paragraph · food page: ONE title with icon + rarity in its colour, no inner box repeating the name.
- Tribes: one line per row: icon, name, count, `2 / 4 / 6` with only the reached number bright.
- Enemy: three short lines ศัตรู / ชนะ / แพ้ + food odds in rarity colours; no "ไม่เห็นทีมศัตรู" line.
- Symbols: without the two credit lines (they are in Credits). Replays: no subtitle.

## C1 design (bench cards are a centred hand, not fixed slots)
Room = 508 units at 1920, card 99.1, pitch 102.7: 5 cards just fit, 6 overlap (step 81.8). Cards never move while something is held (owner, 10 Dec).
Free slots = 6 − n, drawn alternately right, left at the pitch; no room → tucked behind the end card up to the edge of the room; no room at all (n = 5) → a 5-unit edge peeks out right of the last card. So the number of outlines always equals the number of free slots. All free slots thin from the start of the drag, brighter with a faint fill while the pointer is over the bench. Painted texture from the card frame's outline (2 cut corners), no code lines. Not drawn or tested yet.

## Build order (tick when done)
- [ ] 1 windows + words (1, 2, 6, 10, 11) — base = r38port popups.gd, keep the sample's RAR_EN + shop_close, pop.gd's minimum_size_changed guard + width-first line; r38port ui_th has g_lg_tribe, g_lg_rar, g_lg_star, g_lg_merge
- [ ] 2 credits, name, continue, run end (3, 4, 5) — helpers: plate_bake.gd panel / button / skin; a plate behind a normal Button must be a child with show_behind_parent
- [ ] 3 tooltips (14) · 4 bench + rings (7, 8) · 5 message plate (9) · 6 battle (12, 13) · 7 English (15)
- [ ] 8 tests ui + project + credits · real mouse drag with 0–5 cards · shots 1920 + 1366, TH + EN · x3 zoom of every new plate · before / after sheet · open Godot on s339zzf/g

## Not checked in this round
Real-mouse play (the tour script sets each state by itself) · 1366x768 · English shots · hover states on a render · phone (owner: skip) · design-critique.
Claude's own calls (ask): none built yet.

## Verdict: audit COMPLETE WITH NOTES · fixes NOT STARTED
