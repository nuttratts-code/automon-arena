# Weekly review — 21 – 25 Dec 2026 (set 409) · DECIDED 25 Dec: A1 (experiment) · B1 · C1 · D1 · E1 · F1 — applied set 409

Window = since set 397 (21 Dec 13:33) to 25 Dec 13:00, 4 days. Numbers: git on origin/main + PC chat transcripts, estimates. "Not shown" ≠ proven. Rounds 1–3 in one chat.

## Part 0 — progress + numbers
**MVP1.5 by 31 Jan 2027 (37 days; itch.io Draft 21 Jan = 27 days): GO WITH CONDITIONS** — ① the sample pages reach the real game (plan step 8, on the owner's order; a date fact, not a reminder) with time left for the big test ② B2 + B8 (cheat keys) are out before any export (item D). No plan step moved this week; open = steps 8, 9, 10. What did move, in the sample only: shop page OK (24 Dec), battle page built, played and passed (24 Dec). Still in the old look: the 12 windows (parked by the owner, do not ask), name / continue, run end, match details, credits; English texts not finished; 19 open findings of the set 403 code review.
**Scope creep vs baseline 7172c124: 0 plan steps added, 1 rule changed** (bench 5 → 6, set 339zzd, sample only). No cut list: no freeze date (set 397 C3), parking list passed over by the owner in set 397.

| | 21 – 25 Dec (4 d) | 10 – 21 Dec (11 d) |
|---|---|---|
| commits on main | 244 (50 = lock lines) | 437 |
| rework keywords | 17 = 6 % | 39 = 9 % |
| commits touching godot/ src/ tools/ | 6 = 2 % | 70 = 16 % |
| code merges | 4, all GATE: PASS + ripple line; CI green | all GATE + ripple |
| chats | 97 · > 200k: 63 = 65 % | 156 · 38 = 24 % |
| growth per chat | 129k tokens | 92k |
| pictures Claude looked at per chat | 13.4 | 5.2 |
| fixed load (median first call) | 90k | 88k |

**Landed:** hub warnings (399) · golden fixtures guard (398b) · player messages show names (353e) · Windows CLI fix (401) · test runs stop at a script error (404). **Sample:** 48 round names of set 339, 15 of set 407, 406, 408.

**Did last week's fixes work?**
| Set 397 | Result |
|---|---|
| A1 hub starts with Windows (experiment, target ≤ 1 "open the hub" message) | ✗ 3 messages (22, 23, 24 Dec); hub down again today → item A |
| B1 home folder catches up | ✓ this chat 0 behind; 14 of 103 chats started with the warning (96 of 154 before) |
| D2 model setting removed · E1 chat tool · F1 hub warnings (set 399) · G1 old folders | ✓ all done |
| Set 400 reading limits (21 Dec) | cap kept (6 % of commands over 8.5k characters), but the total did not drop: 169k characters per Godot chat (179k before), 115k per other chat (83k before) |
| know-right-if of set 339zze (bench slot 6) | owner called the shop page OK on 24 Dec; the slot itself: not shown |

**Experiment for next week → item A.** Next part 0 counts "open the hub" messages again (target 0) and reads the task's last result.

## Round 1 — what went wrong

### A. The hub never started by itself ← experiment
The PC started 4 times since the fix (22, 23, 24, 25 Dec) and the hub was not running after any of them. Today: login 12:50:24, task run 12:50:33, result `0x80070003` (path not found), nothing written to its log, nothing listening on port 5177 at review time. The 23 Dec chat blamed drive D not being ready. **The Windows log says otherwise:** D was mounted at 12:50:13, 20 seconds before the task; same order on 22, 23, 24 Dec. BitLocker is off. So the cause is **not known**; the same command works when started later by hand. That chat's question (wait 30 s + retry) got no answer.
- **A1 (rec):** the task waits 30 s after login, then Windows checks every 5 minutes and starts the hub only when it is not running (`IgnoreNew` is already set). Works whatever the cause, and also after a crash. Check: end the hub → back within 5 minutes; next PC start → running. README line updated. No new network access, no package.
- A2: only the 30 s wait (rests on a cause the log does not support).
- A3: leave.

### B. Chats fill up faster (owner asked twice on 21 Dec)
65 % of chats passed 200k; 20 crossed it inside the first owner message. Cause found by comparing the same kind of work: a chat that runs the Godot sample always grew ~145–150k. There were 10 of 156 such chats before and 55 of 97 now, so the work changed, not the tool. Biggest part that did rise in those chats: pictures, 8.1 → 15.3 per chat, ~2.2k tokens each.
Closing earlier would not save tokens: opening + closing a chat costs ~2.0M tokens read, staying past 200k cost ~1.3M (median), and 57 of 63 chats ended within 24 calls after the line. So no new hook, limit stays 200k.
- **B1 (rec):** ui-preview: pictures Claude looks at for itself are cut to the changed part (layout check of a whole screen = half size); full size only for the sheet the owner gets and one last look; target ≤ 8 per chat. The ×3 zoom check of new plates stays. Saves ~15k per Godot chat. Risk: a flaw outside the cut is seen only in the last full look.
- B2: leave.

### C. Earlier picks got lost between rounds
① 22 Dec: Claude asked again about the number tag's width, picked the day before (the owner noticed) ② 22 Dec: Claude opened an older version of the page ③ 21 Dec: Claude offered the port again although a memory says not to. Cause for ①②: picks sit in 64 notes files (379 KB) of set 339, no single list; ui-preview line 43 still names the old sample `s342h/g` (newest = `s339zzf/g`).
- **C1 (rec):** one short list `claude/preview-set339/PICKS.md` (≤ 4 KB): part · what the owner picked · round · picture only / in the sample / in the game. Started from the Relay + the newest shop and battle notes, grows when a page is touched. ui-preview: read it before offering a choice; close-out: add the round's picks. Folder name in ui-preview → "the one the Relay names".
- C2: only fix the folder name.

## Rounds 2 + 3 — rules, skills, tokens

### D. Cheat keys can reach players
Set 403 found test keys in the sample (F2, F3, F4, F6, G, H, T, Y, U: free creatures + 50 gold, also during a fight). Not in main and not in r38port today; they arrive with the port. The only guard is one Relay line, and Relay lines get trimmed.
- **D1 (rec):** godot-release step 3b ("Test-only features out") + merge-code get the check: grep `KEY_F`, `SAMPLE CHEAT` and the letter keys in `godot/scripts/ui`; anything found without a debug-build guard = no merge, no export.
- D2: leave the Relay line only.

### E. The sample game has no full backup since 23 Dec
`automon-scratch/s339zzf/g` is not a git folder. The last full copy is branch `claude/sample-339zz` (23 Dec, 40d43706). The ten patches since then (p12 – p19d) are in git, so the work can be rebuilt by replaying them; that replay was tested only for p19.
- **E1 (rec):** full copy to that branch now, then each time a page is finished.
- E2: leave, patches are enough.

### F. Small text fixes (one group)
- reviews.md row of the sample review says "nothing fixed yet" → 8 of 27 fixed (403b).
- Memory "newest arena = scratch g" names an old folder → point to the Relay.
- 5 skill descriptions over the 400-character limit (char-idle 546, ui-preview 498, ui-patterns 445, close-out 412, weekly-review 407).
- `plan-set339u-r4k.md` (all steps done) → archive; `pixel-art-tips.md` has no pointer → add one in char-idle.
- handoff.md is over 9 KB → trim (set 406 line → archive).
- **F1 (rec):** do all. F2: skip.

### Checked, nothing to do
Doc versions match the files · every review file has its row · no new core files · no game values changed · no set number used twice · hub UI set 399 carries its UI marker · secrets: no key-like file added · licences: no UNVERIFIED row in PROVENANCE.csv · fresh-chat rule test: next one is due in January · CLAUDE.md shortening: not proposed (owner's standing answer, set 220).
Script names reported missing by the doc check are pointers into claude/preview-set…/ or a .json, all present.

### ไม่ได้ตรวจ
Second account's chats · whether the sample rebuilds from the backup + all ten patches · full wording of the rules not changed this week.

### Owner's side, optional
Turning off Claude Docs and claude-platform docs in the app saves ~1.7k tokens per chat (0 uses since 5 Dec, listed on 21 Dec). Chats on other topics (new game ideas, app questions) opened in this folder still load ~90k of Automon rules; their own folder avoids that.
