# Weekly review — 3 – 10 Dec 2026 (set 344) · DECIDED 10 Dec: A1 (experiment, replaces C) · B1 · C3 · D1 · E2 (31 Jan 2027) · F = owner ran the 3 tests: pass — applied set 344

Numbers are estimates from git (origin/main + origin/claude/r38-port-325) and the PC chat transcripts (file date in the window). "Not shown" ≠ proven.

## Part 0 — progress + 3 numbers

**Plan vs deadline (MVP1.5 = 31 Dec → 21 days, 3 weeks left).**
| Date (plan-godot-migration) | Step | Status 10 Dec |
|---|---|---|
| 4 Dec | shop screen ทำจริง | ✅ merged 30 Nov |
| ~~14 Dec~~ | r38 arena port | date removed by owner (set 339n, 8 Dec: port only on the owner's order). Branch `claude/r38-port-325`: 158 commits ahead of main, 79 code commits this week, merge prep GATE: PASS 6 Dec (342g) → owner A2 "fix all first, merge once" |
| 21 Dec | itch.io Draft | waits for the 3D step (set 205 pick) |
| 31 Dec | MVP1.5 | needs step 8 on main + itch.io → item E |

**Numbers** (this week vs last week, same keyword method):
| | 3 – 10 Dec | 26 Nov – 3 Dec |
|---|---|---|
| commits on main | 311 | 229 |
| rework keywords | 35 = 11 % — most are sample-round bug fixes inside the loop; real rework ≈ 5: price move reverted (339j, unasked edit), placement mocks redone on the newest sample (339l), merge orb fixed twice before the cause was found (342zc → 342zd), step 0a added and undone the same day (owner, 6 Dec), Relay entry in the wrong archive (342h) | 20 = 9 % |
| landed on main (godot/ src/ tools/) | 3 = 1 % (one merge: hub card tab ee8da81f) — but 79 code commits on the r38port branch | 19 = 8 % |
| code merges with GATE: PASS + `ripple:` + CI green | 1/1 (run 47549601485 ✓) | 9/9 |
| set numbers used | 9 (336–344); sets 339 + 342 = 286 of 311 commits | 37 |
| chats on this PC | 156 · median 102 calls · peak > 250k: **15** · context read 2.49 B | 168 · median 146 · > 250k: **53** · 4.21 B |
| fixed load (first call, median) | 87k | 89k |

**Open decisions > 7 days:** hub-code review (29 Nov, 11 d — owner E2 last week = leave) · rune names (owner set 251: later) — both as chosen.

**Did last week's fixes work?**
| Last week | Again this week? |
|---|---|
| A1 memory rules → skill line + close-out 0b memory sync | mostly ✓: 11 memory files written 4–10 Dec, 9 have a doc line (CLAUDE.md, ui-preview 5c/§11, ui.md). **2 missing**: `standard-glow-recipe` (5 Dec), `zoom-check-frames` (8 Dec) → item A (4th week → mechanical check) |
| B1 experiment (hook 220k/250k, continued set keeps its number) | **worked**: chats > 250k 53 → 15, set numbers 37 → 9, context read −41 %. Owner then tightened to 200k (339b, 4 Dec) → item C |
| C3 no freeze date | moot: owner removed the r38 date (339n) |
| D1 `idle_preview.gd.uid` → next code set | still untracked, waits in the bundle (no main code set touched godot/) ✓ as planned |
| E2 hub code review: leave | still open 11 d, as chosen |
| F skill trims | held: art-look 13.4 KB, char-idle 13.7 KB; ui-preview 9.7 → 11.4 KB (owner rules 5c ⑤–⑧ added — they belong there) |
| Monthly rule test (3 prompts, 3 Dec) | no trace that it was run → item F |

**Experiment for next week → item C** (size check also mid-turn). Next part 0 counts chats that peaked > 230k (this week **30 of 156**; target ≤ 8).

## Part 1 — what went wrong this week

### A. Two owner rules still only in memory (4th week; missed twice → mechanical check)
`standard-glow-recipe` (every glow/blink: additive core + halo, Gaussian to 0, smooth noise 55–100 %, research, never guess) and `zoom-check-frames` (new/reused painted plate → ×3 zoom in every state before showing; one baked texture per size, no scale effects): grep 0 hits in CLAUDE.md / skills / workflow. Close-out 0b exists but was skipped in those two chats. The 2nd account / a cloud chat never sees them.
- **A1 (rec):** ① copy both now (glow → art-look + ui.md · zoom-check → ui-preview 5c) ② every memory file gets a last line `Doc: <file §>` ③ SessionStart hook prints `⚠ memory without Doc: <names>` (one grep, PC only, silent elsewhere). Docs/tooling only.
- A2: only ① (copy now).
- A3: leave.

### B. UI marker missing on the one UI merge (merge-code has no check)
Set 342 hub tab การ์ดร้านค้า (tools/asset-hub/*.js, ee8da81f): Relay line has `review ✓ · ripple ✓` but no `UI: design skill ✓ · shots ✓ · critique ✓` (ui-work step 6, §3b.1). Not shown whether the design skill / critique ran.
- **B1 (rec):** merge-code step 5 (the step that checks `ripple:`) also checks: diff touches UI paths (list from weekly-review §3b.1) → merge commit or Relay line carries the UI marker, else stop and run ui-work steps 5–6.
- B2: nothing (watch next week).

### C. Chats still run past the 200k stop — the hook only looks when the owner writes ← **experiment**
Peak size, 156 chats: < 170k 38 · 170–200k 51 · 200–215k 17 (normal close-out cost) · **215–230k 21 · 230–250k 15 · > 250k 15**. Owner rule 339b (4 Dec): STOP at 200k. Cause: `.claude/hooks/prompt-rules.sh` is a UserPromptSubmit hook — it measures only when the owner sends a message. One long turn (a Godot sample round = 30–60 calls) starts at 185k and ends at 240k without any warning. Rough cost: the 51 chats past 215k ≈ 4 % of the week's context.
- **C1 (rec):** same size check in a PostToolUse hook: reads only the tail of the transcript, prints `⛔ STOP — 200k: finish this step, push, close-out` once when the chat crosses 200k (and every +10k after), silent below. Owner limits unchanged. Docs/tooling only.
- C2: keep the per-message hook, but lower its numbers (warn 160k, stop 185k) — owner's numbers change.
- C3: nothing.

### D. CLAUDE.md grew 23.7 → 26.4 KB in one week (+11 %)
7 owner rules added (200k limit, no write without a yes, no side sessions, opusplan model, cheaper subagents, home folder ff, open the program). Fixed load 87k vs last week's 90k ceiling → 3k headroom; another week like this passes it. Much of the growth is history inside the rule lines (e.g. HARD RULE 1 carries the 250k/300k/250k/200k saga with cost estimates; set numbers and dates in brackets).
- **D1 (rec):** move only the history (old thresholds, cost estimates, "after X happened" stories) into `claude/archive/claude-md-history.md`; every rule keeps its full text in CLAUDE.md (owner standing answer C, set 220). Estimated −3 to −4 KB ≈ 1k tokens on every call (~16k calls/week).
- D2: leave.

### E. MVP1.5 target 31 Dec — 21 days, the 3D step waits for the owner's order
CLAUDE.md Scope: behind plan → warn + suggest cuts. Step 8 (r38 3D scene) is on a branch with GATE: PASS but not merged by owner choice; step 9 itch.io Draft (21 Dec) waits for step 8. This is a fact for the date only — not a port reminder (owner 339n).
- E1: keep 31 Dec as is.
- **E2 (rec):** owner sets a new MVP1.5 date (e.g. 31 Jan 2027) so daily-brief stops comparing against a date nobody steers by.
- E3: keep 31 Dec but drop itch.io from it (MVP1.5 = Godot build merged on main).

### F. Monthly rule test of 3 Dec — no result written down
Three test prompts for a NEW chat (ask-before-deciding · characters from the hub · HARD RULE 3 follow-ups) were listed in the 3 Dec review; no Relay/review line says they ran.
- F1: owner ran them → tells Claude pass/fail per prompt; fails become items.
- **F2 (rec):** not run yet → run them this week (3 short new chats, stop after Claude's first reply).
- F3: skip until January's first review.

### Watch list (no question)
- 342zb/zc: merge orb "fixed" before the cause was proven; owner "still wrong" → find-cause at 342zd. The rule exists (memory `look-at-the-flaw-first` → ui-preview 5c, HARD RULE 5). First miss since the rule → watch; a repeat next week → a ui-preview step.
- Home folder 131 commits behind main (found set 343) → new chats loaded an old CLAUDE.md/skills; fixed (chat-start 4b + hook). Next week: the hook warning should never appear.

## Part 2 — audit + rule compliance (facts → fixed without asking, after the picks)
- `.claude/skills/close-out/SKILL.md:11` says "the hook warns from 220k" — stale since 339b (170k warn / 200k stop).
- claude/instructions.md is V6.7 (3 Dec) but handoff says "instructions V6.8"; CLAUDE.md changed 7 times this week → regenerate once at this review (set 220 D1).
- Doc-vs-code script check: 4 hits, all false (paths written relative to claude/preview-set*/ folders, or `bossref.mjs` matched as `.js`). Nothing missing.
- Review hygiene: 5 review files in claude/, all have rows in reviews.md. art/PROVENANCE.csv: 0 UNVERIFIED rows.
- Compliance: 1 code merge (GATE ✓ ripple ✓ review ✓ CI ✓, UI marker ✗ → item B) · no values changed · no publish · no measure · new src/core files: none · lock lines: none left open except this set's.

## Round 2 — skill + doc usage (commit-message mentions, main + r38port, 3 – 10 Dec)
close-out 109 (≈ one per chat) · find-cause 9 · ui-preview 9 · chat-start 5 · weekly-review 5 · art-look 4 · merge-code 4 · char-idle 2 · port-parity 2 · ui-patterns 2 · asset-3d 1 · balance-import 1 · daily-brief 1 · godot-play 1 · ui-work 1. Zero: ci-check (called inside other skills), godot-release (owner order only), measure-balance + sim-play + publish-pages (dormant: web frozen), rule-change (no game-rule change this week), scratch-cleanup. godot-play is still "draft, never run live". All descriptions ≤ 360 characters (limit 400); total 8.2 KB. No new overlaps found.

## Round 3 — token cost vs result (estimates)
| Where | Size / count | What came out | Verdict |
|---|---|---|---|
| Sample rounds 339u + 342 | ~286 commits, most of 156 chats | 1 hub merge on main; 79 code commits on r38port; many owner-OK'd sample pieces | owner design (standing answer B: loops stay; port on owner's order) — no proposal |
| Calls past 200k | 51 chats ≥ 215k | nothing extra | item C |
| Fixed load per call | CLAUDE.md 26.4 KB · first call 87k | — | item D |
| Close-out per chat | 109 close-out commits, ~6–10 calls each | relay for the next chat | needed; no change |
| weekly-review skill | 16.8 KB (largest skill) | loaded once a week | leave |

