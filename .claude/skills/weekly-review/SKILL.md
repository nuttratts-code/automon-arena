---
name: weekly-review
description: 'Weekly review / workflow audit (รีวิวสัปดาห์ / รีวิวโฟล / ทำ weekly / ตรวจกฎ / กฎถูกข้ามไหม / สกิลไหนไม่ถูกใช้ / ใช้โทเคนเปลือง): corrections + waste, rule compliance, skill/doc usage, token cost → claude/review-…md → A/B per change → edit only after the owner picks.'
---
# Weekly review (D1 + workflow audit)

> Rules: CLAUDE.md "Weekly review" (set 150 D1, sets 152–153) — they win if anything differs (description trimmed set 219 A1).

Report first, edit only after the user picks. Read with grep / `sed -n`, never whole large files. Reply format, labels and buttons: CLAUDE.md + claude/workflow/replies.md.

## 0. Start
`git fetch origin` → read the handoff Relay → push the 🔒 lock line (relay.md) → docs go to main from a clean worktree of origin/main (chat-start step 4; relay.md set 218 A1).

## 0b. Part 0 — progress + 3 numbers (set 250 R2, owner; from retro practice: compare with the plan, track rework, one experiment a week)
Put this first in the report (≤ 15 lines; a cut list from step 1c adds its own block). Numbers are estimates from git — say so.
1. **Plan vs deadline:** open steps of claude/plan-godot-migration.md + build-plan step 7 vs the MVP1.5 target (31 Jan 2027, owner set 344 E2; art P5 not counted). Weeks left · steps left · did any step move this week? Behind → warn + suggest cuts (CLAUDE.md Scope).
1b. **Go / no-go + scope creep (set 368b 2b — idea from Donchitos CCGS milestone-review + scope-check, MIT):** one line `MVP1.5 by 31 Jan 2027: GO / GO WITH CONDITIONS (<which>) / NO-GO / ไม่ได้ตรวจ (<why>)` with the reason. Scope creep = plan items now vs the **baseline** = claude/plan-godot-migration.md §2 steps + build-plan step 7 items at commit `7172c124` (set 344, 10 Dec — the day the 31 Jan target was set; `git show 7172c124:claude/plan-godot-migration.md`): added ÷ baseline, as %. Bands (proposed): ≤ 10 % on track · 10–25 % small creep → targeted cuts (step 1c) · > 25 % → cut or move the date (owner). Baseline unreadable or empty, or the present cannot be counted → `ไม่ได้ตรวจ`, never a computed 0 % (a 0 % next to a missing baseline reads as "on track"; claude/workflow/replies.md "Check results").
1c. **Cut list (set 368b 2a — idea from Donchitos CCGS cut, MIT):** when step 1 says behind or 1b says creep > 10 % (or the owner asks "ตัดอะไรดี"): read the open plan steps + what is already on main, then propose cuts in this order, each with a reason taken from the docs: ① an item CLAUDE.md Scope / build-plan already rules out (MVP2 work, beyond MVP1.5 parity) · ② a built part whose check fails → cut it or polish it · ③ an open item no MVP1.5 parity line or owner decision names. Never propose an item the owner marked keep. The owner picks every cut (AskUserQuestion, multi-select, ≤ 4 per call); nothing is cut without the pick. (**Owner set 397 C3: no freeze date — do not propose one again unless the owner asks.** Old text:) Also propose a **feature-freeze date** before 31 Jan (after it: no new features, only fixes + the polish list) — the owner picks the date, then it goes on plan-godot-migration step 8 "Dates" (daily-brief shows it). Polish rows come only from evidence (a failed check, a run log, the owner's words), each ending `· from: <source>`.
2. **Numbers, this week vs last week** (`git log --since/--until` on origin/main):
   - rework ≈ commits whose subject says fix / follow-up / undo / redo / revert / again / wrong ÷ all commits;
   - landed ≈ commits touching godot/ src/ tools/ ÷ all commits (the rest = docs, samples, art);
   - chats on the PC (set 344 A2): `python .claude/skills/weekly-review/chat_sizes.py` → chats, peak buckets, > 200k / > 250k, median calls, fixed load (first call), context read — this week vs last week (PC only; cloud = "not shown");
   - open decisions: every `open` row in claude/reviews.md + handoff "Open decisions" with its age; > 7 days → list it for the owner.
3. **Did last week's fixes work?** Also every `know-right-if:` line committed since the last review (`git log --since='14 days ago' --grep=know-right-if --format='%h %s%n%b' origin/main | grep -E '^[0-9a-f]{7,} |know-right-if'`, rule-change step 5c): ✓ shown / ✗ not shown / ไม่ได้ตรวจ (not yet checkable). For each item of the previous weekly review: did the same mistake happen again this week (evidence or "not shown")? A repeat = text is not enough → propose a skill step, merge-code check or hook (§3b rule "missed twice").
4. **One experiment:** end the report with ONE recommended change for next week (the item with the biggest effect), and name how next week's part 0 will tell if it worked. Other items stay A/B as usual, but say which one is the experiment.

## 1. What went wrong this week (D1)
- Sources: `git log --since='7 days ago' --format='%h %ad %s' --date=short origin/main` · claude/handoff.md · this week's entries in claude/archive/relay/ · on the PC (set 397 E1): `python .claude/skills/weekly-review/chat_sizes.py --owner [days]` = the owner's own messages + each chat's last question that got no answer. Read it for repeated complaints and lost questions; ask the lost ones again in this review. Never commit or quote its raw output (private chat text). Cloud → "ไม่ได้ตรวจ".
- List each time the user corrected or redid Claude's work, a gate failed first time, a bug was found by the user, or a rule caused wasted work.
- Per item: where the fix belongs (CLAUDE.md · a topic file · a skill · nothing = one-off) + the exact text to add/remove.
- Token use (set 209 A2): if a usage skill is installed (e.g. `anthropic-skills:explain-usage`; set 218 I1: often not), invoke it once; else name the biggest reads of this chat and put the biggest sink + a cheaper way in the report (it sees this chat only — a hint, not the week's total).

## 2. Workflow audit — scope
- Always: CLAUDE.md, claude/workflow.md, claude/workflow/*.md, claude/ops-rules.md, .claude/skills/*/SKILL.md, claude/handoff.md, claude/instructions.md, claude/reviews.md.
- Deep checks only for the docs changed this week:
  Cloud clones are shallow (set 218 I1: 58 commits) → first `git fetch -q --shallow-since="$(date -d '8 days ago' +%F)" origin main`.
  `B=$(git rev-list -1 --before='7 days ago' origin/main); [ -n "$B" ] || B=$(git rev-list --max-parents=0 origin/main | tail -1); git diff --stat $B origin/main -- CLAUDE.md claude/workflow* claude/ops-rules.md .claude/skills`
  (the fallback is the first commit, for when the history is younger than 7 days). A full deep audit of everything only when the user asks for it.
- **Full doc audit recipe (set 318, owner A2):** 4 groups — ① rules & workflow (CLAUDE.md, workflow/*, skills, hooks) · ② Thai game docs vs code (combat/tribe/shop-merge/build-plan vs src/core) · ③ art / UI / plans (art-style, ui-patterns, plan-*.md, *-ref.md) · ④ old reviews + READMEs. Report `claude/review-YYYY-MM-DD-docaudit.md`: every item = FACT (provable → fix without asking) or DEC (owner picks A/B), with file:line + evidence, plus an "unread" list per group. Run it inline across 2 chats (one or two groups each) — set 318 used 4 subagents: ~1.1M tokens and the account 5-hour limit cut them short. Re-check each item before fixing; fold in any parallel docs branch first.

## 3. Audit checklist (each point found a real problem in sets 152–153)
1. **Same rule in several places** → drift. Grep the key phrases (gate, publish, close-out, 🔒, CI, AMCFG1, merge, measure) across the docs; the full text should live in one place and the others only point to it.
2. **Rule against rule:** a rule whose literal trigger fires on another rule's routine step (e.g. close-out "every merge to main" vs the lock-line push to main at chat start). Check: ask up front vs ~15 turns; merge without asking vs "user OK"; who may publish.
3. **Rule a chat never sees:** a rule written only in a topic file whose "open when" in CLAUDE.md does not cover the moment it applies (e.g. the lock line was only in relay.md).
4. **Rule impossible in some state:** e.g. CI check on a docs-only commit (CI skips claude/**, art/**, *.md — .github/workflows/tests.yml) · check ① with an old results/latest.
5. **Doc vs code:** every script/command named in the docs exists:
   `grep -ohE '(tools|lab|tests)/[a-z0-9_-]+\.(mjs|js|py)' CLAUDE.md claude/workflow.md claude/workflow/*.md claude/ops-rules.md .claude/skills/*/SKILL.md | sort -u | while read f; do [ -e src/$f ] || [ -e godot/$f ] || [ -e tools/asset-hub/$f ] || [ -e $f ] || echo MISSING $f; done` (a path written `<branch>:path` lives on a sample branch — check it with `git ls-tree -r --name-only origin/<branch>`)
   · claims like "X uses Y" checked with grep of imports (e.g. which lab tools import runPlayStats) · bootstrap modes and flags (`grep -n "mode ===" src/tools/bootstrap.mjs`) · times and counts in docs (gate, botgen, bot teams) vs code or the last real run.
5b. **Missed ripples (set 186 A1):** this week's fixes that were found AFTER a set closed ("doc said X, game never did", old name in a test, stale version) → which ripple.md map row would have caught it; add/extend that row. Commits on main without a `ripple:` line that changed behaviour/values/names → list them.
6. **Stale text:** tool names that no longer exist (e.g. `get_artifact`) · links to moved sections ("CLAUDE.md 'X'") · paths (archive folders) · numbered handoff items that no longer exist · "Project only" style notes · old decisions overruled by newer ones.
7. **Review hygiene:** every claude/review-*.md has a row in reviews.md · drafts "waiting for the user" are listed in handoff "Open decisions" · decided/applied files are moved to claude/archive/reviews/ (except "decided (kept: linked)" ones that code or rule docs link to, reviews.md header, set 318) · after `git mv`, grep the old name and fix references.
8. **Thai summary (set 220 D1):** claude/instructions.md is regenerated HERE, once per weekly review, from the current CLAUDE.md (not after every CLAUDE.md change; the owner asks → any time).
9. **handoff:** Relay = newest 2 sets + open WIP sets (set 211 B1) · no finished lines left in the Relay · Publish line = current only · counts/facts in State still true · set numbers not used twice (a duplicate = parallel chats → tell the user).

## 3b. Rule compliance — were the rules actually followed? (set 158, user request)
The audit above checks the TEXT of the rules; this checks the WORK of the week against them. Sources: this week's Relay entries (handoff + claude/archive/relay/) and `git log`/`git diff` on origin/main — the transcripts are on the PC only, so a rule with no trace counts as "not shown" (say so, don't call it proven). Per set of the week:
1. **UI (ui.md / skill ui-work):** `git log --since='7 days ago' --format=%h origin/main -- src/game src/lab/balance 'src/*.template.html' src/lab/*.template.html godot/scenes godot/scripts/ui 'tools/asset-hub/*.html' 'tools/asset-hub/*.js' tools/asset-hub/style.css` → each of those sets' Relay line has the ui-work step 6 tag (`UI: design skill ✓ · shots … ✓ · critique ✓`); reset/delete buttons were asked up front (no "built twice").
2. **Gate (HARD RULE 3/5):** every code merge names GATE: PASS on that commit; a first-run FAIL or "re-run PASS" has its cause written down (set 149 did not).
3. **New core/game files (HARD RULE 2):** `git log --since='7 days ago' --diff-filter=A --name-only --format= origin/main -- src/core src/game` → each one is in `CORE` in src/build.mjs.
4. **Values (HARD RULE 6):** a set that changed game values has its cfgdiff review file + the "cells to set back" user todo; boss values written only after a shown before/after (bossrun --fit report → user picks; set 170).
5. **Publish:** each publish names its gate commit + CI green (set 153 G1) and updated the existing Links URL.
6. **Relay / lock:** every set number is unique · each chat pushed a 🔒 line and none is left after its close-out · Relay = newest 2 sets + open WIP sets.
7. **Close-out (HARD RULE 1):** each merged code set ended with a close-out that printed the skill check (`สกิลใหม่: …`).
8. **Doc versions:** a Thai rule doc / CLAUDE.md changed → its version line bumped, claude/instructions.md regenerated at this review (set 158 B2 + set 220 D1), and handoff "Doc versions" matches the file headers:
   `for f in combat-rules tribe-rules shop-merge-rules build-plan instructions; do h=$(sed -n 3p claude/$f.md | grep -oE '^V[0-9.]+'); grep -q "$f $h" claude/handoff.md || echo "DIFF $f file=$h"; done`
9. **Measure:** measured only with permission (or a mechanic change), with a measure-log entry.
10. **Review skills (set 209 A2):** UI sets' Relay lines carry `critique ✓`, code merges `review ✓`, each publish names its security-review result; a set that touched src/core or godot/scripts names `Godot tests n/n (golden)` (skill port-parity).
11. **Regression tests (set 368b 1b):** every bug-fix merge this week names `regression test ✓ (seen failing)` or why not (find-cause step 4).
Every point above is ✓ / ✗ / `ไม่ได้ตรวจ (<why>)` — no evidence found (Relay line trimmed, git log empty, file moved) is ไม่ได้ตรวจ, never ✓ (claude/workflow/replies.md "Check results", set 368b 1a).
Each miss → a report item: rule · set · evidence · why it was missed (rule not seen at that moment / trigger unclear / step forgotten) · where the fix belongs (skill description or step · merge-code check · hook · CLAUDE.md), with A1/A2 options. A rule missed twice → recommend moving it into a skill step or a merge-code check rather than adding more text.

## 3c. Skill lint (set 368b 6a — idea from Donchitos CCGS skill-test static mode, MIT)
The skill set is derived, not listed: `ls .claude/skills/*/SKILL.md` (a new skill cannot slip outside the check by not being on a list). Descriptions in one read: `for f in .claude/skills/*/SKILL.md; do echo "$(basename $(dirname $f)): $(sed -n 's/^description: //p' $f)"; done`. Per skill, each point ✓ / ✗ / `ไม่ได้ตรวจ (<why>)`:
1. **Trigger words:** the description holds the words the owner actually types (Thai + English) and what it is NOT for.
2. **Overlap:** two descriptions sharing distinctive trigger words → name the owner request that would reach the wrong skill (the "skill descriptions clash" worry); fix by moving the word to one skill and pointing from the other.
3. **Result words:** a skill that checks or judges names its results (✓ / ✗ / ไม่ได้ตรวจ, GATE: PASS/FAIL, PROCEED / PIVOT / KILL…) and its ไม่ได้ตรวจ path (claude/workflow/replies.md "Check results").
4. **Inputs guard:** missing input → the skill says stop + tell the owner, never an empty report.
5. **Ask before write:** a skill that edits files or runs writing commands has the owner-yes step (set 299 / 339j), or is docs-only / read-only by design.
6. **Hand-off:** it ends with the next skill or step (merge-code, close-out…).
7. **Rules pointer:** the `> Rules: … win` line names a doc that still exists.
Each ✗ → a report item (A/B), same as §3b.

## 4. Report
- Write claude/review-YYYY-MM-DD-weekly.md: part 0 (§0b), part 1 items, then audit items. Each item = label A, B… · where (file + line) · the problem with evidence · options A1/A2… with a recommendation. Pure wording fixes can be grouped into one item.
- Commit + push to main (docs-only). Explain in Thai chat, then the AskUserQuestion buttons (max 4 per call).

## 5. After the user picks
- Apply with exact-string edits; bump each changed doc's version line (small +0.1); CLAUDE.md changed this week → regenerate claude/instructions.md once at the end of this review (set 220 D1).
- Mark the review DECIDED, `git mv` it to claude/archive/reviews/, add/flip its row in reviews.md.
- handoff: add the set to the Relay (move the oldest to claude/archive/relay/), update Doc versions; code fixes found by the audit go to "งานรอรวม", not into this docs set.
- Every push to main goes from a clean worktree of origin/main (relay.md set 218 A1); `git cherry-pick` has no `-q` (a failed cherry-pick silently skipped the push in set 218).
- Push to main. Push rejected → `git fetch` + `git merge origin/main` (never rebase), read the incoming commits first (another chat may be working → tell the user).
- Docs-only = no gate; docs-only commits do not trigger close-out by themselves (HARD RULE 1 B1) — the other triggers (~15 turns, 200k tokens, owner says done) still apply.

## 6. Cost
- **Every weekly review = round 1 → round 2 (§7) → round 3 (§8), always in that order (owner set 249).** Rounds 2–3 may run in the next chat (round 1 ends with close-out → the paste-prompt names "รีวิวสัปดาห์ รอบ 2+3"). If a round would need reading code tool by tool, say so in 1–2 Thai lines (cost vs benefit) but still run it unless the owner says skip.
- Sets 218–220 ran all three rounds below in one chat (owner asked each one) — fine for docs-only work, but end with a new-chat paste-prompt.

## 7. Round 2 (always after round 1, owner set 249) — skill + doc usage audit (set 219; owner: "สกิลไหนไม่ถูกเรียกใช้ ใช้น้อย/เยอะ กฎไหนถูกข้าม ขัดกัน/ซ้ำกัน")
Evidence = git + Relay archives only (say "not shown ≠ unused"). Steps:
1. **Usage per skill:** for each `.claude/skills/*/SKILL.md` → born date (`git log --diff-filter=A`), edit count, mentions in commit messages + `claude/archive/relay/*.md` + handoff. Group: heavy · used this week · dormant (name the freeze/decision that parked it) · never run. Also total size of all `description:` lines (loaded every chat; keep each ≤ 400 chars, set 219 A1).
2. **Docs nobody points to:** for each claude/*.md + claude/workflow/*.md → last commit date, commits this week, how many of CLAUDE.md / skills / handoff / workflow name it. 0 refs + finished → archive (set 219 H1). Finished plan files still in claude/ → archive.
3. **Skipped steps:** per set, the Relay line carries the markers the skills ask for (`critique ✓`, `review ✓`, `ripple ✓`, `Godot tests n/n`, tell count in notes.md). A step skipped every time = the step is wrong for that kind of work → narrow it (set 219 B1), don't just repeat it.
4. **Overlaps:** compare the `Use when / Not for` of skills that share an area (ui-work · ui-preview · ui-patterns · art-look · asset-3d; sim-play · godot-play; publish-pages · godot-release; merge-code · port-parity). A set that did one area's work under another skill = overlap (set 217: arena look under ui-preview → moved to art-look §8). The same how-to in ≥ 2 skills (e.g. Godot binary) → one place + pointers (gdscript.md §7).
5. **Rule vs practice:** HARD RULE text vs what the work does (e.g. `ripple:` on every commit vs only on merges → E1 set 218). Rules that stop the owner by design (sample loops) must be on CLAUDE.md's allowed-stop list (set 219 G1).
6. **Outside-material check:** assets/tools with licence "UNVERIFIED" in art/PROVENANCE.csv (also on sample branches: `git show <branch>:art/PROVENANCE.csv`) → research the terms (WebSearch, sources in the review), then the owner decides; an owner exception to HARD RULE 9 ② is written in security.md part 2 with the accepted risk + conditions (set 219 D).
7. **Lost files:** a branch reset/undo on main (e.g. 0455397) → `git diff <undo>^ <undo> --stat -- .claude CLAUDE.md claude` to find skills/docs it deleted; restore docs to main (set 218 B1).

## 8. Round 3 (always after round 2, owner set 249) — token cost vs result (set 220; owner: "จุดไหนใช้เปลืองและไม่คุ้มกับงานที่ออกมาที่สุด")
Claude cannot see token counts → rank by file bytes + counts, label them estimates. Table columns: where · size/count · what came out (landed on main? decided? parked?) · verdict. Check each time:
- **Fixed load per chat** (median first call from `chat_sizes.py`, set 344 A2): CLAUDE.md bytes · Relay hook output · all skill descriptions · handoff.md.
- **Chats got bigger → compare the same kind of work first** (chats that run the Godot sample vs the rest, both periods), then blame a rule or tool; set 409: the sample chats always took ~150k, there were just more of them. Stopping a chat right at 200k saves nothing: opening + closing one costs ~2.0M tokens read.
- **Subagent work:** anything that starts subagents (each re-reads CLAUDE.md + sources). The brainstorm skill was deleted for this (set 220 A, owner order) — ideas are answered in the chat now.
- **Loops:** sample/look rounds per set (rounds, chats, screenshots read as images) vs what reached main.
- **Rewrites:** files regenerated often (instructions.md → only at the weekly review, set 220 D1).
- **Big skill bodies (> 8 KB):** reference text (sources, lessons, trade-offs) → `claude/workflow/<skill>-ref.md`, heading + pointer stays so section numbers still work (set 220 E1).
- Owner's standing answers (do not re-propose): look loops are rare → leave (B, set 220) · CLAUDE.md pointers were tried and got skipped → keep full rules in CLAUDE.md (C, set 220).

## 9. Monthly rule test in a fresh chat (set 250 R2)
First weekly review of each month only, after the rounds → steps in `claude/workflow/weekly-review-ref.md` §9 (moved set 304 F1).
