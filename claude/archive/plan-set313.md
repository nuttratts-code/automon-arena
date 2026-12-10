# Plan set 313: hub step 1 line slider + GPT line-sketch box + hub GPT button (29 Nov 2026)

**Result (set 318 doc audit):** merged to main 7522f73 (set 313, gate + CI green); steps 7–8 were done by that merge but never ticked → plan closed, moved to claude/archive/.

Sample (done, owner OK): `claude/hub-sketch-313:claude/preview-set313/` holds `lines.py` (colour-edge line art),
`gpt_pixel.py`, `SF-3f3_sheet.png` (levels), `gpt_SF-3f3_compare.png`, `gpt_SF-3f3_raw.png` (GPT full sketch),
and `owner_boar_style.png` (the OWNER'S OWN line drawing = style ref, OK to send to GPT). First GPT run: model gpt-6.2-sol,
~8.4k tokens, brief = the creature + style images + "keep exact silhouette/pose/proportions, black lines on white, inner
anatomy lines, no fill" (full text: `claude/preview-set313/gpt_brief.txt` on the sample branch).
Owner verdict: the program's "few lines" level is the base + GPT sketch shown FULL SIZE (pixel downscale = too dense, dropped).

## Owner picks (set 313, all answered, so run straight to the end)
- **G1:** step 1 "แปลงเป็นเส้น" gets a slider น้อย → มาก, default น้อย, live preview, accept = one undo step.
- **H1:** GPT sketch box beside the picture in EVERY step, on/off, click = enlarge. Full-res image, never pixel-downscaled.
- **D2 (owner confirmed the HARD RULE 9 exception, set 313):** hub button "ร่างเส้นด้วย GPT" → the hub server runs Codex.
- **I1:** build in a new chat (this plan).

## Steps
1. ✓ **Line levels in JS** (check.js, pure function): port `lines.py level(thr, minlen)`: colour-pair contrast =
   |Δlum|/255 + 2·Δhue·max(min sat, 0.15); a border px goes on the DARKER side; union with black px → Zhang-Suen thin;
   OR the silhouette edge; drop floating bits (8-conn) not touching the outline and shorter than minlen.
   Slider stops = contrast quantiles of the still's own colour pairs. **Retune:** the sample's "น้อย" (66th pct) ≈ the
   old step 1, so the lowest stop must already add the main inner borders (eye, mouth, leg splits on SF-3 f3);
   the top stop must stay below the noisy "มาก" (no shade-tone borders). Unit test in check_unit.mjs (SF-3 f3 counts).
2. ✓ **Step 1 UI** (app.js/html/css, skill ui-work): slider + live preview + accept (one undo). Keep the ★ 30 % layer.
3. ✓ **Sketch storage:** new round slot `sketch` (per form) in hub.json, by `gpt` or `owner`; server validates slot/form/file;
   owner can also upload a sketch picture by hand. Licence text "AI (owner accepted risk, set 219 D)" for gpt rounds.
4. ✓ **Sketch box** (H1): beside the editor picture in all 6 steps, on/off (remembered), click = big view; uses the
   newest sketch round of the form in use; respects hub facing (flip) like the ★ layer.
5. ✓ **GPT button (D2) + guards:** server endpoint answers only 127.0.0.1 (check remote address) · confirm dialog every
   click "ส่งภาพไป OpenAI · ใช้โควตา ChatGPT" · fixed brief text in server code (no user text inside) · `spawn` with an
   args array, no shell: `codex exec --skip-git-repo-check --ephemeral -s read-only -i creature.png -i style.png -o out.txt -`
   (brief on stdin) inside a fresh EMPTY temp folder · one job at a time · 10 min timeout · result = newest PNG in
   `~/.codex/generated_images/<session>/` made after the start · check PNG signature + size limit before saving ·
   button disabled with a note when `codex` is not found (tablet/cloud). Inputs: ★ still of the form in use, ×16
   nearest on white; style ref = owner line art stored as a hub setting picture (owner can replace it).
   Tests never call real Codex (env flag → fake binary / fixture PNG).
6. ✓ **Docs + ripple (HARD 8):** security.md (hub GPT exception + guards), chatgpt.md (hub button section, pinned
   codex 0.172.0), tools/asset-hub/README "ทำตามขั้น" step 1 + sketch box, this plan's ticks.
7. **Tests:** check_unit (levels) · new e2e for slider + sketch box + button (fake Codex) · existing hub e2e still pass.
   Desktop + phone shots of step 1 with the box on SF-3 f3 → send the owner. One REAL button run on SF-3 f3 at the end.
8. **merge-code:** setup → gate once → main → CI → Relay → close-out.

## Done notes (set 313 build, 29 Nov)
- Stops ([quantile, minlen] ค่าเสนอ): 0.5/4 · 0.42/4 · 0.34/3 · 0.26/3 · 0.2/3 → SF-3 f3 line px 445 · 470 · 493 · 494 · 558 (old step 1 = 402; sample "มาก" noisier). Same-result stops merged.
- Sketch rounds are never auto-starred (reference only, not game art). Style picture default = `art/hub/sketch_style.png` (copy of the owner's boar drawing).
- New-image pick uses max(mtime, birth time): a copied file keeps its old write time on Windows.
- Box at 1600 px shares the main column with the stage (stage ~310 px wide, z ×5); ✕ / switch hides it and gives the room back on the next open.

## Security line (HARD RULE 9)
Owner-approved exception: only the GPT button leaves the PC (images to OpenAI on an explicit confirm). Everything else
stays local; no new packages; no secrets (Codex uses the owner's own login, never a key in repo); validate every new
round field and the returned PNG; codex version pinned.
