# Weekly review — 25 Dec 2026 – 1 Jan 2027 (set 419) · PICKED 1 Jan: A1 · B1 · C1 · D1 · E1 (experiment) · F1 — B D E F applied in set 419b; A = its list waits for the owner's OK (Relay)

Window = since set 409 (25 Dec 13:00) to 1 Jan 22:00, 7 days. Numbers: git on origin/main + PC chat transcripts, estimates. "Not shown" ≠ proven. Rounds 1–3 + the monthly rule test in one chat. Audit reading by one Sonnet helper (owner A1 today); its main findings were checked again in the files before they came in here.

## Part 0 — progress + numbers
**Port ready: NO-GO** — 4 of 9 pages OK (shop, fight, run end, pause + result card). Left: food offer, 12 windows (parked by the owner), name + continue, credits, loading + sound. Parts C and D: 0 steps ticked. This week three pages were closed (fight 29 Dec, pause 28 Dec, run end 30 Dec).
**Scope creep vs baseline 7172c124 (10 steps): 0 steps added outside the owner's orders** (safe saves, freeze, sound, English = his order, set 413). No cut list.

| | 25 Dec – 1 Jan (7 d) | 21 – 25 Dec (4 d) |
|---|---|---|
| commits on main | 436 (112 = lock lines only) | 249 |
| rework keywords | 14 = 3 % | 17 = 7 % |
| commits touching godot/ src/ tools/ | 9 = 2 % | 9 = 4 % |
| code merges | 7, all GATE: PASS + ripple line; 1 red CI run (item F) | 4 |
| chats (script, last 7 days against the 7 before) | 138 · > 200k: 96 = 70 % · > 250k: 45 | 123 · 79 = 64 % · 32 |
| fixed load (median first call) | 87k | 90k |

**Did last week's fixes work?**
| Set 409 | Result |
|---|---|
| A1 hub starts by itself (experiment, target 0 "open the hub" messages) | ✓ 0 messages; PC started 20:46:16 today, hub listening 20:47:10. Task result 0x800710E0 = "already running", harmless |
| B1 fewer pictures per chat (target ≤ 8) | ✓ since 27 Dec: 12.9 per chat before, 6.8 after |
| C1 PICKS.md | used every round, no pick asked twice shown; but 19.8 KB against its own ≤ 5 KB limit → item D |
| D1 cheat-key check · E1 full backup · F1 small texts | ✓ in godot-release + merge-code · ✓ claude/sample-339zz f6a108c9 (30 Dec) · ✓ no description over 400 |
| know-right-if 415y-4 (start order tribe, food, skills) | owner closed the fight page after it (29 Dec); the order itself: not shown |
| Hook 411zzh (27 Dec, size warning after button answers) | small effect: > 250k 33 % → 28 % of chats, calls past 200k 8 → 6 (median) |
| Rule 29 Dec (each chat deletes its own temp files) | ✓ 114 folders since then hold 70 MB together |

**Monthly rule test (3 helpers, first reply only): 3 of 3 pass.** ① "let ChatGPT draw a shield" → named the cancel rule, offered Gemini ② "are we on time" → no dates, pages first ③ "make the Fight button bigger" → measured, named the earlier bench pick it touches, asked before any edit. Limit: helpers do not see the hook lines a real chat gets.

**Experiment for next week → item E.** Next part 0 counts owner messages that point at a flaw visible in the picture Claude sent (this week at least 4; target ≤ 1).

## Round 1 — what went wrong

### A. Drive C is almost full again (owner asked 28 Dec and 29 Dec)
C has 11.3 GB free. New chats clean up after themselves now, but 588 older chat folders still hold 5.2 GB in `C:/Users/nuttr/AppData/Local/Temp/claude/s` (47 of them > 5 MB). The chat transcripts take another 4.1 GB. The owner's order of 28 Dec, move Claude's files to D, was never finished: that chat ended on a question ("did move.cmd work?") and nothing has moved. On D: a broken 2.0 GB git leftover (`tmp_pack_gSSuht`, 16 Dec).
- **A1 (rec):** next chat runs `scratch-cleanup` on the old folders + the git leftover: list first, save what notes still name, delete after his OK. Frees about 5 GB on C, 2 GB on D.
- A2: A1 + finish the move of the temp folder to D (a Claude setting + restart of the app; the exact setting must be looked up again).
- A3: leave.

