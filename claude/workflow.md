# Automon Arena code workflow (index)

V1.31 · 24 Dec 2026 (set 409: + token rules in full from CLAUDE.md) · V1.30 · 30 Nov 2026 (set 318 doc audit: index rows + Gemini note + Relay order) · V1.29 · 8 Nov 2026 (set 152 audit: import set without measuring · archive is in git) · V1.28 · 8 Nov 2026 (set 139: + relay/replies/ui topic files moved out of CLAUDE.md) · read only when about to edit code · **open only the sub-file for the job at hand** · history V1.1–V1.21 → claude/archive/workflow-V1.21-full.md · older versions: git log

| Job | File | Old sections |
| --- | --- | --- |
| Set up code, tests, build, git, docs, csv | claude/workflow/setup.md | 1 2 5 |
| Publish, test pages, two-level checks (find cause before fixing · ui_smoke once) | claude/workflow/publish.md | 3 4 9 9.1 |
| Balance measuring, permission, subagents, proving a mechanic is unaffected | claude/workflow/measure.md | 12 6 11 |
| Bot teams, run length, replays, play data | claude/workflow/botteams.md | 13 14 |
| Import values from the Balance Room (ArtifactData) | claude/workflow/balance-import.md | 8 |
| Character/skill data format | claude/workflow/data-format.md | 7 |
| Relay between the 2 accounts, publish ownership + paste message | claude/workflow/relay.md | CLAUDE.md (set 139) |
| Choice labels A1/B1, buttons, guiding the user in tools | claude/workflow/replies.md | CLAUDE.md (set 139) |
| UI work (design skill first, screenshots) | claude/workflow/ui.md | CLAUDE.md (set 139) |
| GDScript notes for the Godot port | claude/workflow/gdscript.md | CLAUDE.md (set 209) |
| Security (HARD RULE 9) | claude/workflow/security.md | CLAUDE.md (set 190) |
| Ripple check map (HARD RULE 8) | claude/workflow/ripple.md | CLAUDE.md (set 186) |
| Second opinions: Gemini via agy · ChatGPT via Codex (PC only) | claude/workflow/gemini.md · chatgpt.md | CLAUDE.md (sets 293, 301) |
| Long reference parts of skills | claude/workflow/*-ref.md (art-look-ref, asset-3d-ref, char-idle-ref) | the skill that links them |

## Task set (rule 10 · always)
- 1 task set = decide → edit → test → publish once. Ask all decision questions at once as multiple choice; do not start heavy work until answered.
- **Keep bug-fixing separate from value-import sets.** Import set = import → check → publish (the user measures in the Balance Room, measure.md §0). A bug that does not block → note in handoff. A blocking bug (tests fail) → ask the user: A fix in this set · B revert the values that broke it and publish the rest.
- No publishing mid-set for small edits. End of set → update handoff.md.
- Save context: do not search for a file you are about to read; do not read tools the job does not use.

## Code safety
- Everything from outside the code must be validated before use (type, range, integer): player input · save files · Balance Room values (db config/main, ideas, results/latest, simTeams) · characters.csv · bot teams. Invalid = reject/report, never crash.
- No innerHTML with external text (use textContent) · no eval/new Function · no scripts from other sites.
- MVP1: validate saves on load (format, ranges, version); invalid = clear or report.
- MVP2: battle results, gold, rewards are computed server-side only · `core/` must never call UI code (`game/`, `lab/`) so it can move to a server.

## Token saving
- Rule docs: `grep -n '^##.* C-6' claude/combat-rules.md` and read only that section (IDs C-/T-/S-) · edit with scripts/Edit, never retype whole files · add new sections at the end, never renumber existing IDs.
- Character values: `grep '^PL-2,' claude/characters.csv`, never print the whole file.
- Use bootstrap summaries for test/measure/ui_smoke; no raw output. Screenshots only when checking a visual problem.
- Subagents use more tokens overall → propose only when the main chat would otherwise fill up (measure.md 11).
- Long chat mid-set (~15 turns) → CLAUDE.md HARD RULE 1 (set 152 C1): finish the current step, push, Relay = WIP branch + next step, close-out.

### Token rules in full (moved from CLAUDE.md in set 409; the short form there wins)
- **Fewer model calls (owner set 306 Y1):** every model call re-reads the ~87k fixed instructions + the whole chat, so the number of calls is the main cost. Batch independent checks into one bigger command (several greps/git/ls in one Bash call, parallel tool calls in one message); do not split a lookup into many small calls. Connectors/plugins a normal chat never uses are turned off by the owner (set 306); a task that needs one → ask the owner to turn it on first.
- **Fewer permission prompts (owner 21 Dec):** the app asks the owner when a shell command writes to a path held in a variable (`S=…; cp $S/x $D/`) because it cannot check it before the run. In every command Claude writes: spell the full literal path each time, no path variables; make or change notes/docs with the Write/Edit tool, not `cat > file <<E`; keep file writes in their own short command, apart from git and long checks. Several files → list each literal path; if it still asks, let it ask. This does not loosen the ask/deny lists (security.md): never reword a command to slip past a prompt.
- Read only what's needed, never re-read, never read whole built HTML. Test output: failures only. Subagents only with the user's approval. **Cheaper-model subagents (owner set 343 A1, 10 Dec):** for BIG read/search jobs only (doc audits, ripple sweeps over many files, long logs, whole Thai rule docs), Claude proposes a subagent on `model: haiku` or `sonnet` (say which + why) and still waits for the owner's OK each time; only its short summary enters the chat, and Claude checks it before using it. Small lookups (a few greps) stay in the main chat (each subagent re-reads CLAUDE.md + instructions cold); design/look judgment never goes to a cheaper model; `fork` always runs on the main model = no saving. **Reading limits (owner set 400, 21 Dec):** ① an order Claude expects to need > ~30k tokens of reading (≈ 80k characters; code + tests read while finding a cause count too) = a BIG read job → propose that subagent BEFORE starting to read; it returns only a summary. ② each read command returns ≤ ~3k tokens (≈ 8k characters): grep first, then only the needed lines (`sed -n`, `cut -c`, `head -c 8000`); more needed → the next range. Batching (set 306 Y1) stays: parallel calls in one message, each under the limit; several checks joined in one Bash call count as one command (cap each part so the total fits). (Why: set 398 reached 232k in 2 owner turns, ~117k of it was reading.)
- `web-fetch` helper = no OK needed (set 409): it only reads public pages when the chat has no web tool.

## handoff.md (same headings every time · status only · ≤ 1 screen)
Relay (🔒 lock lines first, then the line "บาลานซ์: กำลังปรับ/เสร็จแล้ว" · account + branch · last done · decisions · next step · open · publish versions · artifact access) → State (durable facts) → Pending bundle ("งานรอรวม") → Doc versions → Links → File index. Proposed-but-unmeasured values live in pending.md.

## Other docs
- claude/backlog.md — parked work, not opened until picked up.
- claude/archive/ — history, old measurements, decision reasons (in git; open when the user asks "why").
- CLAUDE.md (repo root) — standing instructions. (Jules/Gemini cancelled 28 Oct; old brief in archive/GEMINI-jules-cancelled.md. Gemini is used again since set 293 as a second opinion — claude/workflow/gemini.md.)
