---
name: balance-import
description: 'Import game values from the Balance Room (นำค่าเข้าเกม / AMCFG1 / ค่าจากห้องบาลานซ์ / ปรับค่า): AMCFG1 → cfgdiff → owner picks per cell → apply → tests → gate → publish → cells to set back. Use for ANY task touching game values (HARD RULE 6). Dormant while the web game is frozen unless values change.'
---
# Balance import runbook (set 157 — skill from the close-out skill check)

> Rules: claude/workflow/balance-import.md §00 + §0 — they win if anything differs (description trimmed set 219 A1).

Stop first if the handoff Relay says `บาลานซ์: กำลังปรับ` (HARD RULE 4). All commands run in `src/`. Heavy jobs (botgen, bossrun, gate) run ONE at a time in the background (2 cores); do light work meanwhile.

## A. Ask up front (one AskUserQuestion round, rule A1)
1. Fresh AMCFG1 (set 166): **any account that can read the db** (both since set 345b A1: Balance Room `get_artifact` role owner/editor) → ask only "กด 💾 แล้วหรือยัง", then read `config/main` + `results/latest` + open `ideas` with ArtifactData and build `amcfg.txt` yourself (format: balance-import.md §00 step 1). **db read fails** → ask the user: Balance Room → 💾 → "คัดลอกค่าให้ Claude" → paste. Save it to the scratchpad as `amcfg.txt`.
   - Main account, exact steps (set 168, tested): ArtifactData `get` config/main + `get` results/latest + `list` ideas, each with `out_dir: <scratch>/db` → then build the code (skips the hidden `.<id>.json,by-others` marker files the tool also writes, which are empty):
     `node -e 'const fs=require("fs"),D=process.argv[1],st=o=>{const x={...o};for(const k in x)if(k.startsWith("__"))delete x[k];return x},rd=f=>{const t=fs.readFileSync(f,"utf8");if(!t.trim())return null;const j=JSON.parse(t);return j.data||j};const c=st(rd(D+"/config/main.json")),l=st(rd(D+"/results/latest.json")),i=fs.readdirSync(D+"/ideas").filter(f=>!f.startsWith(".")).map(f=>rd(D+"/ideas/"+f)).filter(Boolean).map(st).filter(x=>["รอ Claude","ต้องเลือกก่อน"].includes(x.status)).slice(0,50);fs.writeFileSync(D+"/../amcfg.txt","AMCFG1 "+JSON.stringify({v:1,config:c,measured:l&&l.at?{at:l.at,edits:l.edits}:null,ideas:i}));console.log("rev",c.rev,"saved",c.savedAt,"ideas",i.length)' <scratch>/db`
2. If characters or tribes changed: the user must have pressed "วิเคราะห์" before 💾 (check ①, set 153 I1).

**Inputs guard (set 368b 1a):** no AMCFG1 (db read failed and nothing pasted) or bad input (cfgdiff exit 2) → stop here, no review file, tell the owner `cfgdiff ไม่ได้ตรวจ (<why>)` — never compare against an old amcfg.txt.

## B. Compare (HARD RULE 6)
3. `node tools/cfgdiff.mjs <amcfg.txt> --md ../claude/review-YYYY-MM-DD-cfgdiff-revNN.md` (NN = AMCFG1 rev; exit 0 MATCH · 1 DIFFERS · 2 bad input).
4. DIFFERS → commit the review file to main (docs-only) → explain in Thai, ask per cell/group with buttons: **ยึด Balance Room** or **ยึดเกม**. Never pick a side yourself.

## C. Apply (only the "ยึด Balance Room" cells)
5. `node tools/cfgcode.mjs <amcfg.txt> <out>` → validates, writes `<out>/main.json`, prints pre-import check MATCH/DIFFERS (DIFFERS blocks only when chars/tribes changed) + open ideas (answer them in chat).
6. Chars/tribes/rules: `cp core/characters.js core/characters.before.js` → `node tools/apply-config.mjs <out>/main.json` → `node tools/csv.mjs core/characters.before.js` → move `src/characters.csv` to `claude/characters.csv` → delete the .before copy.
7. Stage (runes/bosses/mode settings): `node tools/apply-stage.mjs <out>/main.json --take <part | part:id,…>` (e.g. `bosses:B1,runes:T2,settings:foeFloor`).
8. Re-run step 3: every taken cell must be gone from the diff.
9. Renamed/changed runes or characters → `grep -n '<id or name>' tests/ui_smoke.py tests/*.js` and fix BEFORE any test run (W6). Changed kits → old kit as retired test `ID@n`. Also walk the claude/workflow/ripple.md map row (rule docs, labels, Balance Room, check page) and add the `ripple:` line to the commit (set 186 A1). Check only those: `node tools/bootstrap.mjs test <ID>`. Commit + push.
9b. **Godot data (set 211 A — values changed = godot/data/game.json is stale, CI fails):** `node tools/exportdata.mjs` → commit game.json + hash with the values, then skill `port-parity` (golden rebuild + Godot tests).

## D. Rebuild data
10. Chars/tribes changed → background `node lab/botgen.mjs 2400 4` (~6.5–13 min). Meanwhile: draft the Relay line, `Artifact read` the Links URLs (writer check).
11. Bosses affected → background `node lab/bossrun.mjs 600 75 62 50 --fit --md <file>` (report only; set 170: no --write, no mult10/endlessPct) → show the user the before → after table (power, hp, atk, phase atk, weak %, resist %, g, a, win %) → write only the cells they pick (tools/apply-stage.mjs). Commit + push.

## E. Gate → merge → publish
12–13. **Merge through skill `merge-code`** (set 211 A — this step used to merge on its own and skipped the security grep, code review and the CI check): its setup → gate ONCE → merge (no user OK needed) → CI green. Heavy jobs still one at a time in the background. FAIL → stop, tell the user (HARD RULE 5; false FAIL → publish.md §9.3). merge-code ends with close-out — run step 14–16 below first.
14. Publish: run the `publish-pages` skill — the Balance Room so page defaults = game values (+ the check page if tests changed); the web game page stays v132 unless the owner orders it (owner set 319 B1, publish.md E1). Publishing = a stop point: tell the user first.
15. Owner account: clear config/main (chars/tribes {}, bump rev + savedAt, appliedAt/appliedNote).

## F. Tell the user (Thai)
16. Exactly which cells they must set back on the Balance Room page (every "ยึดเกม" cell + any value Claude changed, e.g. bossrun) and then press 💾 — otherwise the next import reverts them.
17. Close-out (HARD RULE 1): Relay line names the AMCFG1 rev, cfgdiff result, tools re-checked (measure.md §00), GATE result, published versions — each ✓ / ✗ / `ไม่ได้ตรวจ (<why>)` (claude/workflow/replies.md "Check results", set 368b 1a).
