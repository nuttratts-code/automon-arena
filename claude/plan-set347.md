# Set 347 — shop screen: missing system menus (pause menu · settings · give up · quit · help · hotkeys)

Opened 10 Dec 2026 (PC). Set 346 (runes → food) parked by the owner ("เรื่องอาหารพักไว้ก่อน").
Kind: SAMPLE loop (skill ui-preview), outside first (PIL mocks on a fresh shot of `automon-scratch/s342h/g`), no Godot code change, no gate/publish, values same.

## Research (chat, 10 Dec) — owner picks
- List: group 1 = pause menu (Esc + gear) · minimum settings · give up run · quit · group 2 = how to play (with the ? legend) · 3 hotkeys + key hints · version label in credits · group 3 later = title/hub screen, detailed settings (window size, VSync/FPS, text/UI size, sound when sound exists), creature book.
- ChatGPT second opinion (gpt-6.2-sol, ~6.7k tokens): same pause menu + gear top-right; defer window size/FPS/UI scale/hub/bug code; added: say "saved" on quit, Esc closes the topmost panel first, hotkeys off while typing.
- Fact: a fight's result is saved before the battle plays → leaving mid-fight keeps the result (app.gd save_run before _show_battle).
- **A1** sample group 1+2 · **B1** gear top-right, ⋯ removed · **C1** "give up run" (one modal confirm → run-end screen) replaces "new run, press twice" · **D1** hotkeys R reroll · F lock · Space fight (+ Esc) · **E1** keep "?" as a shortcut to How to play · **F1** pause menu = centred box, scene dimmed · **G1** round 1 = 4 mocks, How to play in round 2.
- Claude's calls (owner may change any round): gear icon = placeholder until the spot is OK'd, then a sample sheet before one GPT icon call (memory show-sample-before-gpt) · Quit has no confirm, a line "auto-saved" under the menu · floating HUD icons (runes 0, difficulty %) untouched.

## Steps
1. [x] Fresh 1600×900 shop shot from s342h/g (tools/s347/s347_shot.gd, closed shop, rest state).
2. [x] Round 1 PIL mocks (claude/preview-set347/r1/s347r1_mock.py, painted pieces only: m338 reroll/lock/info plates, no code-drawn lines): ① shop + gear + key hints ② pause menu TH + EN ③ settings ④ give-up confirm → ui-patterns before/after + design-critique → send.
3. [ ] Round 2+: owner edits · How to play page (rules + hotkey list + icon legend). r2 (chat 2): A1 key badges removed (keys still work) · B all 4 old icons (book/skull/notepad/gear) · C1 book → ปิ่นโต · D1 How to play = r3 → notes.md r2. **Chat 4: How to play PARKED by the owner.**
4. [ ] Gear (and any new) icon: sample sheet → owner edits → one GPT icon call (chatgpt.md "Icon sets"). r2: sheet ✓ · owner E1 F1 G1 ✓ · GPT call ✓ (2 attempts, 4 icons: ปิ่นโต · skull · notepad · gear) · waiting for the owner pick.
5. [ ] ทำจริง only on the owner's word (no port question, ui-preview 5c ①).
6. [x] **Owner order chat 4 (F1 G1 H1 I1):** build all agreed pieces in the sample s342h/g (Godot, sample only — not r38port, not main): gear · pause menu · settings · give-up · quit · 4 icons · hotkeys; How to play row hidden. Skill ui-preview (Godot sample round) + claude/workflow/gdscript.md; open the editor on s342h/g for the owner (rule 339u). Details notes.md "Chat 4". — **done r4 (chat 5, 11 Dec)**: notes.md "r4", 14 key checks ok.

Security: mocks use only our own painted pieces + fonts already in the sample (IBM Plex Sans Thai, OFL); GPT call sends only the shop shot + brief (chatgpt.md Safety).
