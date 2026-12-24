---
name: close-out
description: Close-out block (HARD RULE 1; ปิดงาน / เสร็จแล้ว / ขึ้นแล้ว / จบชุด): after a code merge to main (docs-only commits do not count), when the owner says done/live, or after ~15 turns / when the hook shows the chat ≥ 200k (owner set 339b) tokens. Skill check, handoff update + push, Thai close-out message with the paste-prompt for the next chat.
---
# Close-out (HARD RULE 1, moved here from CLAUDE.md in set 150)

> Rules: CLAUDE.md HARD RULE 1 + claude/workflow/relay.md — they win if anything differs (description trimmed set 219 A1).

**Order:** publish (if any) → step 0 → 1 → 2 → 3. Never start new work in the same chat afterwards.
- **Publish first (user rule set 184 B1):** a merged code set that the user wants live is published FIRST (skill `publish-pages`), in this chat — publishing the set's own work is not new work; never hand it to the next chat. Ask about publishing in the set's first question round.
- **Mid-set trigger** (~15 turns or ≥ 200k tokens, owner set 339b; the hook warns from 170k and prints STOP at 200k): first finish the current step and push, and write the WIP branch + exact next step in the Relay (set 152 C1).

- **Set number (set 340 B1):** a continued set (sample loop, WIP) keeps its number in every new chat; rounds get letters (335b…).
- **≥ 200k:** no question to the owner; an order estimated to push the chat past 200k is not started, it goes into the paste-message (set 339b). Why: every call re-sends the whole chat.

0. **Skill check (user rule set 155 A1 — every close-out, BEFORE step 1, because a new chat cannot read this chat):** look at what this chat did and decide if a procedure should become a skill. Candidate when ALL: it will happen again (done ≥ 2 times, or clearly recurring) · it has several steps (~5+) or exact commands · it went wrong or the user corrected it at least once. Not a candidate: one-off work, or a procedure already fully written in a topic file/skill (then propose editing that file instead).
   - Candidate → explain in Thai (what the skill would do, which steps/commands, why) and ask with buttons: A1 จดเป็นสกิล · A2 แก้ไฟล์หัวเรื่องเดิมแทน · A3 ไม่ต้อง. On A1/A2: write it now (`.claude/skills/<name>/SKILL.md`, English, frontmatter name + description with its trigger; test every command in it once; set 209 A2: use `anthropic-skills:skill-creator` for the writing guide and the description / trigger check — its eval runs spawn subagents, so only with the user's OK), add a pointer where CLAUDE.md or the topic file covers that work, commit + push (docs-only → main), then continue with step 1.
   - No candidate → the output says `สกิลใหม่: ไม่มี`.
0b. **Memory sync (set 340 A1 — owner rules lived only in Claude's memory 3 weeks running):** list the memory files this chat wrote or changed (`ls -t` of the memory folder, today's date). Each owner rule among them gets ONE line in the skill/doc where it applies (memory stays as a pointer), in this close-out's docs commit. Then end that memory file with a line `Doc: <file §>` (set 344 A1 — the SessionStart hook lists memory files without one); a memory that is a fact or reference, not an owner rule, gets `Doc: none (fact)`. The output says `กฎจากความจำ: n ข้อลง <file>` or `กฎจากความจำ: ไม่มี`.

0b. **Done verdict (set 368b 2c — idea from Donchitos CCGS story-done, MIT):** judge the set against chat-start step 6a's "done when" line. First that matches wins: **BLOCKED** (a check failed, or something the owner must decide stands) · **ไม่ได้ตรวจ** (a check could not run — named) · **COMPLETE WITH NOTES** (all done, notes listed) · **COMPLETE**. Also list **Claude's own calls**: every choice the owner never stated (a value, a word on screen, a colour, a position, what happens in a case nobody named) → each `kept` (owner OK'd) or `ask` — an unasked call is a note, never silently COMPLETE (CLAUDE.md "Asking"). The verdict goes into the Relay line (step 1) and the Thai header line ①.
0b. **Hub test copy (owner set 379 B1):** this chat made a hub test root `<T>` (tools/asset-hub/README.md "Testing on a test copy") and it still exists → do README step 8 now (stop the test servers, delete `<T>` by its full literal path). Each copy is ~0.5 GB on drive C; 100 left behind filled C in 2 days (set 379).
1. **Update claude/handoff.md**
   - Add the newest set to the Relay block: set number, date, branch → main, GATE result (tests x/x · ui_smoke x/x), publish (artifact + version or "no publish"), values changed or not, user todo, next step (with a plan file: its name + next step number; a finished plan moves to claude/archive/, set 163 C1). **Size: relay.md "Relay size" (≤ 400 chars, parked sets out):** status · branch + last sha · gate/publish · values · next step; round-by-round detail goes to the set's notes.md / plan file and the entry links it (on a sample branch as `<branch>:path`).
   - Relay keeps only the newest 2 sets + any set still open as WIP (set 211 B1: a WIP set stays until its own close-out); move older entries to claude/archive/relay/ (append to the newest relay-*.md archive file).
   - Update "Doc versions" if any doc version was bumped; update "Publish (current)" if something was published — that line keeps ONLY the current versions + the commit they came from; older entries go to the archive (review W7, set 151).
   - Remove this chat's 🔒 lock line from the Relay (workflow/relay.md, review W2).
   - Keep handoff ≤ 1 screen.
2. **Commit + push** (docs-only Relay commit may go straight to main).
   - **Push to main only from a clean worktree of origin/main (set 218 A1):** same commands as chat-start step 4 (PC: the fixed folder `D:/GitHub/automon-scratch/main`; cloud: worktree add → … → remove/prune). Never `git push origin <work-branch>:main` or `HEAD:main` from a work/sample branch — set 217 fast-forwarded a whole sample branch onto main that way (undone in 0455397).
   - **Before every push (set 218 D1):** `git status --porcelain` is empty and `git show --stat HEAD` lists every file the step meant to change (sets 208/210 pushed commits with a file missing).
3. **Output in Thai, in this order** (start with the 3-line header from CLAUDE.md "Reply format"):
   - `ควรเปิดแชทใหม่ได้แล้ว`
   - Skill check result (step 0): the new skill's name, or `สกิลใหม่: ไม่มี`.
   - What the user must do first (e.g. Balance Room cells + 💾, test the game) — or "ไม่มี".
   - MVP1.5 countdown (review W9, set 151; MVP1 = web v132, done): 1 line = days to the next date in claude/plan-godot-migration.md steps 8–9 (set 304 X1) and to the MVP1.5 target 31 Jan 2027 (owner set 344 E2; was 31 Dec, fixed set 368c) + step status (on time / behind → suggest cuts).
   - A ready-to-paste message for the new chat in a code block. It contains: "อ่าน claude/handoff.md", the set number to continue from, the WIP branch if any, and the next-task options (A1/A2…) — options go IN this message, never offered in the old chat. If the next chat must publish, the message says: git fetch, build from latest main, GATE: PASS on that commit, report the result in the Relay line.
   - **Next chat = paste-message only (owner 6 Dec, replaces set 268 B1):** never call `start_session` / `create_session` — a card stays linked to this chat and wakes it for reports (extra tokens). The owner presses New session and pastes the code-block message. Offer to archive this chat only after the owner agrees.
