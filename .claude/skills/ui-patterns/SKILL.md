---
name: ui-patterns
description: Design check against the pattern library (ดูเหมือน AI ทำ / ให้ดูมืออาชีพ / อ้างอิงเกมอื่น / ขอไอเดีย UI / เกมอื่นทำยังไง / หน้าผลจบ / ตรวจดีไซน์): references + three non-default decisions before a build, then count AI-made tells on the shot. Godot screens only, inside ui-preview / ui-work.
---
# UI patterns check (set 210 — user order: research similar games so designs stop looking AI-made)

> Rules: claude/ui-patterns.md — they win if anything differs (description trimmed set 219 A1).

Library: `claude/ui-patterns.md` (§0 where to look up other games' screens + how · §1 per-game notes · §1b–§1d screens actually seen · §2 DO · §3 DON'T · §4 AI tells + fixes · §5 this check · §6 open points · §7 hub/home + result screens · §8 idea mode · §9 usability + accessibility rules, walked at the genre check (D = HUD tiers, pops, reduced motion, text room, ✓/✗/ไม่ได้ตรวจ, colour-blind sims, acceptance list — set 363; E = states + controls, set 369b) · §5 H1–H20 review habits (set 369b) · §10 craft rules: light/value, colour, shape, Thai type, layout P, motion, pictures V, dark mode K, readability over 3D, hallmark clash decisions — L1 greyscale + R4 squint run at the tell count). Read only the sections the screen needs; never re-research a game that is already in §1/§7.

## Idea mode (V1.4 — owner order: the library is the UI knowledge hub)
When the owner says what they want changed on a screen (even loosely: "จืด", "อ่านยาก", "อยากให้น่าเล่น"), run library §8: name the problem → look in the library first → only if nothing fits, one look-up round in the §0 hubs → offer 2–3 ideas, each from a named real game, fitted to our look, with cost + a recommended one as A1/A2/A3 (on the owner's PC first ONE ChatGPT second opinion via Codex on the real shot — CLAUDE.md "Ideas" row, claude/workflow/chatgpt.md) → then ui-preview or ui-work. Never copy art/frames/fonts; never store reference pictures in the repo.

**Never copy** another game's names, art, icons, frames, fonts, texts or an exact screen (CLAUDE.md scope). Ideas used by 3+ games are genre conventions; a look owned by one game is not.

## Before drawing (sample or real build)
1. Say the screen's one job and its one main action + the screen brief (library §5 step 1, set 363): "arrives wanting to ___ · came from ___ · leaves to ___" and the state list (default · empty/first run · locked · can't afford · full · error, where each applies).
2. Pick 2 references from library §1 by name — one for layout, one for feel — and write: the idea taken · what is deliberately different.
3. Write three decisions that are NOT defaults for this screen (material, corner shape, how a key button looks as a game object, type pairing, where the light comes from…). Cannot name three → not ready; ask the owner or look at §2 again.
4. Evidence marks: a [K] or FF Resonance line that the design leans on → ask the owner for a screenshot of that game screen first (one question, in the set's first round).

## After the screenshot, before the owner sees it
5. **Tell count:** walk library §4 on the screenshot; list every tell found. 3 or more → fix first, except anything the owner picked (agreed list / notes.md / docs / Relay) — that one is never changed on Claude's own, ask A1/A2 (set 211 A1). A tell that stays needs a reason in one line.
6. **Genre check:** library §3 — board visible during shop/bench/info · main tap targets ≥ 44 px · tooltip not under the finger, not clipped, not over the next target · habit buttons in their fixed places · no finger work without a decision · library §9 walk incl. D6 colour-blind sims (deutan · protan · tritan) sent next to the greyscale shot, and D1 HUD tiers / D2 pops / D4 text room (+40 %) / D8 back · Esc · focus on open when the screen has them; tribe colours vs art-style §3 colour-blind pair table.
7. **One hand:** every icon/frame/sprite on the screen at the same pixel size and outline weight; anything from a different hand is named.
8. Report to the owner in Thai, one short block: references used · the three decisions · tells left + why · anything from §6 this screen touches (as A1/A2 if a choice is needed). Every check of steps 5–7 is ✓ / ✗ / ไม่ได้ตรวจ (+ why) — not checked never counts as a pass (library §9 D5).
9. **At ทำจริง:** write the acceptance list (library §9 D7, ≥ 5 owner-tickable lines) into notes.md.

## Keeping the library alive
- The owner sends a screenshot or says a game does X differently → fix that line, change [K] to [S: owner screenshot, date], bump the version.
- A new tell the owner points out ("this still looks AI") → add a row to §4 with the fix, same commit.
- New game to study → the owner orders it; one search round, add a §1 block with sources. No silent re-research.
