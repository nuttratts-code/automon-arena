# Set 416h (30 Dec 2026): the owner tried s339zzf/g: PASSED (button A1). Set 416 is closed
- **Backup:** claude/sample-339zz 1aabcd93 (= s339zzf/g: 21 scripts + tests/test_ui.gd), then main merged in = 201d6d6b, dry merge 0 conflicts, secret grep clean.
- **Old scripts are in git, checked before the delete:** 293be29b + p/fix1 to fix13 in order, compared after every group: = bak-416 (start), 416c (fix1 to 5), 416e (6), 416f (7), 416g (8), the sample now (9 to 13), 0 files differ. Line ends not compared.
- **Godot tests on the backup (golden files of 29 Dec, src/ not changed since):** battles 3,000 of 3,000 exact · ui 40/40 · credits, golden_util, project, rng, rules, runrunes, stage, team pass · the same 5 fails as 29 Dec (plan-set413 C1), same counts: shop golden 302 lines, "sell failed", bot golden 86, bot runs 200 of 200, save golden 1,441.
  Way: battle and bot in eighths, 6 parts at once (s415z8/part.sh through xargs -P 6): each part 90 to 166 s.
- **Deleted (owner, button B1):** automon-scratch/s416 (17.7 GB) and s339zzf/bak-416, 416c, 416e, 416f, 416g-scripts. Kept: 8 small run scripts + the empty test project of s416 in p/old-runs/.
- **Skill measure-lag:** traps + tools of 416d to 416g, and how to build the old game again (owner C1).
- **Still slow, known and left as it is:** list in notes-416g.md.
- **Next:** he opens the pages left in plan-set413 Part A himself (F5, button D2) and then picks: A3 food offer · A5 name + continue · A6 credits · A7 run end · A1 small things of the shop. A4 stays parked.