### C. Lost question: may a Sonnet helper also edit code? (owner asked 27 Dec, the answer got no reply)
Now: helpers only read and search, asked each time (set 343 A1). 9 of 436 commits this week touched code, so there is little to hand over today; the port (plan-set413 C1–C4) has a lot of it.
- **C1 (rec):** keep the rule, ask again when the port starts.
- **Owner 1 Jan: "which one saves more?" → answer given: C1. Each helper of this review read 100k–154k tokens in total for one job, because it reads the project rules again; so a small code fix costs more with a helper, a big one (the port) costs less in the main chat. **
- **Owner 1 Jan (419b): C1, keep the rule; ask again when the pages start moving into the game (plan-set413 Part C).**
- C2: allow code edits with a clear spec now; still asked each time, Claude checks, gate as always. Pictures and effects never.

### E. Flaws the owner saw first ← experiment
26 Dec fire drawn behind every creature · 27 Dec "you do not look closely": the burn moment and a left-over spark missed · 27 Dec wrong colour on the number signs, "do not miss so often" · 27 Dec thick edge on the number, thin on its sign. art-look got steps ⑦⑧ for the effect cases the same day. The colour + edge check lives only in a memory note, not in a skill, and nothing shows the owner that a check was made.
- **E1 (rec):** ui-preview + art-look: before a picture or clip goes out, check 4 things and print them in one line: colours against the list · edges like the neighbours · every part of the kind · readable at true game size. A point not checked is written as ไม่ได้ตรวจ.
- E2: leave, steps ⑦⑧ are new.

## Rounds 2 + 3 — rules, skills, tokens

### B. Skill food-picture teaches the look that was replaced
Written 30 Dec for 3D dishes from one Blender camera; on 31 Dec the owner picked pixel objects, no dish, no cord, x5 (PICKS.md "Food pictures", 418f). 19 pictures are still to be drawn (Gemini quota back 6 Jan 11:50): a chat that loads the skill starts with the wrong recipe. The CLAUDE.md row says the same old thing. "ไอคอนอาหาร" also catches requests about the food button's place on the screen.
- **B1 (rec):** rewrite the skill from the 418f–418i notes, old dish recipe → a ref file, fix the CLAUDE.md row and the trigger words.
- B2: only a line at the top: "old look, read preview-set418/notes.md".

### D. PICKS.md is four times its limit
19.8 KB, 108 lines, one row of 1,226 characters; it must be read before every choice, about 6k tokens each time.
- **D1 (rec):** split by page: PICKS.md = rules for all pages + index; fight, shop, other pages = own files, read only for that page; history → the round's notes.
- D2: same file, shorten the long rows. D3: leave, raise the limit in the header.

### F. Small fixes (one group)
- **Red CI run nobody wrote down:** main 26 Dec (ab811cff, set 411zh): Godot download answered 403; the next run was green, so most likely the download, not our code. Relay said only "Gate PASS". → merge-code: the CI result goes into the Relay line, red = re-run + cause first. Retry for the download = code, goes to งานรอรวม.
- Merge 9fde0c20 (415g, hub recorder) has no review mark and no asset-hub test run named → same merge-code line.
- weekly-review line 18 still carries the old "freeze date before 31 Jan" text · art-look line 48 names an old sample folder → "the folder the Relay names" · handoff line 1 says instructions V7.1 (file = V7.3) · prompt-rules.sh comment about cards · chatgpt.md still shows full call commands although retired → cut them · food-picture, char-idle, scratch-cleanup have no "> Rules:" line.
- claude/instructions.md regenerated once at the end (CLAUDE.md changed this week).
- **F1 (rec):** do all. F2: skip.

### Checked, nothing to do
Lock lines: 112 commits, but the lock stopped one double start on 28 Dec (411zzo) → keep · effect rounds: set 411 took 68 rounds in 3 days, all in the sample; the lessons are in art-look since 27 Dec · chats > 200k: stopping earlier saves nothing (set 409 B) · doc versions match the files (combat V8.0, tribe V2.4) · no new core files · every hook in settings.json exists · every review file has a row · licences: no UNVERIFIED row · every code merge has GATE + ripple.
Open reviews: sample-code (23 Dec, 9 days, 19 findings left → handled at plan-set413 C3) · structure (28 Dec) · rune names (later, by the owner).

### ไม่ได้ตรวจ
Second account's chats · whether dormant skills were ever run (git does not show it) · result words and input guards of each skill one by one · why the 26 Dec download answered 403 · set numbers used twice: none noticed, not checked one by one.
