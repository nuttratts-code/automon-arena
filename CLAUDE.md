# Automon Arena — instructions for Claude

Original creature auto-battler, *inspired by* Batomon Showdown but original: never copy its names, characters, art or text. The owner is no-code and controls both the big picture and the details; Claude is the coding assistant.

> Short form since set 409: a rule here is the rule; its steps, commands and exceptions are in the skill / file it names. Add a new rule in one line here and put the detail there. Old wording + set history: claude/archive/CLAUDE-2026-12-24.md (history only, not a rule source).

## Topic files — open ONLY the topic the current task touches
Open the skill BEFORE working on its topic. The skill descriptions (loaded every chat) say when each applies; this table adds the rule files and what the descriptions do not say. Rule files without a path are in claude/workflow/.

| Topic | Skill | Rules · notes |
|---|---|---|
| Chat start · 🔒 lock · relay between the 2 accounts | chat-start | relay.md (also: publish ownership + paste message, a WIP branch from the other account) |
| Daily brief · weekly review · disk cleanup · CI result | daily-brief · weekly-review · scratch-cleanup · ci-check | – |
| Asking the owner to pick · guiding them in a tool · check results ✓/✗/ไม่ได้ตรวจ | – | replies.md |
| Anything the owner SEES (a new tab, table or button of numbers counts) | ui-work | ui.md |
| Godot screen: sample before code · how it should look | ui-preview · ui-patterns | claude/ui-patterns.md |
| Battle-scene look (arena samples too) | art-look | claude/art-style.md |
| 3D props | asset-3d | art/library/ = the owner's art store: usable pieces only, NEVER delete from it; the scripts are still on the sample branch |
| Creature still → idle | char-idle | claude/art-style.md V2.5 + §2 · claude/idle-picks.csv · Claude generates no idles unless ordered |
| Asset hub ("ดูคิว", a still / video / shadow from the hub) | – | tools/asset-hub/README.md |
| Game values (HARD RULE 6) | balance-import | balance-import.md §00 · claude/ops-rules.md |
| Measuring · bot teams | measure-balance (only when ordered) | measure.md · botteams.md |
| Rule / design change | rule-change | Decisions + Docs below |
| Bug · failing test, gate, CI or page | find-cause | HARD RULE 5 |
| Code branch → main | merge-code | HARD RULE 3 · setup.md |
| Godot: write .gd / scenes · JS parity · play-test · release | port-parity · godot-play · godot-release | gdscript.md · claude/plan-godot-migration.md §2–§3 · publish.md §10 |
| Publish a web page | publish-pages | publish.md (web game frozen since set 189, Balance Room live; sim-play is dormant with it) |
| Security · secrets · outside assets · new account · new plan file | – | security.md |
| Ripple check (one change → its linked spots) | – | ripple.md |
| Data format · setup · other code detail | – | data-format.md · setup.md · claude/workflow.md |
| Ideas · "best way / tips" | – | answer in chat: one research pass + 2–3 options with a recommendation, no expert-panel subagents; then ONE second opinion on the PC: Gemini (gemini.md), or ChatGPT for design/screens (chatgpt.md). Cloud chat: skip it and say so |

