# Ripple check — fix one spot, find every linked spot (set 186 A1)
V1.1 · 16 Dec 2026 (set 368b: change summary from git, stale-copy marks, Anchors table) · V1.0 set 186 A1

Why: the same fact lives in several places (code · Thai rule doc · tests · ui_smoke · Balance Room · check page · runlog viewer · handoff). Sets 175 (stale doc header on check page), 183 (old rune name in a test) and 184 (doc said rune rerolls use leftover gold, the game never did) fixed one copy and left the others — found later, cost extra sets.

## When
Every commit that changes behaviour, a value, a name, a text the player sees, a save/run format, a rule id or a doc decision. Not needed for pure typo fixes inside one file or for Relay/handoff lines.

## How (before the commit)
1. **List what changed — a change summary from git, never by eye (set 368b 3a — idea from Donchitos CCGS propagate-design-change, MIT):** each id, name, Thai text, number, function/field name, rule id the diff touches (`git diff --stat` + the changed lines; the `@@` hunk headers name the section each change sits in — a section with no hunk is unchanged). Empty diff = the change may already be committed → `git diff HEAD~1 HEAD -- <file>`; still empty → ask which revision, never "nothing affected".
2. **Grep each one across the repo,** skipping `claude/archive/` and built `*.html`:
   `grep -rnF '<term>' src claude .claude CLAUDE.md --exclude-dir=archive --exclude=*.html | grep -v 'review-'`
   Grep the OLD spelling too (renames). Thai text: grep a short unique part.
3. **Walk the map below** for the area you touched, even when grep finds nothing (behaviour copies use different words).
4. **Stale-copy list — each hit: fix it, or say why not** (old review file, retired test `ID@n`, intentionally different). Each copy gets one mark: fixed · owner picks (a copy that holds a different decision — conflict check, never pick yourself) · left (why). Files the grep and map did not reach are out of scope, never "checked, unaffected" (set 368b 3a; claude/workflow/replies.md "Check results").
5. **Record it in the merge commit to main** (or the single commit when there is no branch; WIP/sample commits exempt, set 218 E1): `ripple: <term> → checked code/doc/tests/ui_smoke/balance/check · fixed: <files> · left: <file — why>`. The Relay line of the set gets `ripple ✓`.

## Anchors — where each named thing has its master copy (set 368b 3a — idea from Donchitos CCGS consistency-check "registry", MIT; a pointer table, not a new file)
Grep the master first, then every copy; the master wins unless the owner picks otherwise.
| Named thing | Master |
|---|---|
| Rule id C- / T- / S- | the Thai doc heading (`grep -n '^##.* C-6' claude/combat-rules.md`) |
| Character id / stats / kit | src/core/characters.js (claude/characters.csv is generated) |
| Rune id / name / effect | src/core/runes.js · runrunes.js |
| Tribe id / bonus | src/core/rules.js |
| Game values, mode settings, bosses | src/core (stage.js, rules.js) → godot/data/game.json via exportdata; the Balance Room only after import (HARD RULE 6) |
| Player text | src/game/labels.js (web) · godot/data/ui_th.json (Godot) |
| Character look settings | art/hub/hub.json → godot/data/unit_shadows.json |
| Workflow rule | CLAUDE.md row → its topic file / skill (the one "full statement"; others point) |
| Decision | the doc + rule id + set that recorded it (handoff "Closed by user") |

## Map — what usually moves together
| You change | Also check |
|---|---|
| Rune (id, name, text, effect, when it pays) | src/core/runes.js / runrunes.js / stage.js / stage-user.js · claude/shop-merge-rules.md rune section · src/game/labels.js + run/js (texts, `◆n`, cards) · Balance Room stage tab (src/lab/balance) · src/tests/t-*.js + src/tests/ui_smoke.py (names!) · src/lab/runecheck.js · check.template.html |
| Character / kit | src/core/characters.js · claude/characters.csv (tools/csv.mjs) · combat-rules (skill text) · retired kit test `ID@n` · botteams/botdata (botgen) · Balance Room chars tab · art map src/game/art.js |
| Tribe | src/core/rules.js / rules-user.js · claude/tribe-rules.md · labels.js (tribe shapes/names) · Balance Room tribes tab · tests |
| Shop / gold / reroll / round order | src/core/shop.js · src/core/bot.js (bot uses the same rule) · claude/shop-merge-rules.md · run/js 40-draw-details.js (shown costs) · lab/econ55.mjs · src/tests/t-shop.js |
| Combat rule | src/core/battle.js · claude/combat-rules.md (id C-…) · bossrun/boss.js if bosses use it · power.js · tests |
| Save / run state / run code | src/core/save.js (version + migrate old saves) · runlog.js + lab/runlog* (old journals replay) · runcode.mjs · ARUN1 reader (lab/humanstats.js) · game db runlogs head/parts/r (10-state-save.js writer ↔ lab/runlogread.js rvFromDb/rvDbCode ↔ 20-log-screen.js, set 188) |
| Player-visible text / layout | every screen size in ui-work 4b · ui_smoke selectors/texts · labels.js |
| Doc rule / version | doc header `Vx.y` · handoff "Doc versions" line · any page that cites the version (check page subtitle, set 175) |
| Secret, dependency, asset, shipped file, account (HARD RULE 9) | claude/workflow/security.md table · LICENSE / credits (art/placeholder, game credits line) · .github/workflows · Godot export filters + encryption · publish-pages / merge-code security steps |
| A workflow rule | CLAUDE.md · the topic file · every skill that repeats it (grep a key phrase in .claude/skills) · relay.md / handoff wording |
| Godot: game values / data | src/tools/exportdata.mjs → godot/data/game.json (+ hash; CI fails when stale) · skill port-parity golden replay |
| Godot: JS core file with a "change both" comment | the matching godot/scripts/*.gd · godot/tests · skill port-parity |
| Godot: player text | godot/data/ui_th.json ↔ src/game/run texts (claude/workflow/gdscript.md) · ui-work 4e text checks |
| Asset hub setting (picture, flip, scale, feet, shadow, frames, shop card placement) | art/hub/hub.json → export godot/data/unit_shadows.json · every use reads the hub (CLAUDE.md set 268) · card placement: cards.js cardPicRect = Godot pic_box.gd pic_rect (set 342) |
| Game-screen look (shape motif · UI palette/temperature · material · font · a tell fix) | claude/ui-patterns.md (§4 tells · §6 open points) · skill ui-patterns · claude/art-style.md · claude/preview-setN/notes.md · scenes/prep_layout.tscn metas |

Add a row whenever a missed spot is found later (weekly review step "missed ripples").
