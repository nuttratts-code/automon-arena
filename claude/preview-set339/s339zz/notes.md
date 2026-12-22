# set 339zz (22 Dec 2026, PC) — bought shop slot: no line, a paw · BUILT in the sample game, waits for the owner's look
Continues ../s339zy/notes.md. Pictures: s339zz-1-samples.png (4 paws x 2 floors) · s339zz-2-icons.png (next to the game's icons) · s339zz-3-built.png.

## Owner (22 Dec, buttons)
- **C1** sell box of 339zy = OK, closed. **D1** stat chips over the feet stay as they are, closed.
- **A1** the change is for bought slots, all the time (until reroll / next round), not only while a card is dragged to sell.
- Paw: **"3 ข แต่เอาสี แบบ 1"** = claw shape with dark outline · dark floor kept · colour = the quiet slate two-tone of sample 1. The line goes.
- Replaces: set 325 A1 (bought slot = empty dark frame) and 339zr B1 (its line colour in the light theme). No game rule changed.

## Claude's own calls (owner may change them)
Paw height 44 % of the slot (= the sample) · split line just under the outer toes · the dark outline of sample 3 kept (hardly visible on the dark floor).

## The paw (own drawing, no outside picture) — paw.py
- Shape family = tribe glyphs (sharp tips, dark outline). Colour = #4A6574 top / #344C5A bottom, one flat split just under the outer toes (like icon_lock / heart / trophy).
- Game picture `data/ui_shop/s339zz_paw.png` 187x168, mipmaps on: 4.5 px per UI unit, drawn 37.4 UI high = 44 % of the slot. Placement rule: on the slot's centre, both ways (measured 0.0 / 0.0).

## Built (s339zp/g and s342h/g, the same files)
- prep.gd `_fill_shop`: floor = the old box without its border (same size) + TextureRect "Paw". The slot no longer reads tone.json `arena-line`.
- test_ui.gd `test_prep_set213_parts`: a bought slot has the paw, on the centre, and no line.
Rebuild: ../s339zy/apply.py → paw.py <work dir> → test copy: picture into data/ui_shop, --import, mipmaps/generate=true, --import, apply.py <game> → apply.py <game 2> <game 1>. Undo = *.bak-s339zz.

## Checked
- New test on the old prep.gd: FAIL 1/39 (the guard catches it) · on the new one: PASS 39/39 in both games, 7 SCRIPT ERROR lines as before.
- Real mouse, 0 SCRIPT ERROR: buy 2 cards → 2 paws · lift a bench unit → sell zone (paw dims with the shop) → back, nothing sold · click Reroll → 5 cards, no paw left. s339zp/g 1920 EN dark + 1366 TH light · s342h/g 1920 TH dark. Zoom of the paw at both sizes: clean edge, even split.

## Not checked
Phone sizes (owner: skip) · full gate (sample folder) · critique (skill not in this session) · the owner's own editor run.

## Shots trap
The bench shows only filled places, centred, and moves after every buy; a hidden free place keeps its old position, so a scripted drop on it can land on a unit (toast "ซื้อลงช่องที่มีตัวอยู่ไม่ได้", same in the old build). Drop just right of the last unit.

## Port note
Carry picture + prep.gd + test with the port · a row for the paw in art/PROVENANCE.csv (own work, drawn by Claude's script) and data/ui_shop/README.md.

## Verdict: COMPLETE WITH NOTES — waits for the owner's look

## Next
After the owner's OK: windows page = ../s339zw/notes.md "Next (339zx)" points 2 + 3 (pop.gd + popups.gd, 12 windows, sample first).
