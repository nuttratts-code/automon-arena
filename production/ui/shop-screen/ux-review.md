> **Round 1 (2026-12-01, spec v2): NEEDS REVISION.** 4 blocking issues: Data Requirements had no source, owner or null rule; AX-10 contrast was missing and merge vs drop rings differed by colour only; AC-31 banned code-drawn rings but no ring art was listed; visible-edge measurement was undefined because the `grow` values were missing.
> 9 advisory issues: R1 ✓ marks broke the spec's own tolerance, unbounded texts, pads and gaps outside A2, screen-px values, IP-01 drift, AC-41 pointed to another file, no performance check, next-round level, untracked assumptions.
> Round 2 below reviews spec v3 (commit 7e08e922) and the support docs revised with it.

## UX Review — Round 2: Prep / Shop screen (หน้าร้านค้า)
**Date**: 2026-12-01
**Reviewer**: ux-review skill (CCGS /team-ui trial, set 327)
**Document**: design/ux/shop-screen.md (draft v3) + design/ux/hud.md, design/ux/interaction-patterns.md, design/accessibility-requirements.md, design/gdd/game-concept.md, design/player-journey.md
**Checklist**: 3A, from the new `> **Template:** ux-spec (3A)` line.
**Platform Target**: PC first, 1920×1061 + 1366×768 (owner, set 327, OQ-1). The phone sizes are DEFERRED and do not count as defects.
**Input methods**: touch + mouse. The spec, the accessibility doc and game-concept now all say "keyboard navigation not required"; gamepad is not required either.
**Accessibility Tier**: Basic+ (committed).
**Rules source**: claude/shop-merge-rules.md S-1, S-2, S-3, S-6, S-11. No GDD has a UI Requirements section.

Owner LOCKED decisions (§16, including the new H1 painted rings and I1 merge badge) are not treated as defects. Open items R-1…R-7 are listed and isolated, so they count as fine.

---

### Round 1 issues: status
| # | Round 1 issue | Round 2 |
|---|---|---|
| 1 | Data Requirements (BLOCKING) | **Fixed.** §8 table gives source, owner, trigger and the empty display for 15 elements; UI owns nothing. §9 maps actions to events, with a no-event row. |
| 2 | AX-10 contrast + colour-only rings (BLOCKING) | **Fixed for the bench and shop.** §12.2 gives a per-pair contrast table, toast and sell hint sit on dark plates, AC-38b checks contrast, and the merge badge I1 separates merge from drop. **Still open on the board (new Issue N1).** |
| 3 | Ring art vs AC-31 (BLOCKING) | **Fixed.** ASSET-4 ring (9-slice, margin, corner_scale, 1.1 bu stroke, tints) and ASSET-5 badge are listed; AC-31 and AC-39 name them; owner H1 is LOCKED. |
| 4 | `grow` / visible-edge measurement (BLOCKING) | **Fixed.** §5.5 gives a number per piece type (0 / −0.79 / −1.5 / +2). §14.0 uses a pixel scan on a flat debug background as the main check and a `frame_rect()` dump as the second; any mismatch means `grow` is wrong (A-2). |
| 5 | R1 ✓ outside tolerance | **Fixed.** The R1 table marks ✓/✗ with deltas against ±1 bu; the bottom-row move is R-6. |
| 6 | Unbounded texts | **Fixed.** §13 overflow rule (shrink to the AX-2 floor, then ellipsis); card name, Fight and toast limits; AC-24. |
| 7 | Pads and gaps outside A2 | **Fixed / isolated.** E10 and E11 now use pad 8, and the arithmetic checks out. The 4 bu gaps and the option to extend the 5 bu pad are R-5. |
| 8 | Screen-px values | **Fixed.** Selected edge = 1.1 bu painted stroke. |
| 9 | IP-01 drift | **Fixed** in interaction-patterns IP-01. One stale line remains (A-R2-3). |
| 10 | AC-41 needed another doc | **Fixed.** AC-41…AC-46 are standalone. |
| 11 | No performance criterion | **Fixed.** AC-48: press feedback < 100 ms, Fight loop ≤ 3/s. |
| 12 | Next-round level | **Isolated** as R-7. |
| 13 | Untracked assumptions | **Fixed.** A-1…A-18 are numbered in §15.2. |

