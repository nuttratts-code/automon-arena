# Review 2026-12-16 · set 368 · Donchitos/Claude-Code-Game-Studios vs our workflow

Source: Donchitos/Claude-Code-Game-Studios (MIT) commit abc0de79, read-only via `gh api` by 4 sonnet subagents (owner A1 B1 C1 D1): 49 agents · 78 skills · 18 hooks · 14 rules + WORKFLOW-GUIDE, COLLABORATIVE-DESIGN-PRINCIPLE, studio-tests. Ideas only — no text, template, hook or script copied (set 300/363 rule). Depth: frontmatter + headings for all; full bodies only for ~12 files (creative-director, prototyper, qa-tester, godot-gdscript-specialist, technical-artist, gate-check, cut, dev-story, consistency-check, design-review, team-combat, skill-test, skill-improve, smoke-check); hook behaviour from their hooks-reference doc.
Already taken earlier: set 363/366 (ux-design, ux-review, team-ui, art-bible + ux/ui/accessibility/art agents → ui-patterns §9 D1–D8) · set 367b (engine-reference/godot → gdscript.md §9).

## Their system in one paragraph
3-tier studio of 49 agents (directors on opus → leads → specialists on sonnet/inherit; "reports to / delegates to" lines; only engine leads may spawn). 78 skills with rich frontmatter (allowed-tools, per-skill model, argument-hint), numbered phases, long parts in references/, CONTRACT files for hand-offs, fixed verdict words with NOT ASSESSED everywhere. 7-phase pipeline (concept → release) with /gate-check between phases, 3 rigor tiers, 3 automation modes (collaborative / guided / autonomous). Protocol: question → 2–4 options → decision → draft → "May I write this to <path>?". Hooks: 15 wired (PreToolUse guards on commit/push/write/read, PostToolUse asset/skill checks, Stop session log + subagent cost tally, Subagent logs); deliberately NO UserPromptSubmit hook (token cost per turn). Rules: 14 files path-scoped via `paths:` (load when a matching file is read). studio-tests: a catalogue + one behavioural spec per skill/agent, judged by Claude reading the skill (no scripts), rubric per category.

## Table per part — have / lack / clash
Legend: HAVE = we have it (our name) · PART = partly · LACK = we lack it · CLASH = breaks one of our rules. Pick = owner A/B round set 368.

### Part 1 · Checks and verdicts
| # | Idea (their source) | Us | Notes |
|---|---|---|---|
| 1a | "ไม่ได้ตรวจ / NOT ASSESSED" as a legal result in every check, ranks above pass, below fail, reason named; + stop when inputs are missing instead of writing an empty report (19 skills, rule skill-authoring) | PART — only ui-patterns D5 / ui-work | add to merge-code, port-parity, find-cause, weekly-review, balance-import, godot-play, daily-brief |
| 1b | Every fixed bug gets a test that would have caught it; watch it FAIL on the unfixed code first (regression-suite, rule test-standards) | LACK | find-cause + merge-code; fits HARD RULE 5 |
| 1c | Check skills never auto-fix (smoke-check) | HAVE (find-cause, HARD RULE 5) | — |
| 1d | Smoke check before hand-off (smoke-check) | HAVE (merge-code gate: setup → ui_smoke) | — |

### Part 2 · Plan, scope and deadline (MVP1.5 31 Jan 2027)
| # | Idea | Us | Notes |
|---|---|---|---|
| 2a | Cut list: read plan + what is built → each cut with a reason, owner picks every cut, feature-freeze date (cut) | PART — CLAUDE.md "warn + suggest cuts" only | as a weekly-review part 0 step or own skill |
| 2b | Milestone go/no-go + scope-creep % vs the baseline, no "0 %" when the baseline is missing (milestone-review, scope-check) | PART — weekly-review part 0 | extend part 0 |
| 2c | Readiness check at set start (criteria clear, no open questions) + done verdict at close-out COMPLETE / WITH NOTES / BLOCKED (story-readiness, story-done) | PART — ask-up-front rule, close-out | adds 2 lines to chat-start step 6 + close-out |
| 2d | Vertical slice: prove shop → fight → result end-to-end in Godot before polishing parts (vertical-slice) | LACK | changes plan-godot-migration order → rule-change, owner decides |
| 2e | Tech-debt register with priority (tech-debt) | PART — handoff "งานรอรวม", pending.md | probably not needed |

