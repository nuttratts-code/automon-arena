# set 339ze (21 Dec 2026, PC) — shop panel matched to the popup look (samples only, s342h/g untouched)
Continues ../s339zd/notes.md "Next" 1. Owner's paste-message picked K2 M1 N1 P1 Q1 and confirmed both clashes (gold master frame out, band under round / trophy / heart) for the SAMPLE. Asked A (odds strip) + B (which popup): "ทำตัวอย่างมาก่อน" → both of each rendered.
Sheets (1920, now above / new below): s339ze-1-shop-{th,en}.png lives popup · s339ze-2-odds.png now / A1 / A2 ×1.6 · s339ze-3-band.png ×1.5 · s339ze-4-window-{th,en}.png give-up window. 1600 rendered + viewed, not stored.
## How each piece is made
- N1 P1 panel: the 339zc tip recipe as is (LINE + BODYC, 2 px dark stroke, 1.6 px line, #141d25 → #080d12, 97 %), same outer edges and cut as the old gold plate (1920: 136,23–1784,255, cut 26), baked at 1:1 per size; shadow 0/5/16 55 %.
- A1 = odds strip border + the 2 small dividers in slate #6d8798 (same line shape, recoloured); A2 = they stay gold. Strip body, gems, numbers untouched in both.
- Q1 band: #080d12 at 66 %, from the screen's left edge, centred on the two dividers (16 px over and under), soft 12 px edges, fades to 0 at the first bench card's painted edge. No outline. The old dark corner (E4Fade) stays under it.
- K2: TH 1920 cards do not move (enough room at round 6), TH 1600 10 px left, EN 2 px right; same numbers as the 339zd log.
- M1 is on the battle result screen, not visible in these sheets.
- EN words "Next round", "Reroll", "Fight", "Bench" = sample text (ui_en.json lacks them).
## Seen, not touched
- Give-up window keeps its picked soft gold edge, though N1's reason is "gold = can be pressed" → open question C for the owner if it bothers.
- Lives popup bottom edge covers the top of ROUND's row spacing closely (10 px gap to the heart, as designed in 339zc).
## Checks
4 runs (1600x900, 1920x1080 = real 1920x1061; TH + EN), 0 SCRIPT ERROR · corners viewed ×4 ✓ · design-critique ไม่ได้ตรวจ (not in this session) · tell count ไม่ได้ตรวจ · phone sizes not checked.
## Rebuild
run.sh (paths = that session's scratch, edit S) once for the rects → `python s339ze_sheet.py <root> <s342h/g> <out> bake` → run.sh → same with `sheet`. PS339 = claude/preview-set339 when run from elsewhere.
## Owner, round 2 (21 Dec) — NEW FRAME RULE (rule R)
"ถ้าในกรอบมีอะไรให้กดได้ เช่น ปุ่มต่างๆ ใช้ขอบทอง ถ้าไม่มี ใช้ขอบเงิน": a frame that holds anything to press (buttons) = GOLD border · a frame with nothing to press = SILVER border. Given at 226k tokens → recorded only, nothing drawn.
Claude's reading (NOT confirmed):
- Replaces N1's reason "gold = the button itself": the shop panel holds Reroll + Lock → its frame goes back to GOLD (N1 frame dropped; P1 body, Q1 band, K2, M1 stay).
- Give-up window (2 buttons) = gold, as picked · lives popup and Fight message = silver (today's cool line #cfe3ee).
- Reroll, Lock, Fight keep their own gold.
Unsure → ask before drawing:
- C which gold on the shop panel: C1 (recommended) the popup window's thin gold (#ffdf8c light on cut + top + left, dark outer stroke), so shop and window are one family · C2 the old 2-layer gold plate.
- D odds strip: no visible button, but the scene node ShopOdds is a Button with a tooltip. D1 (recommended) silver (= A1) · D2 gold (= A2). Dividers inside the panel follow the panel's frame.
- E cards: border colour = rarity (TFT rule) although they can be pressed. E1 (recommended) exception, stay as they are · E2 follow the rule.
- F reach: other screens (tribe strip, detail panel, pause menu, result) → F1 (recommended) list them against the rule, change later in one batch · F2 now.
## Next (339zf)
1. Ask C D E F, then redraw the shop sheets with rule R (same scripts: s339ze_sheet.py PANEL line colours), TH + EN, 1920 + 1600.
2. Then the painted-pieces brief for popup plates + shop panel together (one GPT call, sample first). No port until the owner orders it. Rule R goes into claude/ui-patterns.md at the port (ui-preview 5c 4).
