# set 339zc (21 Dec 2026, PC) — popup mix = frame of B + display of C (samples only, s342h/g untouched)
Continues ../s339zb/notes.md. Owner picks: E1 no lighter header zone · F1 the cuts keep B's light, the icon alone tells the kind · G1 Give up = red text on the dark plate, Cancel = blue plate.
Sheets: s339zc-1-mix.png (TH left, EN right, x1.5) · s339zc-zoom.png (x4) · s339zc-2-restslot.png. Full screens 1920 + 1600 are rendered by the script, not stored.
## What is drawn
- Frame (B): body #141d25 → #080d12, 2 px dark outer stroke, light on cut + top + left edge fading out; cool white line on message + tip (read only), gold on the window (asks for a press); shadows as 339zb. Cuts 15 / 17 / 24 px.
- Display (C): icon at the left, title + text left-aligned beside it, message as wide as its text, two equal buttons.
- Placement: as 339zb (message centred on Fight, 10 px above · tip 10 px above the heart, 10 px off the first bench card · window centred where today's is). New: side padding the same left and right (20 message + tip, 32 window), so the window icon and the first button share one left edge.
- Fight button drawn at 100 % (339z pick).
## Checks
- Fresh shots of s342h/g 21 Dec, rects unchanged. TH + EN at 1920 + 1600 all viewed: no clipping or overlap with cards ✓
- Tells 0 needing a fix (dark panel + light edge = owner's pick) · zoom x4 ✓ · design-critique skill ไม่ได้ตรวจ (not in this session).
- Contrast: title 13.1, body 8.1, Cancel 6.2, warning icon 4.4, Give up text 4.8 (worst spot).
## Owner, round 2 (21 Dec)
- H2: Give up text = lighter red #ff918c (icons stay #eb6064). Rule: colour-blind checks removed for good (ui-patterns D6, ui-patterns skill, art-style §3 pair table).
## Rest-slot warning (339z D1)
- Same message plate, centred on the Fight button, 10 px above; Fight stays black; nothing shown before the press. The slot's own "ช่องพัก" label + ring stay (339za C1).
- Full board + 1 unit on the slot, TH 1920 sheet + EN 1600 full screen viewed ✓; EN text = "Move the extra unit first" (339z). TH 1920 full screen + zoom not viewed.
- J: owner picked J1 (21 Dec), text stays. J1 today's text "ย้ายตัวออกจากช่องพักก่อน" = 387 px, 23 px wider than the button each side, 9 px off the screen edge (recommended: says what to do) · J2 "ช่องพักยังไม่ว่าง" = 262 px, new text, inside the button width (EN then needs a short text too).
- Port note: btn_fight.disabled = true with a unit on the slot (prep.gd:1557), so a press does nothing today; the port must let the press through (_on_fight already stops the fight) to show the message.
## Seen, not touched
- EN shots still show Thai labels (รอบ, รอบหน้า, สุ่มใหม่, ม้านั่ง) in the sample; cause not looked for (sample game or only this shot script's language switch).
## Rebuild
../s339zb/s339zb_base.gd.txt (folders b1920x1080, b1600x900) and s339zc_xs_base.gd.txt (folders x1920x1080, x1600x900) as .gd, both sizes in parallel → `python s339zc_mock.py <shots root> <s342h/g> <out>` · `python s339zc_xs.py` same arguments.
## Next (339zd)
1. Popup design + texts are all picked (E1 F1 G1 H2 J1).
2. Lives number near the first bench card · battle result button corners (outside samples).
3. Painted-pieces brief for the popup plates. No port until the owner orders it.
