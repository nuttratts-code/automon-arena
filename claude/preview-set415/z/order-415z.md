# Order 415z (owner, 29 Dec 2026): what the fight still misses / has too much of. NOTHING BUILT YET

Comes from a separate read-only chat that ran beside 415x. The chat was at 230k when he answered, so nothing was started.

**Owner's words:** "ทำชุดเต็มก่อนอัด: ทำข้อ 1 ถึง 5 ลดบัฟซ้ำ ใส่ + ลดสั่น แล้วอัดวิดีโอ การพุ่งแยกเป็นตัวอย่าง"

**Start only when 415y is finished with s339zzf/g** (same files). The video of 415x was made before this order: this round needs a NEW video of the changed parts.

## To build in s339zzf/g (skill ui-preview / art-look §8; backup scripts first)
| # | What | Today (read in the code, not seen by eye) | How often (recorded fights) |
|---|---|---|---|
| 1 | Boss loses a bar · boss changes phase | nothing but the bar's colour. battle_view.gd: "phase" only moves cells; "bar" text `f_newbar` goes to `_float`, which is off (`FIELD_2D_OFF`) | 247 bars in 69 boss fights = 3.6 each |
| 2 | An attack that does nothing | no slash, no lean, no word: `_fx_beat` only sees "dmg" events. "ruleBlock" (boss vanished, cannot be hit, immune) and "avoid" (a lethal hit survived) are read by no file in scripts/ui | avoid 49 in 331 fights; ruleBlock 53 in 11 of 69 boss fights |
| 3 | Last fall | "end" has the same time as the last "down" (400 of 400), result card opens at once over the 0.5 s fall | every fight |
| 4 | Friend's follow-up hit (PT-6, some foods; event "carry") | number + shake, but no slash and nothing on the friend who strikes: it has no "set" of its own | about 2 hits per fight, all in 59 of 331 fights |
| 5 | WN-2 falls: attack + for good ("perm", key atk) | nothing | 274 in 330 fights |
| 6 | Repeated heal / shield / buff | the full 1 s picture each time | 54 to 76 gains per fight, about 91 % = same kind on the same creature again |
| 7 | Plus sign on buff numbers | "sword 5" in red looks like damage 5 (same sword as damage) | every attack buff |
| 8 | Smaller shake for burn / shock losses | every loss shakes the same | about 80 burn + shock losses per fight |

6 proposed: first time full, later ones = number + short flash. The first one keeps J1 + M1.

**Separate, samples only, he picks:** who hits whom at a plain hit (short dash, or something that flies to the target). Do not build it into the sample.

## What it changes in earlier picks (tell him, then write PICKS.md after his OK)
- 6 changes J1 + M1 for REPEATS only (415v, passed by him 29 Dec in 415x, B1). Small-hurts flare / bolt (415u C1, passed) stays.
- 7 replaces "no plus" (row "Damage numbers"). · 8 replaces "every damage shakes the same" (411w B2). · The samples touch "nobody runs, for now" (411zs A).
- NOT ordered: a sign for overtime (he passed over it again), sound (= plan-set413 D3).

## Ask him in ONE round before building (never guess)
1. Boss bar / phase: how big (his rule: small moments stay small; this is a big one), words or picture only, same for bar and phase?
2. Blocked / survived: a word or a symbol? Does the attacker lean as usual?
3. How long the pause before the result card is (proposed 0.7 s; at x8 x16 and after skip none).
4. What counts as a repeat (proposed: same kind on the same creature within the fight; a much bigger amount = full again?).
5. Plus: attack only, or every buff number; heal and shield too?
6. Smaller shake: how much (proposed: half), or none for burn / shock?
Stills first (list sheet), then build, then the video.

## Checks when built
Runs of w/w_live.gd + w/w_slive.gd again · fights with PT-6, WN-2, avoid, B5 vanish, all six bosses' bars and phases · x1 x4 x8, skip, replay · ui / team / stage tests · frame time (w/w_time.gd).

## Measuring (python -I, about 10 s each)
z_pace.py <golden battles-00.jsonl> 400 = pace + silent events · z_silent.py <file> = perm alone, last fall to end · z_repeat.py <file> = repeats, follow-up hits. Golden files: godot/tests/golden. Pace: 1.4 attacks per second, middle fight 77 s, 8 % of fights reach overtime (180 s).

## Sources
- TFT, Galaxies Learnings (teamfighttactics.leagueoflegends.com): spells slowed down, given travel time and made clearer, because fights were hard to follow.
- Hearthstone, The Art Behind THE SCIENCE (hearthstone.blizzard.com, 2018): effects tell the player what happens; big moments get their own picture.
- Batomon Showdown Steam reviews: a player finds the speed-up too slow. Ours goes to x16.
- Nothing found on fight pictures of Super Auto Pets, The Bazaar, Backpack Battles: what was said about them was general knowledge.
- Gemini (gemini-4-neon-high, one frame + these facts): agrees on repeats, no dash, plus sign, smaller shake; puts sound first.