## Applied (set 344)
- A1: standard glow recipe → claude/workflow/ui.md (+ art-look step 5 pointer) · zoom-check → ui-preview 5c ⑩ · all 32 memory files end with `Doc: <file §>` (2 say "none": arena-camera-reference = reference, still-latest-recipe = memory only, candidate for char-idle) · SessionStart hook prints `⚠ memory without Doc: line: …` (tested with a temp file) · close-out 0b adds the Doc line. **Experiment for next week (C was declined):** next part 0 counts memory files without `Doc:` (target 0) and owner rules found only in memory.
- B1: merge-code step 5 checks the UI marker when the diff touches UI paths.
- C3: nothing (hook stays per-message).
- D1: 15 history blocks → claude/archive/claude-md-history.md; HARD RULE 1 text now matches owner 339b (200k, close-out without asking) and the 6 Dec paste-message rule (stale "250k" and "New-task card" removed); "~96k" → "~87k". CLAUDE.md 26.5 → 25.1 KB (−1.4 KB, less than the 3–4 KB estimate: most lines carry rule text, not history).
- E2: MVP1.5 target 31 Jan 2027 in CLAUDE.md Scope, build-plan V1.63 (also: r38 "14 ธ.ค." → on the owner's order, set 339n), plan-godot-migration, chat-start, daily-brief (itch.io warning from 10 Jan 2027), weekly-review, art-look, handoff. **Not changed:** plan step 9 "itch.io Draft by 21 Dec" (owner set 304 X1) — ask the owner if it should move with the target.
- F: monthly rule test of 3 Dec = 3/3 pass (owner, 10 Dec).
- Facts: close-out mid-set trigger text (220k → 170k/200k) · instructions.md V6.8 synced to this week's CLAUDE.md changes (edited sections only).