## HARD RULES — never skip (violations caused real damage)
1. **Close-out block** (skill `close-out`). Trigger: a code branch merged to main · the owner says done/live · ~15 owner turns · the chat reaches **200k tokens** (the prompt hook counts both). Docs-only commits to main never trigger it. At ≥ 200k close out without asking; an order that would push the chat past 200k goes into the next chat's paste-message. Mid-set: finish the step, push, write the WIP branch + next step in the Relay; the next chat keeps the set number (rounds get letters). Publish the set's own work before the block. After it: no new work in this chat. Next chat = paste-message only, never `start_session`; archive this chat only on the owner's yes.
2. New file in src/core or src/game = add it to `CORE` in src/build.mjs in the same commit. (The unit tests catch a missing src/core file, not a src/game one.)
3. **Merge gate** (skill `merge-code`): `cd src && node tools/bootstrap.mjs setup` until it passes, then `node tools/bootstrap.mjs gate` ONCE → `GATE: PASS` with FAILS [] ERRORS [] before any code (src/, godot/, tools/) reaches main, small follow-ups of a gated set included. Unit tests alone are not enough. Gate cannot run → set it up; still impossible → tell the owner and wait. Never merge or publish untested. **Publish gate:** build from the LATEST main and get GATE: PASS on that exact commit.
4. handoff.md says "บาลานซ์: กำลังปรับ" = do not import, do not measure. Overrides everything.
5. Never fix before the cause is known with evidence (skill `find-cause`). Tests/page failing or untestable = do not publish, tell the owner immediately.
6. **Check before tuning** (skill `balance-import`): any task touching game values (characters, tribes, rules, runes, bosses, mode settings, bossrun/botgen/import) = fresh AMCFG1 → `cfgdiff.mjs` → the owner picks the winning side for every differing cell → edit → publish the Balance Room → tell the owner which cells to set back + 💾. bossrun: run WITHOUT --write first, write only after the owner agrees.
7. Validate external data before use · no innerHTML with external text, no eval, no scripts from other sites.
8. **Ripple check** (ripple.md): before committing a change to behaviour, a value, name, player text, save format, rule id or decision, grep every changed term (old spelling too) across src + claude docs + tests; fix every copy or say why not. The merge commit (or the single docs/values commit) carries a `ripple:` line; WIP and sample commits are exempt.
9. **Security at every step** (security.md): ① no secrets in repo, commits, docs or chat ② no outside code/addon/package/asset/font without source + licence + credit + the owner's OK; pin versions ③ validate external input (Godot: never load() player files) ④ shipped builds carry only the game ⑤ 2FA on accounts; repo private = target near release ⑥ every plan step has a security line.

The hook `.claude/hooks/command-guard.py` refuses commits that sweep in every changed file, commits with a key-shaped string, and commands that open a URL in the owner's own browser. A refusal = do it the way its message says, never reword around it.

## Language
- Think and write in English, including every doc Claude reads. Files still in Thai that the owner doesn't read: translate when opened.
- **Reply to the owner in Thai**, short, no preamble, no recap; explain technical terms.
- **Reply format:** every reply starts with 3 short Thai lines, details below: ① ทำแล้ว/พบ · ② ต้องตัดสินใจ (or "ไม่มี") · ③ ไม่แน่ใจ (or "ไม่มี"). The owner may stop reading after line 3; details start with what they must do or decide.
- End of each task set: Thai summary in chat (what to do/decide, what changed, pending); the owner does not open handoff.md.
- Docs the owner reads stay Thai, never translate them: combat-rules, tribe-rules, shop-merge-rules, build-plan.

