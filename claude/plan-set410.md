# Plan set 410 — guards + rule fixes (A), then a short CLAUDE.md draft (B)

Owner's pick, 25 Dec 2026: "A แล้วร่าง B". Nothing edited yet; the audit chat closed at 180k tokens.
Sources read: claude.dev/blog/rethinking-claude-code-best-practices (Lydia Hallie, 16 Dec) · claude.dev/blog/getting-the-most-out-of-opus-5-6 (Addy Osmani, 21 Dec). Parts of the first one were read as a subagent summary only.

What the articles say that applies here:
- A never / always in CLAUDE.md is still up to the model. Cannot be broken or cannot be taken back → deny rule, hook or CI check; keep one plain sentence in CLAUDE.md too.
- Remove: capitals such as IMPORTANT / MUST (applied too widely), fixes for mistakes of months ago, step lists that belong in a skill, code descriptions. Every rule that stays says why.
- Opus 5.6: give the goal + how it is checked, leave the steps open; "don't change anything that's not marked" for picture-led changes; tell it how much testing is wanted.
- Not for us: sandbox (none on native Windows), parallel sessions (owner: no side sessions), a Stop hook with the full tests (gate ≈ 4 min).

**Done when:** each A step has its check below shown as passed, and the owner has a draft + comparison table for B. CLAUDE.md itself is replaced only after the owner says yes.

## A — guards and small fixes (owner said yes)
- [ ] **A1 ask before throwing away uncommitted work** · `.claude/settings.json` "ask" list, Bash + PowerShell: `git restore`, `git checkout -- …`, `git stash drop`, `git stash clear`, also the `git -C <folder> …` forms. "ask", not "deny": workflow/setup.md allows `git restore` after asking. Why: the owner's live art/hub/hub.json is almost always uncommitted (~320 changed lines on 25 Dec). Check: new chat, each form asks in a throw-away repo, normal git commands do not.
- [ ] **A2 deny what the owner forbade** · same file: `mcp__ccd_session__start_session` (owner 6 Dec) · opening an http(s) URL with Start-Process / start (set 376 A1). The pattern must match URLs only: opening the Godot editor with Start-Process stays allowed (set 339u). Check: Godot still opens, a URL is refused.
- [ ] **A3 automatic secret check before every commit** · none exists today: no git hook, nothing found in CI; the repo is public. Idea: a small pre-commit script kept in the repo, installed into the shared `.git/hooks` so every worktree uses it. Do not reuse the word list of security.md part 1 as a blocker (this repo writes "token" and "secret" all the time) → match key shapes (known prefixes, PRIVATE KEY blocks, long value after `key=`). Check: a fake key is blocked, the last ~50 commits would have passed. Lives under tools/ → branch + gate (HARD RULE 3).
- [ ] **A4 five wrong or stale spots**
  1. CLAUDE.md HARD RULE 2 says a missing CORE entry is not caught by tests. src/tests/t-build.js catches it for src/core; src/game is still not covered.
  2. CLAUDE.md topic row godot-play "draft until first live run" → the first live run was set 353b (SKILL.md line 5).
  3. `D:\GitHub\CLAUDE.md` (outside the repo) is also loaded in chats opened in automon-arena and tells them to stop and reopen there → limit it to chats whose own folder is D:\GitHub.
  4. `AGENTS.md` (untracked copy for Codex, 12 Dec): 20 of 21 paths do not exist (`Codex/workflow/…`). Ask first: does the owner run Codex in this folder? Yes → short pointer to CLAUDE.md; no → the owner decides on deleting it with `.codex/` and `.agents/`. The ChatGPT second opinion runs in an empty folder and is not affected.
  5. `.claude/hooks/turn-count.py` counts a subagent's report as an owner message: the report arrives wrapped in `<system-reminder>`, the wrapper is stripped, the prompt is empty and still adds 1. Shown: wrapped → `2`, unwrapped → `bg 1`. Later the count was higher again; that part is not traced. Check: both forms → `bg`.
- [ ] **A5 ui-preview:** one line, "what the owner did not mark stays exactly as it is" (re-read the skill first, set 409 changed it).

## B — draft only, for the owner to compare
Write `claude/draft-claude-md-set410.md` (short CLAUDE.md) + a table: old rule → new sentence → what changes in practice (or "nothing").
- **Ask first:** the owner chose to keep CLAUDE.md in full (answer C, set 220); a shorter file reverses that.
- **Ask first:** the ask-before-doing rules clash. Set 150 A1 = ask once, then run to the end · set 299 = ask on every order · set 339j = a yes before any edit · "Small things: decide and inform". Options: one yes covers the whole set, ask again only outside it / when an earlier owner placement is touched / when a check fails (recommended) · or a yes before every edit, as now.
- Merge the two overlapping advice rules (token alert + workflow advice).
- Review with the owner: close-out at 15 messages (14 days: ~30 chats got there, 2 of them under 200k; estimate, copies and the counter bug inflate it) · reading limits of set 400 (review 25 Dec: total reading did not drop) · skills sim-play + measure-balance (no call seen in 14 days, descriptions load in every chat).
- Keep: what cannot be seen from the code (Thai 3-line replies, hub settings, gate, cause first, values, relay).
- Honest size: CLAUDE.md 9.7 KB (31 Oct) → 26.8 KB; about 8 % of the ~88k first call. The gain is fewer clashes, not many tokens.
- `/doctor prompt-audit` (named in the article: checks CLAUDE.md + skills, proposes only) → the owner can try it; not known if it runs in the desktop app.

Security (HARD RULE 9): A adds limits and removes none · no new package, no network · fake keys only in tests, never a real one.
