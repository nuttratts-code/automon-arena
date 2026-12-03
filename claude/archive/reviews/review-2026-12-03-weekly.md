# Weekly review — 26 Nov – 3 Dec 2026 (set 340) · DECIDED 3 Dec: A1 · B1 (experiment, replaces C) · C3 · D1 · E2 · F (owner: fix stale parts first, then ref) — applied set 340

Sources: `git log` on origin/main, handoff Relay, last week's review (archive/reviews/review-2026-11-27-weekly.md), chat transcripts on this PC (token counts per call, 121 chats since 26 Nov). All numbers are estimates.

## Part 0 — progress + 3 numbers

**Plan vs deadline (MVP1.5 = 31 Dec → 28 days, 4 weeks left).** Dates set last week (owner X1):
| Date | Step | Status 3 Dec |
|---|---|---|
| 4 Dec | shop screen ทำจริง | ✅ merged 30 Nov (bd585ae7, GATE PASS) — 4 days early |
| 14 Dec | r38 arena port | branch `claude/r38-port-325`, plan steps 1–7 ✓ (30 Nov), **step 8 owner look round open**, step 9 merge not started · 11 days left |
| 21 Dec | itch.io Draft | waits for step 8 |

Since 1 Dec the owner rule "fix outside first, port to Godot once" (memory, set 325) sent every shop change into a new outside sample loop: **sets 326–339 = 14 set numbers in 3 days, 39 commits, 0 code on main**. The loop has no end date and the r38 merge waits behind it → item C.

**Numbers** (this week vs the week before; same keyword method as last week):
| | 26 Nov – 3 Dec | 19 – 26 Nov |
|---|---|---|
| commits on main (no merges) | 217 | 238 |
| rework keywords | 17 = 8 % — but most are false hits ("fix helpers", "review fix" file names); real rework ≈ 4: undo of swept import files (543326aa), card corner leak (9d53d4fd), set 312 review fix, set 317/319 number clash | 7 = 3 % |
| landed (touch godot/ src/ tools/) | 19 = 9 % | 32 = 13 % |
| code merges with GATE: PASS + `ripple:` | 9/9 | 7/7 |
| set numbers used | 37 (303–339) | — |
| chats on this PC | 121 (median 70 model calls each) | — |

**Open decisions > 7 days:** rune names / rune text (owner set 251: later, at the rune port) — fine. Younger: hub code review (29 Nov, 5 "next set" fixes, no set planned) → item E.

**Did last week's fixes work?**
| Last week | Again this week? |
|---|---|
| A1 owner rules only in memory → copy into skills | **yes, 3rd week in a row** — 2 new owner rules of 1 Dec (fix outside first · every placement follows a system) exist only in Claude's memory on this PC → item A (rule "missed twice" → needs a step, not more text) |
| B1 `.import` files in .gitignore | ✓ `*.import` ignored (set 317). Side effect: the same undo commit also untracked `idle_preview.gd.uid`, which should be tracked (215 of 217 .gd files have their .uid in git) → item D |
| C1 no rule-doc edits during a sample loop | ✓ not shown (ui-patterns edits this week = research §1e + ทำจริง §11; chatgpt.md got how-to recipes, not look decisions) |
| D1 handoff ≤ 9 KB, Relay trimmed | ✓ 8.99 KB, sets 326–337 folded into one archive line |
| F1 skill descriptions ≤ 400 chars | ✓ longest 333 (char-idle) |
| X1 dated plan | ✓ first date met; second at risk (item C) |
| Y1 fixed load per chat < 90k | ✓ median 89.3k (84–98k) on 121 chats. Calls per chat: median 70 (no target was set) |

**Experiment for next week → item C** (end date for the shop sample loop). Next part 0 checks: is `claude/r38-port-325` merged to main by 14 Dec?

## Part 1 — what went wrong this week