### Part 3 · Docs, decisions, consistency
| # | Idea | Us | Notes |
|---|---|---|---|
| 3a | Registry of named things (rule ids, names, key values) as the grep anchor; after a change: change summary → stale-copy list → pick per item (consistency-check, propagate-design-change) | PART — ripple.md map, HARD RULE 8, cfgdiff | extend ripple.md; no new file unless owner wants |
| 3b | Review verdict + date stamped into the reviewed doc (design-review) | LACK | one line at the end of each Thai rule doc after a review |
| 3c | Decision line "we'll know this was right if …" logged with each decision (creative-director) | LACK | rule-change step |
| 3d | Spike mode: one question, a time cap, ends PROCEED / PIVOT / KILL (or ไม่ได้ตรวจ if nobody played it) (prototype, prototyper) | PART — sample rounds | for Godot/look experiments; their worktree isolation = side session → not taken |

### Part 4 · Godot
| # | Idea | Us | Notes |
|---|---|---|---|
| 4a | Scene/resource hand-edit limits: keep `format=`, unique ids, never invent `uid://`, never edit `.uid`, re-import after a hand edit (rule scene-files) | PART — gdscript.md line 39 (.gd.uid commit) | gdscript.md new short section |
| 4b | Per-VFX performance budget + named reduction steps when over (technical-artist, perf-profile) | LACK | art-look |
| 4c | Static typing everywhere (godot-gdscript-specialist) | ? not checked | check gdscript.md before writing |

### Part 5 · Hooks (we write our own code; ideas only)
| # | Idea | Us | Notes |
|---|---|---|---|
| 5a | Read guard: whole-file Read of a doc > ~40 KB is refused and the headings are returned, so the retry reads one section (validate-read) | LACK — rule text only ("grep the rule id") | combat-rules 92 KB, shop-merge 62 KB; new PreToolUse hook (small, ours) |
| 5b | Deny list in settings: recursive rm, force push, reset --hard, git clean, .env read (settings.json) | PART — rules in text only | settings edit = stronger safety, owner's file |
| 5c | Warn before push to main / tag / release (validate-push) | CLASH — docs go straight to main | not recommended |
| 5d | Windows toast when Claude waits for a permission or is idle ~1 min (notify) | LACK | optional comfort |
| 5e | Subagent call log + cost tally (log-agent, session-stop) | LACK | low value: we rarely use subagents |
| — | Info: they avoid a per-prompt hook for token cost; ours prints a digest every message (owner rule set 299) | — | no change proposed |

