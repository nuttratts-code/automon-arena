# Plan set 324 — UI ruler for the shop screen (owner A1 → H1 J2, 30 Nov)
Owner: editing the shop in the Godot editor is hard (no box lines, code-filled rows empty) → a small canvas-like helper in Godot.
Security: own code only, editor plugin excluded from export (test_credits checks it), no outside code.
1. [x] godot/addons/ui_ruler (plugin.cfg + ui_ruler.gd): outlines + names · selected box size + distance lines · sample cards/tribe rows on prep_layout (no owner → never saved)
2. [x] project.godot enables it · export_presets exclude addons/ui_ruler/* · test_credits needs it
3. [x] guide-shop-editor.md section
4. [ ] owner checks it in the editor (Claude cannot screenshot the editor: computer-use does not list the portable Godot exe)
5. [ ] owner's fixes · setup + gate → merge main · ripple line