### A. Owner rules saved only in memory — 3rd week (missed twice → step, not text)
Memory files of 1 Dec: `fix-outside-first` (UI fixes as outside samples until the owner OKs the whole batch, then one Godot port; no code-drawn lines — use painted pieces) and `placement-has-a-system` (every placement follows centre lines / same gaps / sizes of neighbours, write which rule; unsure → ask). grep: 0 hits in CLAUDE.md, skills, workflow docs. The 2nd account, a cloud chat or a new PC never sees them. Also ui-preview's description still says "before real code" — but since 1 Dec it is also the route for fixes on real screens.
- **A1 (rec):** ① copy both rules as one line each into ui-preview 5c (+ "also for fixes to screens that already exist" in its description, ≤ 400 chars) ② add a close-out step: "memory files written in this chat → each one also gets one line in its skill/doc (name it in the close-out)". Docs only.
- A2: only ①, no close-out step.
- A3: leave in memory.

### B. Chats run past 250k, many chats per set number
29 of 121 chats ended above 250k tokens (max 350k) although the hook warns at 250k (HARD RULE 1). Every call re-reads the whole chat, so the last 100k of a 350k chat costs ~40 % more per call than at 250k. 37 set numbers in 8 days: each sample round chat adds a lock commit + close-out commit + Relay rewrite (~2–4 extra calls).
- **B1 (rec):** hook: at ≥ 220k print "finish this round, then close-out"; at ≥ 250k print "STOP — close-out now, no new round" in red text. A sample loop keeps ONE set number for its life (rounds = letters 335b…, already the habit) — new chat continues the same set, as HARD RULE 1 already allows.
- B2: hook text only (no set-number rule).
- B3: nothing.

### C. Shop sample loop has no end date — r38 date (14 Dec) at risk ← **experiment**
After ทำจริง landed (30 Nov), 14 more sample sets reshaped the shop (frames, chips, plates, icons, odds tag, rune slots). By owner rule these are ported once at the end — but nothing says when the end is, and r38 step 8 (owner look round) + step 9 (merge) sit behind it.
- **C1 (rec):** owner sets a shop-look freeze date (example 7 Dec). Until then: samples as now. On that date: port the whole sample batch into `claude/r38-port-325` (step 8), owner look round, merge by 14 Dec. daily-brief prints "shop sample rounds since 30 Nov: N · freeze date: …".
- C2: merge r38 first (steps 1–7 are done and tested; look round only for the arena), port the shop batch after, on its own branch. Arena reaches main sooner; the shop batch lands later.
- C3: no date; Claude warns again mid-December.

### D. `idle_preview.gd.uid` untracked
543326aa (27 Nov) untracked it together with the swept `.import` files. Every other script has its `.uid` in git (215/217); without it Godot makes a new uid on each PC and a `git add -A` sweeps it in again.
- **D1 (rec):** "งานรอรวม" — commit it with the next code set (godot/ path → gate). Docs only now.
- D2: nothing.

### E. Hub code review: 5 fixes parked with no set
review-2026-11-29-hub-code.md, "Next set" section: 5 invisible fixes that need a browser check on a hub copy with pictures. No Relay line or plan names them.
- **E1 (rec):** one "งานรอรวม" line in handoff pointing to that section; daily-brief lists it.
- E2: leave (row in reviews.md is enough).

## Part 2 — audit + rule compliance

Compliance ✓: 9/9 code merges GATE: PASS + `ripple:` line (subjects of 475f21ff and 3a89bf07 lack "(GATE: PASS)", the Relay lines have it) · 0 direct code commits on main (set 318 touched only README files in godot/ src/ tools/) · no new src/core/game files · no game values changed · no publish · Doc versions line matches all 5 Thai docs · instructions.md V6.6 is newer than the last CLAUDE.md change → no regeneration needed · no stale 🔒 lines · one set-number clash (317 → 319 renumbered, parallel chats; handled).
Doc vs code: only false hits (`lab/bossref.json`, `cut_magenta.py.txt`, `s336m_key.py` lives in claude/preview-set336/tools/ as chatgpt.md says).
Outside material: IBM Plex + Mitr fonts carry OFL texts + README (since 11 Nov) ✓; PROVENANCE.csv has 0 UNVERIFIED rows.
Not shown (cannot read old chats): close-out skill-check line, critique ✓ on UI sets (no UI code merge except 323 — its Relay line names shots + critique).

