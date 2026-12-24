# workflow · replies, choices and buttons

V1.1 · 16 Dec 2026 (set 368b: + "Check results" ✓ / ✗ / ไม่ได้ตรวจ) · V1.0 · 8 Nov 2026 (set 139: moved out of CLAUDE.md, content unchanged — user rule 8 Nov set 136). Open before asking the user to pick between options, or before guiding the user through a tool.

## Replies
- Work the user does in tools (Balance Room, game page): name the tool, one step at a time, wait for "done".
- "Why / how should" questions = short answer, change nothing until told.
- Characters as ID+name, e.g. PL-2 (name). Rules: C- combat · T- tribe · S- shop.

## Check results: ✓ / ✗ / ไม่ได้ตรวจ (set 368b, owner pick 1a — idea from Donchitos CCGS, MIT, rule skill-authoring; ideas only)
The one full statement; skills point here (ui-patterns §9 D5 says the same for screens).
- **Three results, never two.** Every check a skill reports (test, gate, Godot run, hub suite, CI, screen, compliance point, data source) is ✓ / ✗ / `ไม่ได้ตรวจ (<why>)`. "Could not look" and "looked, found nothing" need different fixes (access or input vs work), so they never share a word.
- **Rank:** ✗ first (a known problem is the most useful line) · then ไม่ได้ตรวจ · then ✓. One ไม่ได้ตรวจ in a check's scope makes the overall result "not proven" — never PASS / done / green; it never hides a ✗ either.
- **Missing input = stop, say so.** No AMCFG1, no golden files, git/CI/db unreachable, file absent → stop that check and report `ไม่ได้ตรวจ (<input> missing)`; never write an empty table, a "0" or "nothing waiting" that reads like a clean result.
- **A skipped step names itself in the output** (Relay line, report, Thai reply), not only in the runbook. Self-test before reporting: "if this step silently did not run, would my report look the same?" → yes = add the ไม่ได้ตรวจ line.

## Asking (one rule since set 409 A1; full text: CLAUDE.md Decisions "Asking")
- Clear order → plan in 1–2 Thai lines, then work to the end. Unsure points that change the result → one AskUserQuestion round before editing. Always wait for a yes: game values · a layout/position/look the owner placed or picked · deleting · publishing · a sample round · irreversible or out of scope.
- Before touching something the owner placed (set 339j, still the way to do it): report ① what happened, with a crop ② the cause with evidence ③ what Claude would change ④ why + which earlier placement it touches (check notes / gui327 parts first).

## Open it for the owner (sets 339u, 376 A1; moved from CLAUDE.md in set 409)
- **Open it for the owner (owner rule set 339u, 10 Dec):** every time Claude changes work or asks the owner to check something, it also opens the program the check happens in on the owner's PC, unless that program is already open on the same project: a Godot sample/round → the Godot editor on that sample folder (`<Godot_v4.7.2-stable_win64.exe> --path <folder> -e`, exe: claude/workflow/gdscript.md §7; check `Get-Process Godot*` first; never a 2nd editor on the same folder) · asset hub / a local page → that page. Sheets/shots are still sent too. **A local page = the app's built-in browser pane (preview_start / a pane tab) or a link the owner clicks — never `Start-Process <url>` or anything that opens/replaces a tab in the owner's own browser (set 376 A1: it replaced the owner's hub tab with unsaved work).** Cloud chat = no PC → say so.

## Choice labels (user rule 8 Nov, set 136)
- When the user must pick, label each question/topic with a capital letter A, B, C… and its options A1, A2, A3… (B1, B2…), so the user can answer e.g. "A2 B1". Never use other ad-hoc labels (F1, Q1, ก/ข) for choices. Review files under claude/ follow the same labels.

## Buttons (user rule 8 Nov, set 136)
- Explain everything in normal chat text first (questions A, B… with options A1, A2… fully described in the text), then call AskUserQuestion: question text = letter + a one-line summary of the key point (e.g. "A PT-3 cooldown cut has no cap"), option label = "A1", "A2"… + a few words, description = the option's key point in one short line (in Thai) — enough to answer without scrolling back; never paste the full explanation.
- Max 4 questions × 2–4 options per call; more → several calls in a row.
- If the user closes the buttons or sends a message instead of answering, answer that message, then open the unanswered buttons again — repeat until every question is answered.
