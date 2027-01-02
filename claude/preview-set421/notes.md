# Set 421 notes: hub tab "ไอเทม" grouped by tribe

**State (2 Jan 2027):** built and tested in one chat (Relay line = sha, gate). Picture: r1-1600.jpg (one tribe shown alone).

## Owner's answers (buttons, 2 Jan)
- **A1** the 40 runes without a tribe in the game are sorted by the tribe's style: steel = armour + HP 10, fire 3, storm 3, wind = extra hits 4, spirit = heal + cooldown 7, demon = attack 8, กลาง 18 (money, shop, the rest).
- **B1** one button per tribe + the owner moves a rune himself on its card.
- **C1** the groups by effect stay, one switch "ตามเผ่า / ตามผล", opens by tribe.
- **D1** inside a tribe: common, rare, legend.
- He allowed the hub restart himself (2 Jan, in chat).

## How it works
- `tribes` in tools/asset-hub/runelist.json = the default group; his own move = `tribe` in art/hub/runes/latest.json ("" = default). README "Rune objects tab", line "Groups".
- **For sorting in the hub only, not a game rule.** Only 13 runes name a tribe in the game (F1 F2 F3 F6 C1 C6, D1 to D6, T8 = any). The `tribe` field of the other 40 in game.json is an unused default (เหล็กกล้า): never read it as their tribe.
- A moved card goes to its new heading at once, the page stays where it is, the message says where it went. The numbers on both button rows count together.

## Claude's own calls (tell him, he may change them)
Name "กลาง" for the rest · "กลุ่มเผ่า" on the card · which rune goes to which tribe was shown to him as a table before he picked A1.

## Left
- His notes so far on T3, T4 and U8: "ดูแล้วไม่สื่อ" (the picture does not tell the effect). They go with the "วาดใหม่" list when he says the sorting is done (claude/preview-set420/notes.md "Left" step 6).