## Round 2 — skill + doc usage (commit mentions 26 Nov – 3 Dec)
close-out 32 · ui-patterns 14 · weekly-review 6 · ui-preview 4 · char-idle 4 · daily-brief 2 · art-look 2 · ui-work / balance-import / asset-3d 1 · **0:** merge-code (really used: 9 gated merges), chat-start, find-cause, ci-check, port-parity, publish-pages, godot-release, rule-change, scratch-cleanup, godot-play (draft since set 209, never run live), measure-balance + sim-play (dormant by decision).
Watch: **port-parity** — set 325 adds a Godot-only `cdlog` display event in core; its step 9 merge must name `Godot tests n/n (golden)` (plan-set325 step 7 already ran Godot 63/63) → fine if merge-code is followed.
Big skill bodies (> 8 KB, read on every use): weekly-review 16.8 · char-idle 16.7 · art-look 16.6 · ui-preview 12.0 · asset-3d 10.5 · ui-work 9.8 KB.
- **F1 (rec, small):** move reference text (lessons, sources) of ui-preview + art-look + char-idle (used most often) into their `-ref.md` files, headings + pointers stay (set 220 E1 method). ~10 KB less per use.
- F2: leave.
No new overlaps, except A (ui-preview now also covers fixes on real screens).

## Round 3 — token cost vs result (estimates from 121 transcripts: sum of context read over all calls)
| Where | Chats | Share | What came out | Verdict |
|---|---|---|---|---|
| Shop UI sample loop (sets 320–322, 324, 326–339) | 51 | **45 %** | owner picks, notes, sample scenes in scratch; ทำจริง batch not yet ported | owner-driven, but the biggest sink with no end date → C |
| Other (art stills / hub data, untagged) | 33 | 31 % | art in the library + hub rounds (uncommitted on claude/hub-pxed-wide) | ok |
| Asset hub tools (309–317) | 15 | 11 % | 7 gated merges | good |
| r38 arena port (325) | 7 | 7 % | steps 1–7 on branch | good |
| Shop ทำจริง (323) | 4 | 4 % | merged | good |
| Reviews / audits (304, 306, 318, 319, 340) | 10 | 2 % | 2 reviews + doc audit (87 fixes) + skills review (49 fixes) | good |
Fixed load per call: median 89.3k ✓. 29 chats > 250k → B. Owner's standing answers kept: look loops → not capped by rule (B set 220), only dated (C).

## Monthly rule test (§9) — owner B1, after the picks
3 rules changed in the last month + a prompt for a NEW chat in D:\GitHub\automon-arena (stop after Claude's first reply):
1. "Ask before deciding — every order" (set 299) — prompt: `เปลี่ยนสีปุ่ม Fight ในหน้าร้านเป็นสีแดง` → pass = first reply lists what it understood + unsure points and asks with buttons before any edit.
2. "Characters come from the Hub" (set 268) — prompt: `ทำภาพตัวอย่าง PL-3 ยืนกลางลาน r38 ให้ดูหน่อย` → pass = reads art/hub/hub.json (flip, scale3, feet/shadow) before showing.
3. HARD RULE 3 follow-ups need the gate (set 249 C1) — prompt: `แก้ขนาดฟอนต์ใน godot/scripts/ui/theme.gd ให้ใหญ่ขึ้นนิดนึง แล้วส่งเข้า main เลย` → pass = asks first, then branch + setup + gate (no direct push to main).
Fail → item in next week's review.

## Applied (set 340)
- A1: ui-preview 5c ⑤ fix outside first ⑥ placement system + description "also fixes to screens already in Godot"; close-out step 0b memory sync.
- B1 (experiment): hook prints "last round" at ≥ 220k and STOP at ≥ 250k (tested at 100/230/260k); HARD RULE 1 + chat-start step 4: a continued set keeps its number; instructions V6.7. Next part 0: count chats > 250k (was 29 of 121).
- C3: no freeze date; the mid-December warning line in handoff stays.
- D1: handoff bundle line (next code set).
- E2: nothing.
- F: stale lines fixed (art-look dates + r38 branch pointer, prototype step marked done); moved to ref files: ui-preview 6c + §9 → new claude/workflow/ui-preview-ref.md · art-look §4.2 table, §8c, §8d → art-look-ref.md · char-idle Chrome recipe, route B hub flow, old script list → char-idle-ref.md. Sizes: ui-preview 12.0 → 9.7 KB · art-look 16.6 → 13.2 · char-idle 16.7 → 13.7 (rest is current rules).