### Part 6 · Skill system
| # | Idea | Us | Notes |
|---|---|---|---|
| 6a | Skill lint checklist (in weekly-review): description has trigger words, no overlap with another skill's description, verdict words, ไม่ได้ตรวจ path, inputs guard (skill-test static, rule skill-authoring) | PART — weekly-review usage per skill | docs-only checklist; answers the "skill descriptions clash" worry |
| 6b | Long fixed parts in a reference file, SKILL.md stays short | HAVE (workflow/*-ref.md) | — |
| 6c | Per-skill behaviour specs + test catalogue + improve loop (studio-tests, skill-improve) | LACK | overkill for 22 skills; 6a covers the cheap part |
| 6d | Path-scoped rules (`paths:` frontmatter) loading on file read | PART — topic table "open when" | CLASH-ish: misses new-file work, changes how rules load |

### Not taken (clash or out of scope)
49-agent hierarchy and every team-* skill (needs many subagents → OK-first rule) · autonomous mode (breaks "ask before every edit", set 299/339j) · sprints/epics/stories/estimates (team ceremony) · prototyper worktree isolation (side session) · Unity/Unreal/C#/network/live-ops/audio/narrative parts · update-check, registry/asset hooks · copying any hook or script (set 300/363).

## Owner picks (set 368)
Owner picked (16 Dec): **1a 1b · 2a 2b 2c 2d · 3a 3b 3c 3d · 4a 4b · 5a 5b 5d · 6a**. Not taken: 5c 5e 6c 6d (+ the "Not taken" list). Owner E2: this chat records picks only; writing goes to new chats.
- **368b (docs only → main):** 1a (merge-code, port-parity, find-cause, weekly-review, balance-import, godot-play, daily-brief) · 1b (find-cause + merge-code) · 2a + 2b (weekly-review part 0) · 2c (chat-start step 6 + close-out) · 3a (ripple.md) · 3b (Thai rule docs, after-review line — check rule-change first) · 3c (rule-change) · 3d (art-look §8 / ui-preview: spike note) · 4a (gdscript.md; also check 4c static typing there) · 4b (art-look) · 6a (weekly-review checklist). Before writing each pick, open that CCGS source file yourself via gh api (subagents read only headings for most). Ripple line on the commit. Set 369 (hallmark ideas → ui-patterns V2.11) landed the same day: read it before touching ui-patterns.
- **2d** = plan order change (vertical slice shop → fight → result first) → skill rule-change: options + owner pick before claude/plan-godot-migration.md changes.
- **368c (code → branch + test):** 5a PreToolUse Read guard (our own script, > ~40 KB whole-file read → refuse + print headings; ranged read passes) · 5d Notification toast · 5b deny list in .claude/settings.json (recursive rm, force push, reset --hard, git clean). Ideas only, no CCGS code; security line per HARD RULE 9.

## 368b result (16 Dec, owner A1 B1 C1 D1) — done
Commits on main: 267c6994 G1 (1a 1b) · c92834ef G2 (2a 2b 6a) · 7dc859de G3 (2c) · fc2c514a G4 (3a 3b 3c) · 242cfdb4 G5 (3d 4b) · b6dbe852 G6 (4a 4c). Each source re-read via gh api; ideas only.
Claude's own calls (owner may keep or change): ① baseline for scope creep = plan-godot-migration at 7172c124 (set 344, the day 31 Jan was set) · ② creep bands ≤10 % / 10–25 % / >25 % (proposed) · ③ know-right-if lives in commit messages + Relay, not in Thai docs · ④ Anchors table rows in ripple.md · ⑤ spike answers use the owner-pick words PROCEED/PIVOT/KILL (CCGS spike mode itself says YES/NO/PARTIAL) · ⑥ VFX budget items listed, numbers left (ค่าเสนอ) until owner OK · ⑦ typed Dictionary not required (code has none) · ⑧ the full ไม่ได้ตรวจ rule lives in replies.md (ui-patterns §9 D5 untouched, set 369b lock).
Found, not fixed (outside picks): close-out step 3 MVP1.5 countdown still says "31 Dec" (target 31 Jan 2027, set 344 E2) → handoff งานรอรวม.
Left: 368c (5a 5b 5d hooks/settings, branch + test) · 2d (rule-change).

## 368c result (16 Dec, owner A1 B1 C1 D1, branch claude/hooks-368c)
- 5a read guard: .claude/hooks/read-guard.{sh,py} (PreToolUse Read; claude/**/*.md > 40 KB whole-file → exit 2 + headings) · 5d toast: .claude/hooks/notify.{sh,ps1} (Notification permission_prompt|idle_prompt) · 5b: settings deny (force push, reset --hard, git clean; Bash + PowerShell) + ask (rm -r*, Remove-Item -Recurse) · A3: close-out countdown → 31 Jan 2027.
- Checks: ✓ read guard 12 fake inputs (big whole / forward + back slashes / archive subfolder → blocked · ranged, limit-only, small, non-md, outside-repo claude/, other tool, bad JSON, missing file → pass) · ✓ toast API runs without error (ps1 copy with errors shown) · ✓ settings.json parses · ไม่ได้ตรวจ: deny/ask rules live (settings load from the home folder) and whether the toast showed on screen.
- Docs: security.md V1.11 "Claude's tool guards" · chat-start step 4 + scratch-cleanup (rm -rf now asks).
