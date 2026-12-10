# Plan set 318 (29 Nov 2026, cloud) — full doc audit: conflicts · unclear · stale

**Result (30 Nov, chat 4):** DONE in 4 chats, docs only → main (a95d717 · 728a887 · cccec4f · 17978f0 · fae4c29 · aa369e7 · chat 4 commit). Review → claude/archive/reviews/review-2026-11-29-docaudit.md (DECIDED). Code-side leftovers → handoff งานรอรวม. Moved to claude/archive/.

Owner picks (set 318): A1 all 4 groups (1 rules/workflow · 2 Thai game docs vs code · 3 art/UI/plans · 4 old reviews + READMEs; claude/archive/ and claude/preview-*/ skipped) · B1 4 read-only subagents in parallel, the main chat verifies every finding · C1 provable stale facts fixed right away and listed; rule conflicts / unclear rules / game doc ≠ code → A/B for the owner first · D1 set 317 files (claude/handoff.md body, tools/asset-hub, .github/workflows, .gitignore) read only — their findings wait until set 317 closes.

Steps (tick when done + pushed):
1. [x] Lock line + this plan → main (docs only).
2. [x] (cut short by the 5-hour limit; unread parts listed per group) 4 subagents (read-only) audit groups 1–4; the main chat runs the mechanical checks (paths/scripts named in docs exist · npm scripts · doc versions vs handoff · review rows in reviews.md · skill description length).
3. [x] Verify every finding against the files (quote + line) → drop false positives.
4. [x] (DRAFT, 87 findings) Write claude/review-2026-11-29-docaudit.md (now claude/archive/reviews/) (FACT fixes list + DECISION items A/B) → main.
5. [x] Apply FACT fixes (outside set 317 files) with exact-string edits; bump version lines (+0.1) of changed versioned docs; ripple grep per changed term → main.
6. [x] (owner B1: every DEC = A1, rechecked one by one) Thai summary + AskUserQuestion per DECISION item (max 4 per call).
7. [x] Apply the owner's picks (Thai rule docs via skill rule-change + version bump; game values never edited here — HARD RULE 6 → balance-import later); review DECIDED → claude/archive/reviews/ + reviews.md row.
8. [x] Relay: set 318 line replaces the lock line (no other handoff edits until set 317 closes) → close-out if the chat is long.

Security: docs only · secret grep before each commit · no outside material · subagents read-only (no edits, no network, no tests).

Not in this set: code fixes found by the audit → "งานรอรวม" · set 317 files until set 317 closes.
