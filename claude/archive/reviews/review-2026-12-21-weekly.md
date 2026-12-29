# Weekly review — 10 – 21 Dec 2026 (set 397) · DECIDED 21 Dec: A1 (experiment) · B1 · C3 · D2 · E1 · F1 · G1 · parking list = skipped by the owner, nothing parked — applied set 397

Window = 11 days (the 18 Dec review was missed). Numbers: git on origin/main since 7172c124 + PC chat transcripts, estimates. "Not shown" ≠ proven. Rounds 1–3 in one chat.

## Part 0 — progress + numbers
**MVP1.5 by 31 Jan 2027 (41 days): GO WITH CONDITIONS** — ① the 3D scene (plan step 8) gets the owner's port order in time for merge + fixes before itch.io Draft 21 Jan ② a feature-freeze date. Reason: no plan step moved in 11 days. All code merges were hub tools; `claude/r38-port-325` has no commit since 8 Dec (0791738f). Work on the sample game (s342h/g, set 347 shop + battle screens) moved but is not on main. (A date fact, not a port reminder — owner 339n.)
**Scope creep vs baseline 7172c124: 0 plan items added** (plan-godot-migration + build-plan changed only by the set 345 date line). The time went to work outside the plan: the hub editor + 96 idles (art P5, not counted).

| | 10 – 21 Dec (11 d) | 3 – 10 Dec (7 d) |
|---|---|---|
| commits on main | 437 | 311 |
| rework keywords | 39 = 9 % (keyword matches; many are normal test work) | 35 = 11 % |
| commits touching godot/ src/ tools/ | 70 = 16 % | 3 = 1 % |
| code merges, GATE: PASS + ripple | all hub merges name both; CI green on every listed run | 1/1 |
| chats (real dates, each call counted once) | 154 · > 200k: 35 = 23 % · > 230k: 16 · > 250k: 11 · max 366k | 138 · 59 = 43 % · 28 · 14 |
| context read | 1.04 B | 1.13 B |
| fixed load (median first call) | 88k | 87k |

The 10 Dec report's chat numbers (156 chats, 2.49 B) were too high: the script counts a call once per content block and dates chats by file time → item E.

**Landed:** hub editor (cut-out mode, colour tools, size page) · bosses in hub + /pick · 48 × 2 idles all ★ (owner drew them) · hub data rev 5051 on main · CCGS + hallmark ideas in the docs.

**Did last week's fixes work?**
| Last review | Result |
|---|---|
| A1 memory files need a `Doc:` line (experiment) | ✓ 0 files without it (target 0) |
| B1 UI marker check in merge-code | mostly: 15 of 19 UI changes carry it; missing 356d · 359 · 360 · 372d (15–16 Dec), none missing since → watch |
| C3 size hook stays per-message | > 200k chats 43 % → 23 % without a new hook |
| D1 CLAUDE.md history → archive | held: 25.1 → 25.5 KB |
| E2 date 31 Jan | in use; F rule test 3/3 |
| know-right-if lines | none written yet → ไม่ได้ตรวจ |

**Experiment for next week → item A.** Next part 0 counts owner messages "เปิด hub / hub หลุด" (this window: 12 in 9 days; target ≤ 1).

## Round 1 — what went wrong

### A. The hub keeps dropping (most repeated owner complaint) ← experiment
12 owner messages 13–21 Dec: "เปิด hub" ×8, "หลุด" ×3, "ผมกดเซฟไม่ได้" (13 Dec). Causes found by those chats: ① `preview_start asset-hub` ties the server to one chat, so it dies with that chat (README forbids it since set 255; set 393 did it again 20 Dec) ② after a PC restart nothing starts it. Fixes were offered on 16 Dec and 20 Dec; both questions got no answer and were not written down.
- **A1 (rec):** ① the hub starts by itself when Windows starts (a Windows login task running `node tools/asset-hub/server.mjs`, this PC only, still 127.0.0.1) ② remove `asset-hub` from `.claude/launch.json` so no chat can open it tied to itself ③ README: restart only the detached way. Security: no new network access, no new package.
- A2: only ② + ③ (after a PC restart the owner still asks).
- A3: leave.

### B. Home folder was up to 108 commits behind main (15–16 Dec)
96 chats of the window started with the "behind" warning, so they could load old rules and skills. Cause: chat-start 4b runs the update only when the folder has no changed tracked file, but the owner's live `art/hub/hub.json` is almost always changed. Tested in a throwaway repo: git updates fine while hub.json is changed, as long as the incoming commits do not touch it, and refuses by itself (nothing lost) when they do.
- **B1 (rec):** chat-start 4b always tries `merge --ff-only`; refused because of hub.json → compare: same content as main → `git add` that file, retry; different → stop, one line to the owner. Never overwrites the owner's file.
- B2: leave.

### F. Two hub traps where saved work looked lost (code → next hub set, not this docs set)
① 16 Dec HL-2: in ตัดชิ้น the top button "บันทึกและใช้เลย" saved only the unchanged still; the cut work stayed in the browser and seemed gone (recovered). ② 21 Dec HL-1 f1 + PL-2 f3: a still saved after the ★ frames makes the hub ignore the frames without a word (`shadowSource`, app.js:1229); the data was fixed, the behaviour was not.
- **F1 (rec):** pending bundle: warn in both cases (① "งานตัดชิ้นยังไม่ได้บันทึก" ② "ภาพนิ่งใหม่กว่าเฟรม ★ — เฟรมจะไม่ถูกใช้"). Built with the open HL-3 f1 size bug.
- F2: leave.

