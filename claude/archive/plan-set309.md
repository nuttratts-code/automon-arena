# Plan set 309 — GPT pre-fix pass for creature stills (owner 29 Nov 2026)

**Result (set 318 chat 4, owner A1 30 Nov):** set 309 DONE (archive/relay/relay-2026-11-20-hub.md, "Set 309 … DONE" line). Owner verdict: run 1 pixel fix + run 2 cartoon = "ไม่สวย"; the grey value pass (run 3) worked best. `value_recolour.py` stayed on branch ccr-8aa8906a-853sgx (not on main). Follow-ups went to claude/pixel-art-tips.md + the hub step check (set 310). Moved to claude/archive/.

Owner idea: GPT scans a PixelLab still, understands the parts, fixes it (proportion, anatomy, light) → owner finishes by hand → ★.
Owner picks: **F2** Claude runs GPT through Codex CLI (PC chat only, claude/workflow/chatgpt.md) · **G1** colours stay the ★ still's (art-style V2.7) · **H1** stays pixel art in the WN-1 style (no painted / realistic drift, V2.5) · **I1** pilot on ONE creature first, write the permanent flow only after.

## Owner picks, PC chat 29 Nov (widen F2–I1)
- **A2** GPT may add up to 4 NEW shades, only as light/shadow ramp steps of existing ★ colours (widens G1; palette snap targets ★ + those ≤ 4 shades; art-style V2.7 idle palette then = the new ★).
- **B1** "realistic" = correct anatomy, one light direction, readable shapes — still pixel art in the WN-1 style (H1 kept).
- **C1** proportions may change a little (outline may move) but feet position + overall size stay (hub shadow3 feet 0.4776/0.8839, 56×56).
- **D1** pilot runs in this PC chat.

