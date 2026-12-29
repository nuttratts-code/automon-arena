---
name: publish-pages
description: 'Publish the web game / Balance Room / check / runlog pages (เผยแพร่ / ขึ้นเว็บ / อัปหน้า) to their existing links: writer check, latest main, gate, CI, Artifact publish, Relay update, or the paste-message. Dormant for the game page (frozen set 189); still used for the Balance Room.'
---
# Publish runbook (set 157 — skill from the close-out skill check)

> Rules: claude/workflow/publish.md §3 + claude/workflow/relay.md — they win if anything differs (description trimmed set 219 A1).

Publishing is a stop point (rule A1): tell the user what will be published before doing it. Never create a new artifact — always update the Links URL (a new copy changes the link and loses Balance Room data).

**Web game page = v132, frozen (set 189 · publish.md E1 · owner set 319 B1):** publish `src/game.html` only on the owner's explicit order; a values import publishes the Balance Room (+ the check page when tests changed).

1. **Who:** `Artifact read` each Links URL in claude/handoff.md (Artifact list does not show shared artifacts — never conclude "no access" from a list).
   - Header "writer" → this chat publishes.
   - "not found"/not writer → do not publish. Relay: `publish pending`. Give the user the paste-message from relay.md "Publish workflow" (for the old chat opened from the Balance Room page). Skip to step 6.
   - game/balance room/check belong to the main account; the 2nd account is an invited Editor (writer) of all three since set 345b, so both accounts publish them. The runlog viewer is the 2nd account's private page: the main account cannot open it (owner B1, set 345b: leave).
2. **Latest main:** `git fetch origin` → `git checkout main && git pull` (or a clean worktree of origin/main; remove it after the publish — worktree cleanup (chat-start step 4)). Read incoming commits: another chat's work → tell the user.
3. **Gate (HARD RULE 3):** `cd src && node tools/bootstrap.mjs setup` (skip if it passed on these exact files) → `node tools/bootstrap.mjs gate` → GATE: PASS on this exact commit. FAIL / cannot run → do not publish, tell the user.
4. **CI (set 153 G1):** newest GitHub Actions run on main for a commit that changed code is green and no code changed after it (cloud: GitHub MCP actions_list · PC: skill ci-check, gh first; docs-only commits have no run).
4b. **Security (HARD RULE 9 part ④⑤):** the page/build ships only the game (no claude/ docs, lab tools, tests, debug flags, source maps; owner-only buttons stay owner-only) · owner line `©` present on the game page credits · Godot/itch.io release: release export, PCK encryption on for PC/Android (web build: none, set 203 B1), export file list checked, account has 2FA. itch.io web build steps: skill `godot-release` (claude/workflow/publish.md §10). Then invoke skill `security-review` on the code changed since the last published commit (named in the `Publish (current)` line) — set 209 A2; a real finding = do not publish, tell the user.
5. **Publish:** Artifact publish with `file_path` = `src/balance.html` · `src/system-check.html` · `src/game.html` (game only on order, see top; built by the gate) and `url` = the Links URL, `label` = set name. Pages in parallel. Conflict → read the live version, compare, merge, publish again. Never read or paste the built HTML.
6. **Relay on main (docs-only):** `Publish (current)` line = ONLY the current versions + the commit they came from (older → archive/relay/); set line names GATE result + versions. Push to main (fetch + merge if rejected, never rebase).
7. **Tell the user (Thai):** what was published (versions), what to check on the page, any Balance Room cells to set back + 💾 (from balance-import step 16).