### Watch (no question)
- Lock commits swept the owner's hub.json into main twice (15 + 16 Dec, both undone). None since. Fact fix below makes the lock commit name its file.
- Idle detour 14–17 Dec (sets 356–361, 375, 381–385): many generated idles rejected, then the owner drew all of them. Already a rule (art-style V3.2: Claude generates no idles).
- Hub test copies filled drive C (16–17 Dec) → fixed set 379. C now has 22 GB free.

## Rounds 2 + 3 — rules, skills, tokens

### C. Freeze date + what waits until after MVP1.5
Owner asked on 15 Dec (J2 K2) for a cut order, a Keep list and a freeze date. The cut order is already in weekly-review part 0 (set 368b). Missing: the date and the picks.
- **C1 (rec):** freeze 17 Jan 2027: after it only fixes + merge + itch.io. C2: 24 Jan. C3: no freeze date.
- Open sets no MVP1.5 line names (owner picks which to park until after 31 Jan): tablet hub (308c) · GPT battle redesign (350) · StyleBox trial (362) · runes as food (346, already on hold).

### D. The Sonnet setting does nothing
`.claude/settings.json` has `"model": "opusplan"` since 6 Dec (owner A1, to save tokens). Every main-chat call since 10 Dec ran on Opus 5.5; Sonnet appears only in subagents. Close-outs recommended Sonnet several times, not used either. Why the setting is ignored: not proven (the model chosen in the app probably wins).
- **D1 (rec):** remove the setting; the owner picks Sonnet by hand in the app when the paste-message says so (routine work: gate + merge, hub data).
- D2: stay on Opus for everything: remove the setting and the model line in close-out.
- D3: leave.

### E. Review tool: wrong numbers + unanswered questions get lost
`chat_sizes.py` double-counts calls and dates chats by file time (it reported 472 chats for this window; real 154). Also 14 chats ended on a question with no answer; at least three fixes were lost that way (hub drop ×2, hub trap F①).
- **E1 (rec):** fix the count + add `--owner` (lists the owner's messages and the last unanswered question per chat, printed only on this PC, never committed) and use it in weekly-review step 1 instead of "Claude cannot read old chats".
- E2: only fix the count. E3: leave.

### G. 20 finished work folders on drive D (about 20 GB)
Git worktrees (19 in automon-scratch + `.claude/worktrees/eloquent-hofstadter`) whose branch is already on main and which have no unsaved change (hub342…hub395, cut378/380, boss349c, idle356…). D has 763 GB free, so this is tidiness, not urgent. Kept: r38port, b3ids, hub-tablet, shop323/324, try-team-ui, hub372d, hub376, wt268, main.
- **G1 (rec):** remove those with `git worktree remove` (refuses if anything is unsaved; branches stay) + merge-code removes its worktree after CI is green.
- G2: leave.

### Skill + doc usage
Skill calls: chat-start 123 · close-out 81 · code-review 18 · merge-code 17 · ui-work 15 · find-cause 11 · daily-brief 6 · ui-preview 5 · char-idle 4 · scratch-cleanup 2 · godot-play / port-parity 1. No call: art-look, asset-3d, ui-patterns, rule-change, balance-import (no such work or read as files) · dormant: sim-play, measure-balance, publish-pages, godot-release. Descriptions all ≤ 369 characters (limit 400); no new overlap.
### Token cost
| Where | Share | Verdict |
|---|---|---|
| Chat start until the first edit or question | ≤ 21 % (includes real reading) | needed |
| Close-out | 7 % | needed |
| One play-test chat (13 Dec, set 353): 323 calls, peak 365k | 7 % of the window alone | one-off past the 200k stop; watch |
| Everything else | ~65 % | the work itself |

### Compliance
Gate ✓ · ripple ✓ · CI ✓ · new src/core files none · values unchanged · no publish · no measure · PROVENANCE 0 unverified · UI marker 4 missing (above) · code review not named for 356d, 359, 360, 372d → not shown.

### Facts to fix without a pick (docs only, after the picks)
- handoff: build-plan V1.63 → V1.64 · trim below 9 KB (now 9.9 KB) · set 361b closes (all idles ★).
- reviews.md: rows for the ccgs and hallmark reviews.
- instructions.md: add the set 376 A1 rule (local pages never open in the owner's browser) + the idle row.
- Finished plans → archive: 317, 349c, 364b, 376, 385 (cancelled), after a reference check.
- chat-start step 4: the lock commit names its file (`git commit -- claude/handoff.md`), so other changed files cannot ride along.

## Applied
A1 login task `Automon Hub` (the same command tested on port 5199; the task itself reached the running hub's port; a real log-on not tested), launch entry removed, hub README · B1 chat-start 4b · C3 weekly-review 1c note · D2 opusplan setting + the model line in close-out removed · E1 chat_sizes.py counts once, dates by last message, `--owner` · F1 pending bundle (the HL-3 f1 size bug was already closed by set 396) · G1 20 worktrees removed, merge-code step 6 · all facts fixed.