### Completeness: 15/15 sections present
Header (Template, Author, Status, Scope) · Purpose ("arrives wanting to…") · Context · Navigation · Entry/Exit with popup return · Layout · States, now including S0 loading · Interaction Map · Data table · Events table · Transitions · Input checklist · Accessibility incl. contrast · Localization with limits · 40+ acceptance criteria.

### Arithmetic re-check (size P, W_L 854)
- E10: 8 + 39 + 8 = 55 ✓. Rows start at 116 + 8 = 124 ✓. Six rows end at 289, below the tray top at 397 ✓.
- E11: tray CL ± 157.5; sockets at CL − 149.5 + 61k give pad 8 on both sides ✓. Vertical 397 + 8 = 405 … 460 + 8 = 468 ✓. Star row at 452 ✓.
- Free gaps 68.5 / 105.5 ✓. A 6-socket tray (376) leaves 38 / 75 ✓.
- Ring sizes: socket 57, card 98 × 84, dock 506 × 84. The card area CL − 139…CL + 365 is 504 wide ✓. Stroke 4.4 px × 0.25 = 1.1 bu ✓.
- Screen-px spot checks: E10 right edge 148.1, E11 611.8 / 877.5, socket top 895.2 at A ✓.

---

### Quality Issues (round 2): 1 BLOCKING, 6 ADVISORY

**N1. Board units have no ring spec: merge vs drop and the selected state on the 3D board are undefined** [BLOCKING]
- What's wrong: IP-01 says a "bench/board unit gets the selected ring". IP-19 lights merge targets on the bench *and* board. IP-17, however, says "board tiles light their 3D rune rim instead of a 2D ring". ASSET-4 gives ring sizes only for the socket, the card and the dock, and E11d covers sockets only. So on the board, where most merges happen:
  - nothing says whether a 2D ring or badge is drawn;
  - nothing gives its anchor or size;
  - nothing gives a non-colour difference between merge target and drop-ok on a 3D rim.
- Effects: AX-3 and AC-38 (greyscale merge vs drop) cannot be judged on the board. The builder would have to invent the placement, which is pain (b), and the owner would see it for the first time in the build, which is pain (d).
- Where: §5.2 (no board row), §6 S8/S9, §17 ASSET-4/5, interaction-patterns IP-01 / IP-17 / IP-19.
- Fix (one of): (a) state that the 3D tile rim carries the merge badge (ASSET-5) as a 2D overlay anchored to the unit's screen position, with a fixed offset in bu, and that the selected board unit uses the same rim in gold; or (b) list it as **R-8** for the owner. Either makes the item isolated.

**A-R2-1. "Every other plate uses pad 8" is not true vertically** [ADVISORY: pain (b)]
- E8 toast: 20 bu tall with 13 bu text leaves 3.5 bu, not 8.
- E9 info plate: 111 × 20 is filled edge to edge by three 37 × 20 cells.
- E12 round box: 30 bu tall with 18 bu text leaves 6.
- Fix: write "horizontal pad 8, text centred vertically by ink" for E8, E9 and E12, or list these heights under R-5.

**A-R2-2. Pixel-scan threshold** [ADVISORY: pain (d)]
- §5.0 and §14.0 define an edge as "alpha > 50 %", but a screenshot has no alpha. Fix: define the edge as the first pixel whose colour differs from the flat debug background by more than a stated ΔE or RGB distance.

**A-R2-3. IP-19 text is stale** [ADVISORY]
- interaction-patterns IP-19 still reads "merge = gold ring" with no badge. Update it to match IP-17 and I1.

**A-R2-4. Red price tone is a proposal, not an assumption** [ADVISORY: pain (c)]
- §12.2 proposes the light-red tone in both modes, which is needed to pass 4.5:1 on the dark name bar. The proposal is not tracked in §15.2. Add it as A-19 so it is either decided or seen.
- The odds % rarity colours have no hex values, so their risk can only be found at AC-38b. Acceptable, but expect it there.

**A-R2-5. The "what the owner will see" list is incomplete** [ADVISORY: pain (c)]
- The R1 table shows two moves the list below it leaves out: cards move right by 4.7 px, and the info plate moves up by 3.9 px. Add both, so no move is a surprise in the sample.