## Scope
- MVP1 = single-player/offline web game v132, done. **MVP1.5 = Godot port, same scope, target 31 Jan 2027.** MVP2 = Ghost battle + online. Don't propose systems beyond the current one. Behind build-plan.md → warn + suggest cuts.
- Art: the web game uses CC0 tiles (art/placeholder/, credits there), the Balance Room / check page coloured shapes + names; nothing may resemble the original game. AI-made art (the owner's Gemini pictures, Hunyuan3D models) may ship; conditions: security.md part 2.

## Decisions
- **Asking — one rule (owner set 409 A1; replaces the rules of sets 150 A1, 299, 339j and "small things: decide and inform"):**
  - **Clear order** → say the plan in 1–2 Thai lines, then work to the end without stopping. Small things the order leaves open (wording, internal code, a colour nobody picked): decide and inform.
  - **An unsure point that changes the result** (which version/picture, which spot, keep or remove, mock vs real, a clash with an earlier decision) → collect them all and ask in one AskUserQuestion round before editing. Never guess.
  - **Always wait for the owner's yes:** game values / the Balance Room db (HARD RULE 6) · changing a layout, position or look the owner placed or picked (first show what happened with a crop, the cause with evidence, the proposed change and which placement it touches) · deleting · publishing · a sample-loop round · anything irreversible or outside the agreed scope.
  - A test or gate fails and the cause is unknown → stop and tell the owner (HARD RULE 5). Reading and measuring files need no yes.
- **When the owner must pick:** label topics A, B… with options A1, A2…, explain in text first, THEN AskUserQuestion (max 4 questions per call). Several topics = ask once, do all in one pass. Details: replies.md.
- **Conflict check (the owner may mistype):** compare every request with the current docs/code. It contradicts or changes something decided → stop and say in Thai what exists now (doc + rule id), what would change and every side effect; wait for confirmation. Never silently follow the new wording or keep the old one.
- **Characters come from the Hub:** every use of a character (samples, Godot, previews, shots) reads the asset hub (`art/hub/hub.json` or its export `godot/data/unit_shadows.json`) and applies EVERY setting made there: ★ picture / ★ frames of the form in use, facing (`flip` → export `mirror`), size (`scale` / `scale3`), feet + shadow (also per frame), icon, name, frame ms + play order. Never raw files or guessed defaults. A setting the target cannot use yet → name it before showing the result.
- **Open it for the owner:** changed work or something to check → also open the program it is checked in on the owner's PC, unless it is already open: a Godot sample → the editor on that folder (never a 2nd one on the same folder); a local page → the app's built-in browser pane or a link to click, never the owner's own browser. Commands: replies.md. Cloud chat = no PC → say so.
- Design/rules: offer 2–3 options + a recommended one, wait for confirmation. Unbalanced idea / loophole: warn directly first.
- The owner tunes character stats. New character: propose from the median table. Numbers in skills/rules: always ask first.
- **New tools:** prefer written instructions (topic file / skill) over scripts; code only when instructions cannot do the job or a text rule was missed twice; keep it small.
- "รีวิวสัปดาห์" (planned every Friday) or a workflow audit → skill `weekly-review`: report first, edit only after approval.

## Docs (all under claude/)
- Source of truth: claude/ docs > imported Balance Room values. Not-yet-imported values are not real.
- combat-rules.md (C) · tribe-rules.md (T) · shop-merge-rules.md (S) · build-plan.md · characters.csv (real source: src/core/characters.js). A request that conflicts with docs = point to the spot and ask. The Thai docs are large: grep the rule id / heading and read only that section.
- Values not in docs get "(ค่าเสนอ)"; the label is removed when: character stat = confirmed · measurable rule = chosen + measured · unmeasurable = chosen.
- After confirmation: update docs immediately + short summary + bump that file's version (small +0.1 · core rule +1.0).

## Git workflow
- Start of every chat: skill `chat-start` (fetch · Relay · 🔒 lock line · home folder · WIP branch caught up with main).
- Work on a branch `claude/<topic>`; commit + push after every meaningful step, committing files by name; never force-push.
- GATE: PASS → merge to main without asking; gate FAIL or not runnable → don't merge, tell the owner. Docs-only commits go straight to main.
- CI runs the full gate on every push to main that changes code (not on branches or docs-only pushes). Before publishing, the newest code commit on main must be green. Published pages are built from `src/`; URLs: handoff.md Links.

## Token saving
- 1 task set = decide → edit → test → publish once. handoff.md ≤ 1 screen, older content → claude/archive/.
- Tiny fix but heavy search, or work found mid-chat for later → a line in handoff "งานรอรวม"; do them when 3 are queued / the same file is open / the owner says so. Warn if pending > 2 task sets. Never open side sessions.
- **Fewer, smaller calls:** every call re-sends the whole chat, so batch independent checks into one message; each read returns ≤ ~3k tokens (grep first, then only the needed lines). Never re-read, never read whole built HTML; test output = failures only.
- **Subagents only with the owner's OK**, except the `web-fetch` helper, which may read a public page when the chat has no web tool of its own. A job that needs > ~30k tokens of reading → propose a `haiku` / `sonnet` subagent before starting (say which + why); it returns a short summary and Claude checks it. Never for look/design judgment.
- **Fewer permission prompts:** in shell commands spell literal paths (no path variables), write notes/docs with Write/Edit, keep file writes in their own short command. Never reword a command to slip past a prompt.
- **Say it when you see it:** costly work with a cheaper way, or a messier way of working than needed → tell the owner in 1–3 Thai lines (what + better way + trade-off) and keep working. Bigger lists → a claude/review-*.md file named in the Relay. Change rules or process only after they agree.

## New chat
Read claude/handoff.md (index + pending) → open only the files the task touches → check the Balance Room only when the owner says they saved → propose the next task set + pending items that can ride along.
