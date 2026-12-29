# set 402d, spot 1 (22 Dec 2026, PC) — card footer (name + price): now / A1 / A2. Samples only, s342h/g and game code untouched
Owner (buttons, 22 Dec): start = spot 1 of research-set402-tft.md section L · sample shop shows one card of each rarity (B1), not the base's 5 commons.
**PICKED A1 (owner, 22 Dec: "เข้มลงทั้งสามสี")** = frames/ here (3 pictures, no code), brown gold footer known before the pick. Later samples start from A1 footers. Not ported; when = open question 2 of section L.
Sheets: s402d-1-shop-{th,en}.png = whole panel 1:1 (1920x1080) · s402d-1-footer-zoom.png = footers x1.6, white price then red (gold too short).
Base = s339zh row S1 (panel C1, strip S1), dark theme. Shop = WY-1, PT-4, SF-5, WN-7, HL-8 (hub pictures and placements; not on the sample bench, so no sway or glow).
## Recipe (s402d_frames.py)
Darkened footers follow the BLUE footer column by column (luma 28 → 50 → 70), own hue kept; border, divider and cut corners untouched. Blue and purple files unchanged. Technique only (quiet footer for the cheapest card), no TFT art.
- A1 = common, green, gold · A2 = common only.
- Price contrast beside the number, white / red: common 3.5 / 1.2 → 9.5 / 3.4 · green 3.0 / 1.1 → 7.0 / 2.5 · gold 3.8 / 1.4 → 9.2 / 3.3 · blue 7.5 / 2.7 and purple 8.3 / 2.9 as before (dark outline not counted).
## Findings for the owner
- A1: the gold footer turns brown, so a legend looks less rich than purple; its gold border stays.
- A1: red on green is still the weakest (2.5). A2: red on green 1.1 and on gold 1.4 stay as now.
- The bench cards use the same frame files, so the pick changes them too (not in the crop).
## Checks
4 runs (1920x1080, 1600x900; TH + EN): 4 DONE, 0 SCRIPT ERROR · x3 zoom at both sizes: edges even; round one had a thin light line in the cut corner and stripes, fixed ✓ · tells: library §4 ไม่ได้ตรวจ again (only footer colour changed; 1 left in s339zh) · design-critique ไม่ได้ตรวจ (skill not in this session) · phone sizes ไม่ได้ตรวจ.
## Rebuild
Edit S in run.sh; copy <res>/plates from the s339zh bake; `python s402d_frames.py <s342h/g> frames` → s402d_shot.gd.txt as s402d_shot.gd → run.sh → `python s402d_sheet.py . out <IBMPlexSansThai-Bold.ttf> <s342h/g>`.