**A-R2-6. Cosmetic** [ADVISORY]
- The §15.2 numbering repeats "6." (A-6 and A-7) and runs one behind from there.
- AC-48 checks press feedback but not "screen interactive ≤ N ms after round start". This is optional, because there is no async load besides S0.

### GDD Alignment: ALIGNED
- S-1, S-2, S-3, S-6 and S-11 are all covered. The checks also exist as acceptance criteria now: AC-41, AC-43, AC-44, AC-45, AC-46.
- The S-6 "next round level" point is R-7 (isolated).
- Risk, not a defect: the shop-merge-rules V12.7 proposal for 6 bench sockets vs the owner lock at 5 (OQ-6). The 6-socket fit is still documented.

### Accessibility: GAPS (one, on the board)
- **Pass on paper:**
  - AX-1 and AX-2 (re-checked at P);
  - AX-3 for the shop and bench (latch, empty coin, mark, badge vs plain ring);
  - AX-5, AX-6, AX-7 (Fight loop ≤ 3/s), AX-9 (AC-47), AX-11 (AC-32);
  - AX-10 (targets stated, measured by AC-38b).
- **Gap:** AX-3 on the 3D board (N1).
- **Open owner item:** R-4, selected vs drop-ok on a filled cell, listed.
- The phone list (§12.3) is DEFERRED and not counted.

### Pattern Library: INCONSISTENCIES FOUND (minor)
- IP-01, IP-08, IP-16 and IP-17 are updated to match the spec.
- IP-19 is stale (A-R2-3).
- The board-ring contradiction between IP-01 and IP-17 is N1.

---

### Owner-pain check (round 2)
| Pain | Result | Why |
|---|---|---|
| (a) Looks AI-made | **Testable** | Painted pieces only (§5.5, §17, LOCKED H1). AC-30 one glow. AC-31 no code lines, rings included. AC-32 fonts. AC-34/35 measurable look values. New AC-39b walks the ui-patterns §4 tell table on light + dark shots: pass = ≤ 2 tells, all listed. The wireframe now names piece files, not emoji. |
| (b) Placement without system | **Testable, one hole** | Every bench/shop/HUD element has a line, size and gap, and the arithmetic is verified. Remaining hole: board-unit rings and badges (N1). Minor: vertical pads of E8, E9, E12 (A-R2-1). |
| (c) Too many fix rounds | **Testable** | Owner questions are R-1…R-7, each small and isolated. Assumptions A-1…A-18 are tracked. Every R1 move is shown with its delta. Leftovers: N1 not yet listed, the red-tone proposal untracked (A-R2-4), two moves missing from the owner list (A-R2-5). |
| (d) Build ≠ sample | **Testable** | One tolerance table: ±1 bu positions, ±0.5 bu equalities. One method: pixel scan, with a rect dump as cross-check. Numeric `grow` values. Sample and build are both rendered from §5. Only refinement: define the scan threshold in colour terms (A-R2-2). |

---

### Verdict: NEEDS REVISION
**Blocking issues**: 1 — N1, the board-unit ring / merge badge / selected state is unspecified. AX-3 cannot be checked on the board, and IP-01 contradicts IP-17.
**Advisory issues**: 6 (A-R2-1…A-R2-6).
**Dimensions not assessed**: 0.

This is a one-paragraph fix. Either specify how the board shows selected / drop-ok / merge (badge anchor + offset in bu, rim tint), or move it to §15.1 as R-8 for the owner. Either way the spec reaches APPROVED on the re-run, provided nothing else changes. All 4 round 1 blockers are resolved.

### CONCERNS
- C-1 (round 1, now resolved in the docs): `project.yaml` `targets: pc` would still make the skill's derivation demand keyboard navigation. The spec, the accessibility doc and game-concept now say "not required (touch + mouse)", which closes it for this spec. Optionally set it in `project.yaml` too.
- C-2: hud.md persistent HUD is now ≈ 28 % (was 27 %) against the 25 % aim, because pad 8 made E10 and E11 bigger. It depends on R-5: extending the 5 bu pad would bring it back down. Risk only.
- C-3: R-6 (bottom row moves 4.5 px) and R-5 (pads) change visible positions against R1. Answer both before the next sample, or that sample will show the moves.
