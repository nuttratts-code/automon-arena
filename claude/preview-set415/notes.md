# set 415 (28 Dec 2026, PC): who hits whom — a picture log for the fight · round 1 = still pictures · OPEN, waits for the owner's pick

**Owner's words:** the fight is too busy to see who hits whom, worse when it runs faster; wants a log that is easy to read: picture of the one who acts, number in the middle, picture of the one who is hit.
**Answers (buttons):** A = show A1 A2 A3 as pictures first · B2 = burn and shock are in the log every time (Claude had advised B1, only when they make a creature fall).

## Pictures (nothing in the game or the sample is changed)
| File | What |
|---|---|
| A1.jpg | live log, top left: 4 newest attacks + one standing burn row per side (Claude's advice) |
| A1-speed.jpg | A1 at x1 (every attack) · x2 to x4 (one attack of 40 or more in all, falls) · x8 and up (falls) |
| A2.jpg | one row, top centre, big moments only (burn and shock do not appear each time there, against B2) |
| A3.jpg | no log while it runs: stopped + one creature tapped = red dots from who hit it in the last 4 s + its own rows |

## Rules of a row
- Left = who strikes, right = who is hit, both hub pictures of the form in use, x2 whole pixels, facing each other, cut at the bottom by the row.
- Left end blue = our side strikes, red = the foe. The fallen one is dark (same as on the field). Silver plate = nothing to press.
- One attack = one row: several hits are added up; the shock it sets off stands under it; several targets = the one hit most + ×n, numbers = the sum.
- Burn has no single owner: the flame stands on the left, the number = the whole side's burn of that second, picture = who burns most, ×n = how many burn. The row stays in place, only its number changes.

## Measured
- 447 old golden battles: 1.2 attack rows per second (median), up to 6 in one second.
- The pictured fight (round 12, 40 s): 230 damage events = 5.75 per second, 145 of them burn. One row each = unreadable even at x1. With the rules above: 1.35 rows per second + the burn rows.

## Found on the way
- A3: the details panel opens on the side opposite the tapped creature and covers most of the other team, so the dots end under it.
- 40 as the line for "big" is a guess for the picture (late fight). A real build needs a rule that also fits early rounds.
- Not drawn: heal, shield, buffs. Not checked: phone size, English (the rows hold no words), motion.
- A text ticker was taken off the sample's fight screen in set 325; no reason found in the docs that were searched.

**Gemini (gemini-4-neon-high, one call):** A2 + A3; the faster the speed, the fewer rows. Extra idea: live bars of damage done / taken.
**Rebuild:** logshot.gd (x1: `1 26 1.5`, x4: `4 40 3`) + pickshot.gd (`14.7 1`) through s339zzf/run.sh → `python -I mocklog.py <shots> <s339zzf/g> <out>`.
**Next:** the owner's pick → fix the picture until OK; build into s339zzf/g only when he says so.
