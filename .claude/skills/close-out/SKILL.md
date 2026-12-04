---
name: close-out
description: Close-out block (HARD RULE 1; ปิดงาน / เสร็จแล้ว / ขึ้นแล้ว / จบชุด): after a code merge to main (docs-only commits do not count), when the owner says done/live, or after ~15 turns / when the hook shows the chat ≥ 200k (owner set 339b; was 250k) tokens. Skill check, handoff update + push, Thai close-out message with the paste-prompt for the next chat.
---
# Close-out (HARD RULE 1, moved here from CLAUDE.md in set 150)

> Rules: CLAUDE.md HARD RULE 1 + claude/workflow/relay.md — they win if anything differs (description trimmed set 219 A1).

**Order:** publish (if any) → step 0 → 1 → 2 → 3. Never start new work in the same chat afterwards.
- **Publish first (user rule set 184 B1):** a merged code set that the user wants live is published FIRST (skill `publish-pages`), in this chat — publishing the set's own work is not new work; never hand it to the next chat. Ask about publishing in the set's first question round.
- **Mid-set trigger** (~15 turns or ≥ 200k (owner set 339b; was 250k) tokens; set 292, 250k since set 295 C2; the hook warns from 220k = last round, set 340 B1): first finish the current step and push, and write the WIP branch + exact next step in the Relay (set 152 C1).

0. **Skill check (user rule set 155 A1 — every close-out, BEFORE step 1, because a new chat cannot read this chat):** look at what this chat did and decide if a procedure should become a skill. Candidate when ALL: it will happen again (done ≥ 2 times, or clearly recurring) · it has several steps (~5+) or exact commands · it went wrong or the user corrected it at least once. Not a candidate: one-off work, or a procedure already fully written in a topic file/skill (then propose editing that file instead).
   - Candidate → explain in Thai (what the skill would do, which steps/commands, why) and ask with buttons: A1 จดเป็นสกิล · A2 แก้ไฟล์หัวเรื่องเดิมแทน · A3 ไม่ต้อง. On A1/A2: write it now (`.claude/skills/<name>/SKILL.md`, English, frontmatter name + description with its trigger; test every command in it once; set 209 A2: use `anthropic-skills:skill-creator` for the writing guide and the description / trigger check — its eval runs spawn subagents, so only with the user's OK), add a pointer where CLAUDE.md or the topic file covers that work, commit + push (docs-only → main), then continue with step 1.
   - No candidate → the output says `สกิลใหม่: ไม่มี`.
0b. **Memory sync (set 340 A1 — owner rules lived only in Claude's memory 3 weeks running):** list the memory files this chat wrote or changed (`ls -t` of the memory folder, today's date). Each owner rule among them gets ONE line in the skill/doc where it applies (memory stays as a pointer), in this close-out's docs commit. The output says `กฎจากความจำ: n ข้อลง <file>` or `กฎจากความจำ: ไม่มี`.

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
   - MVP1.5 countdown (review W9, set 151; MVP1 = web v132, done): 1 line = days to the next date in claude/plan-godot-migration.md steps 8–9 (set 304 X1) and to 31 Dec + step status (on time / behind → suggest cuts).
   - Recommended model + 1-line reason: Sonnet = routine · Opus = deep design or hard bugs · Haiku = trivial.
   - A ready-to-paste message for the new chat in a code block. It contains: "อ่าน claude/handoff.md", the set number to continue from, the WIP branch if any, and the next-task options (A1/A2…) — options go IN this message, never offered in the old chat. If the next chat must publish, the message says: git fetch, build from latest main, GATE: PASS on that commit, report the result in the Relay line.
   - **One-click next chat (owner set 268 B1):** right after the Thai block, call `mcp__ccd_session__start_session` (initiation "own_initiative", context "fresh", in this project) with the paste-message as the brief and a short title ("Set NNN ต่อ: …"), so the owner starts the next chat with one click. Keep the code-block paste-message too (fallback when the card is missing). Never start it without the click; offer to archive this chat only after the owner agrees. **Cloud chats** have no card tool → the code-block paste-message only (never `create_session`: it starts a session without the owner's click).