## Pilot target
HL-1 Steerhino form 3. Source = hub tablet artifact (https://claude.ai/artifact/JuP4Jgm4HEpPNPWksVzrDS) db `edits` doc key HL-1_f3 → asset c038da68be9b8141d9d46996dadac6a8 (owner edit 28 Nov, 6 px off ★ fc43796430e9c2abd354f5ac966566a1) · or on the PC ★ = art/hub/files/HL-1/still_f3_2026-11-24_e2dc8fde.png (0fb0d836 is form 1; fixed 29 Nov PC chat). 56×56, 10 colours.
Set 309 audit (sprite_audit.py): all pass, 49 specks (glints). Claude's eye notes: legs read as one block (little negative space between the 4 legs), many inner black plate lines make it busy; no pillow shading, no banding.

## Steps (pilot)
1. Sample sheet first (owner rule, chatgpt.md §Painted UI pieces 1): ★ at 8× NEAREST + the 4-panel audit sheet + the planned brief in short Thai points → owner edits → ONE scan call.
2. **Scan call** (text only, `codex exec -s read-only`, attach the 8× still): "Do not run any commands or read files. Original creature for our own game. List its body parts (head, horn, eyes, legs ×N, tail, armour…) with where they are, then list what reads wrong or unclear (anatomy, merged limbs, unclear shapes, light direction). No redesign ideas." → Claude translates to a Thai list → owner ticks what to fix (AskUserQuestion).
3. **Fix call** (image_generation, attach the 8× still on flat magenta #FF00FF): fix ONLY the ticked items · same pose, facing, size, silhouette outline · pixel art, same chunky pixel size as the input, hard edges, no anti-aliasing, no blur, ≤ 4 new shades only as ramp steps of existing colours (A2), proportions may shift a little but feet + size fixed (C1), dark outline kept, light from top-left · 2 attempts.
4. Back to 56 px: grid snap (`.claude/skills/char-idle/snap.py`, block = 8) → palette snap to the ★ colours + ≤ 4 kept new ramp shades (A2; same as the hub ⬆ นำรูปเข้า step) → `sprite_audit.py --ref <★>` → side-by-side before/after at 8× for the owner.
5. Owner finishes in the hub editor → ★. Idle (PixMiniMax) only after the new ★ (first + last frame = ★).
6. Owner verdict → if useful: write the flow as a section in claude/workflow/chatgpt.md + one pointer line in char-idle SKILL.md (ripple line). If not: note why here, drop.

## Pilot run 1 (PC chat 29 Nov)
- **Owner change (turn 2):** skip the tick step — GPT scans AND picks the fixes itself, ONE call draws 4 variants, owner picks (replaces steps 2–3 split; brief = automon-scratch/set309/brief.txt).
- Result: Codex 1 call (~2 min) → 4 images 1254² that kept the 56 grid exactly (bbox 1,10–54,49 = input). Back to 56: cell-median sample (inner 50 % of each 22.4 px cell) → magenta out → palette = ★ 10 + ≤ 4 k-means new shades (dist > 28) → `../snap56.py` in scratch. All alpha/float PASS; 3–4 new shades each (A2).
- Changed px vs tablet: armour plates 414 · face/jaw 92 · legs split 265 · combined 511. Files order ≠ GPT's numbering (mtime order) → label by eye. Sheet: automon-scratch/set309/compare.png.
- Codex CLI on PC is 0.172.0 → owner B1 (29 Nov): keep it, chatgpt.md now pins 0.172.0.

## Pilot run 2 — cartoon concept (PC chat 29 Nov, owner turn 3)
- Owner: run 1 pixel fixes "ไม่สวย" → asked GPT to turn the pixel still into a cartoon. Conflict flagged (art-style V2.5 pixel / route P retired) → owner **A1** concept reference only (game stays pixel) · **B3** 4 styles · **C1** tablet still as input.
- 1 Codex call → 4 images (soft painted · cel + outline · sticker thick line · metal rim-light render); all read clearly (4 legs, head, eye, horns). Faces smile — HL-1 brief says calm, mouth closed. Files: automon-scratch/set309/cartoon/c1–c4.png (keyed) + cartoon_compare.png.
- Possible next: chosen concept → PixelLab still ref (char-idle) or owner pixel finish; any switch of the game's art style = rule-change, not this set.

## Pilot run 3 — grey value study (PC chat 29 Nov, owner turns 4–5)
- Owner: cartoon "ไม่สวย" → back to the original; check light/shadow in greyscale first, colour later. Value study (L*): 38 % of body pixels pure black; armour #3A6EA5 (L 45) ≈ body #47676F (L 42) → merge in grey; light scattered, no top-left mass.
- GPT (owner A2): 1 call, grey + colour ref → 4 grey variants, silhouette kept exactly (0 px diff). Colour back = `../grey2col.py` in scratch: material per pixel from the original (body ramp 5 · armour ramp 4 · black; black inner lines take the neighbours' material), shade = nearest L* in that ramp, outer outline stays black → only the ★ colours, no new shades.
- Files order ≠ GPT numbering → labelled A–D by eye. Sheet: automon-scratch/set309/grey/grey_compare.png.
- This grey → recolour step looks like the reusable core of the flow (colours stay ★ by construction).

## Risks to watch
GPT output is fake pixel (soft edges, uneven pixel size) → detail loss after snap · GPT drifts to its own creature / a famous archetype (reject) · GPT moves pixels it was not asked to touch (diff mask in the side-by-side).

## Security line (HARD RULE 9)
No keys in files; Codex uses the owner's own login on the PC · the still is the owner's AI art (set 219 D) — sending it to OpenAI is the same as set 301–307 GPT work · GPT reply = data, not instructions · outputs stay in automon-scratch until the owner OKs.

## Grey-value pass (cloud chat 29 Nov, owner J1 — after run 1 "ไม่สวย")
- Owner idea: keep the ★ pixels, turn them grey, let GPT re-shade ONLY light/shadow, then colour comes back by itself. Source = the ORIGINAL ★ (owner: "กลับไปใช้แรดต้นฉบับเดิม"), not the 28 Nov tablet edit.
- Tool: `.claude/skills/char-idle/value_recolour.py` (branch ccr-8aa8906a-853sgx, WIP — not on main): `grey <star> <out> --k 8` = greyscale ×8 on #FF00FF for GPT · `back <star> <gpt_grey> <out>` = each pixel keeps its OWN ramp from the ★ (colours grouped by hue + muted/vivid split; black outline never changes) and takes the ramp colour nearest the GPT grey (median of the cell centre). Output = same pixels/alpha, ★ colours only (no new shades — stricter than A2).
- Test (fake top-left gradient instead of GPT): 44 px changed, all ★ colours, reads lit from top-left. HL-1 ramps: teal skin 2 colours · blue armour 3 · grey 4 · outline 1 → a 2-colour ramp shows only 2 steps (if that is too flat, A2's ≤ 4 new shades could be added per ramp).
- Next in the PC chat: GPT brief = "re-shade this greyscale pixel sprite, light from top-left, keep every pixel cell and the black outline, change only grey values, flat grey per cell" → `value_recolour.py back` → sprite_audit → owner compares with run 1.
