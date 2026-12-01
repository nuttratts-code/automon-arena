# Set 326 — UI review sample (outside Godot, PIL over the real r38 prep shot)

Source: the owner pasted an outside UI review (1 Dec 2026) and picked: base = shop on the r38 arena (set 325 worktree), all points in one round.

## Rebuild
1. `cp -r automon-scratch/r38port/godot automon-scratch/gui326`, then delete the `MCPRuntimeServer=` line.
2. Patch tests/shots.gd: after `_shot("prep-late")`, set prep + visible Controls to modulate alpha 0, shoot `prep-late-noui`, quit.
3. Shoot at 1920x1061 with `--rendering-driver opengl3`. Output lands in gui326/out/s326ui, so move it to automon-scratch/out/s326ui.
4. Run `python s326_r1.py <gui326> <out dir>`. It writes R1-new / R1-before-after / R1-variants.

## R1 (critique: not run, PIL mock · tells: no glow except Fight B1)
- Shop height goes from 225 to 204. Left and right edges are kept. The Lv + odds row moves inside the shop. Reroll and lock are matte with no neon or sheen. Bought slots become recessed sockets with the same size and cut as a card.
- Card body: tribe picture at 45 % colour and 62 % brightness. The name bar and stat tags stay square (r38p).
- The white icons in mid-field (book 1 · skull 100% · note) move to a plate under the right end of the shop. **Guess:** I did not check what they mean.
- Tribes now sit in one panel with flat discs. Active tribes come first, then a thin rule, then the inactive ones dimmed.
- The bottom row shares one bottom line at y 1033 (28 px margin). The bench is centred on the screen. Its sockets are recessed with no gold, and the selected socket gets a 2.5 px highlight gold edge (slot 1 shown selected as a demo). Sprites fit a 100×90 box, scaled to fit with hub mirror applied, and the star sits in the same spot in every socket.
- Trophy and heart are recoloured to one tone each (no gloss).
- Variants: Fight B1 (owner target kept, thin edge) / B2 matte / B3 current · palette C1 tweak / C2 review hexes / C3 current.
- PIL lines are mock only. At ทำจริง the frames become painted pieces (memory fix-outside-first).
