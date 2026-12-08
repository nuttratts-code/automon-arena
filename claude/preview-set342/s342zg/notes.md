# s342zg — merge effects after the s342zf rule (SAMPLE, automon-scratch/s342h/g)

Owner (7 Dec): "where did the merge effect go?" after playing the s342zf sample.

## Cause (probe tools/card3d_test/s342zg_probe.gd, per-frame log)
- s342zf moves a merge result from the bench to the board. prep.gd `_stage_units` saw its uid as NEW on the board →
  summon light (style 3 ring rise) at frame 0, before the copies even left; on arrival nothing played (the merge light
  only ran for a uid already on the board; the bench-card merge light needs the card to stay on the bench).
- Board-target merges were fine (copies fly, style 2 orb burst on arrival).

## Fix (owner A1 B1 C1) — prep.gd only, backup prep.gd.bak-s342zg
- A1: a merge result new on the board (uid in `_merge_wait`) = merge, not summon → no ring rise; style 2 orb burst when
  the last copy arrives (`_merge_reveal`).
- B1: the unit that stays moved (bench → board / overflow slot) → its own card flies in too (`_pos_uid` keeps the ref
  key `k`; `_merge_fly_start` adds it when the key changed).
- C1: while the copies fly the slot looks empty (sprite, shadow, ring, stat chips hidden); shadow + chips come back when
  the burst starts, the sprite comes out of the burst (style 2 does that itself).
- Bench-card merge light (merge_card_fx, s342s B2) now never fires (results never stay on the bench) — code kept.

## Checked
- Probe, 3 cases: bench-target buy-merge, board-target buy-merge (unchanged), bench → bench drag-merge.
  Bench cases: no style 3, 3 orbs (target card + 2 copies), hidden until frame ~22, style 2 burst, sprite back ~frame 30.
- Sheet: s342zg_merge_fx_frames.png (frames 3 / 10 / 17 / 24 / 32).
- NOT checked: real mouse drag, overflow-slot merge (same code path as the board).
