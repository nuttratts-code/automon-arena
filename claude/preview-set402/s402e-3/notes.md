# set 402e, spot 3 (22 Dec 2026, PC) — reference text ("รอบหน้า +25" + 0 % odds): now / A1 / A2. Samples only, s342h/g and game code untouched
**PICKED A1 (owner, 22 Dec: "หรี่ทั้งสองอย่าง")** = next-round text + 0 % number and gem. Later samples start from it. Not ported; when = open question 2 of section L.
Sheets: s402e-3-shop-{th,en}.png = whole panel 1:1 (1920x1080) · s402e-3-text-zoom.png = x2, per variant: TH gold line · strip at Lv.6 · EN gold line · strip at Lv.1 (four 0 %).
Base = s402d-1 (spot 1 pick A1 footers in every row), dark theme, same five cards.
## Recipe (mk.py; runtime colour overrides, no picture changed)
Own hue kept, all channels x k until the contrast on the plate (28,40,49) hits the target; place, size and slot width unchanged.
- A1 = next-round text (237,224,194) → (164,155,134) + every 0 % · A2 = every 0 % only.
- 0 % number → contrast 4.5 (purple 158,127,190 · gold 164,137,66 · green 93,154,103 · blue 102,143,193 · common 129,142,150); its gem x 0.5, else the bright gem still pulls the eye. A slot lights up again once its % is above 0.
- Contrast measured on the 1920 shot, now → dim: next round 11.2 → 5.3 · purple 0 % 6.6 → 4.2 · gold 0 % 9.8 → 4.7 · grey 40 % stays 6.8.
## Findings for the owner
- 0 % is not made grey: the common rarity's own number is grey, the two would look the same.
- A1: "รอบหน้า +25" becomes quieter than Lv.6 and 40 %; the money number is the only bright text on that line.
- Purple 0 % is a little under the 4.5 aim (4.2), because the strip lets the scene through.
## Checks
4 runs (1920x1080, 1600x900; TH + EN): 4 DONE, 0 SCRIPT ERROR · x3 zoom at 1600x900: text edges clean · pixel diff now vs A1 / A2: only the text and the 0 % slots change · tells: library §4 ไม่ได้ตรวจ (only text colour changed) · design-critique ไม่ได้ตรวจ (skill not in this session) · phone sizes ไม่ได้ตรวจ · light theme not in scope.
## Rebuild
Folder S: copy <res>/plates from the s339zh bake + ../s402d-1/frames; `python mk.py ../s402d-1/s402d_shot.gd.txt S/s402e_shot.gd` → edit S in run.sh → run.sh → `python s402e_sheet.py . out <IBMPlexSansThai-Bold.ttf>`.
