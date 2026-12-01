> **Round 1 (spec v2): NEEDS REVISION.** 4 blocking issues: the data table, contrast plus colour-only rings, ring art vs AC-31, and visible-edge measurement (`grow`). 9 advisory issues.
> **Round 2 (spec v3, 7e08e922): NEEDS REVISION.** 1 blocking issue, N1: board-unit state rings and the merge badge were undefined. 6 advisory issues: vertical pads, scan threshold, stale IP-19, untracked red tone, owner move list, numbering.
> Round 3 below reviews spec v4 (commit ec5cf5df) and the support docs.

## UX Review — Round 3: Prep / Shop screen (หน้าร้านค้า)
**Date**: 2026-12-01
**Reviewer**: ux-review skill (CCGS /team-ui trial, set 327)
**Document**: design/ux/shop-screen.md (draft v4), plus design/ux/hud.md, design/ux/interaction-patterns.md and design/accessibility-requirements.md
**Checklist**: 3A (its `Template: ux-spec (3A)` line)
**Platform Target**: PC first, 1920×1061 + 1366×768 (OQ-1). The phone sizes are DEFERRED and are not counted.
**Input**: touch + mouse. Keyboard navigation and gamepad are not required.
**Accessibility Tier**: Basic+ (committed)

LOCKED owner decisions are not treated as defects. That covers OQ-1…10, H1, I1, and the new K1, L1, M1 and the single lighter red. Open owner items R-1, R-2, R-3, R-4 and R-7 are listed and isolated.

---

### K1 recording check (coordinator request)
**K1 is recorded as LOCKED.** §16 "Set 327 answers" holds it: board units show state by the existing 3D tile rim tinted per state, as a tint and not a glow halo, and merge-ready adds the painted badge above the head (owner, set 327, K1). The other places agree with it:
- spec E15a / E15b, S8, S9, §12.1 AX-3, AC-30, AC-38, AC-09b;
- interaction-patterns IP-01, IP-17 and IP-19;
- the accessibility doc's matrix.

Only the badge's fine numbers are assumptions (A-19: 2 bu gap, head point formula, clamp). That is correct, because the owner chose the concept, not the numbers. L1, M1 and the lighter red are also in §16 as LOCKED.

### Round 2 issues: status
| # | Round 2 issue | Round 3 |
|---|---|---|
| N1 | Board unit states undefined (BLOCKING) | **Fixed.** E15a tile rim tint per state, no emission. E15b badge has an anchor (head point H), a size of 12 × 12 bu, a 2 bu gap, a clamp and no bobbing. The px table, S8/S9, AC-09b and AC-38 now cover the board. IP-01 vs IP-17 contradiction removed. |
| A-R2-1 | Vertical pads of E8, E9, E12 | **Fixed.** Horizontal pad 8, height fixed by table, text centred by ink; E9 cells edge to edge. |
| A-R2-2 | Scan threshold | **Fixed.** RGB distance > 48 from a #ff00ff debug background (§5.0, §14.0, A-20). |
| A-R2-3 | Stale IP-19 | **Fixed.** Matches IP-17 for bench and board. |
| A-R2-4 | Red tone untracked | **Fixed.** LOCKED: one lighter red in both modes; #b3261e retired on the shop. |
| A-R2-5 | Owner move list incomplete | **Fixed.** Every ✗ is listed: cards +4.7 right, info plate up 3.9, tray 11 px narrower, top +7.8, and the rest. |
| A-R2-6 | Numbering | **Fixed.** Bullet list; A-19 and A-20 added. |

### Arithmetic re-check (L1 pad 5, M1 bottom 12)
- **E10 tribes panel:** 5 + 39 + 5 = 49 ✓. Rows start at 116 + 5 = 121 ✓. Six rows end at 283, above the tray top at 403 ✓. Right edge at size A = 61 × 2.2104 = 134.8 ✓.
- **E11 bench tray:** CL ± 154.5, y 403…468 ✓. Sockets: CL − 154.5 + 5 = CL − 149.5 ✓, y 408…463 ✓, star row at 455 ✓. Sockets at A run 901.8…1023.4 ✓. The R1 delta for the tray top (+7.8) checks out.
- **Free gaps at P:** 71.5 and 108.5 ✓. A 6-socket tray (370) leaves 41 and 78 ✓.
- **E15b badge:** 12 bu = 26.5 px at A and 19.2 px at P. The 2 bu gap = 4.4 px and 3.2 px ✓. Centre y = H − 8 ✓.
- **HUD budget:** back to ≈ 27 % ✓.
- **Stale values:** grepped across the 4 docs; no old values left (315, 397, 452, pad 8 on E10/E11, R-5/R-6 as open).

### Completeness: 15/15 sections present
Nothing is missing. S0 loading, the data and events tables, input checklist, contrast table, text limits and 40+ acceptance criteria are all in place.

---

### Quality Issues (round 3): 0 BLOCKING, 4 ADVISORY

**A-R3-1. The badge clamp can collide with the toast and info plate** [ADVISORY: pain (b)]
- E15b clamps the badge top to ≥ 116 bu. But E8 (toast, up to 500 wide on CL) and E9 sit at y 110…130. A merge-ready unit on a back-row tile can therefore put its badge under the toast.
- AC-10 lists E8, E9, E10 and overlays as allowed in the board band, but does not say what wins when the badge meets them.
- Fix: one line, either "clamp top ≥ 136 (SB + 6 + 20 + 6)" or "toast draws over the badge". This is decide-and-inform.

**A-R3-2. The head point H is described in words, not as a measurable point** [ADVISORY: pain (d)]
- "Feet point moved up by the drawn sprite height (scale3 × ★-frame opaque height)" does not say whether the move happens in world space before projection or in screen space after it. With a tilted camera these give different H.
- A tester checking AC-09b on a normal shot needs H as a screen point.
- Fix: say "move up along the sprite's local up in world space, then project". Or, simpler for QA: "H = top of the ★ frame's opaque bounding box on screen, measured once per creature".

**A-R3-3. Board items cannot use the main scan** [ADVISORY: pain (d)]
- §14.0 says E15 is "measured on a normal shot", so the magenta colour-distance scan does not apply to the board items.
- Fix: state the method, for example a badge edge scan against a tile-only frame with the unit hidden, or a dump of the overlay rect + A-19 math. The ±1 bu tolerance then applies.

**A-R3-4. Lighter red in light mode depends on a dark surface** [ADVISORY: risk of a LOCKED pick]
- The single lighter red (#ff8f86 class) passes only on dark surfaces: the name bar (A-14 ≈ #1b2633), the toast plate and the sell-hint plate.
- If any shop surface under red text is light in light mode, it fails 4.5:1. AC-38b on the light shot will catch it.
- Recommendation: confirm A-14 holds in light mode early in the first sample.

### GDD Alignment: ALIGNED
S-1, S-2, S-3, S-6 and S-11 are covered, with acceptance criteria AC-41…AC-46. The next-round level question stays R-7 (isolated). The bench 5 vs proposed 6 is a risk, not a defect, and the 6-socket fit is documented.

### Accessibility: COMPLIANT (on paper, PC sizes)
- AX-1 and AX-2 pass at P.
- AX-3: merge vs drop are told apart by badge vs no badge on both bench and board. Selected vs drop-ok on a filled cell stays an owner item (R-4).
- AX-5, AX-6, AX-7 (Fight loop ≤ 3/s), AX-9 (badge does not bob, AC-47), AX-10 (per-pair targets, AC-38b) and AX-11 are covered.
- The phone list is DEFERRED.
- Final proof is the AC-38 and AC-38b shots. They can only be run on a build or sample.

### Pattern Library: CONSISTENT
IP-01, IP-17 and IP-19 match the spec for both bench and board. IP-08 and IP-16 match.

---

### Owner-pain check (round 3)
| Pain | Result | Why |
|---|---|---|
| (a) Looks AI-made | **Testable** | Covered by AC-30 (only Fight glows; board tint has no emission), AC-31 (painted pieces), AC-32 (fonts), AC-34/35 (look values) and AC-39b (AI-tell count ≤ 2 per light/dark shot, owner picks excluded). K1 keeps the board on existing arena material, with no new glow. |
| (b) Placement without system | **Testable** | Every element sits on a line or stated gap, including the board badge (anchor H, 12 bu, 2 bu gap). Pads are now one rule (L1) and the arithmetic is re-verified. Only edge case: badge vs toast (A-R3-1). |
| (c) Too many fix rounds | **Testable** | 5 owner items remain (R-1, R-2, R-3, R-4, R-7). All belong to the first sample round and each is isolated. 19 assumptions are tracked. The owner move list shows every ✗ before the sample. |
| (d) Build ≠ sample | **Testable** | One tolerance table, one colour-distance scan with a numeric threshold, numeric `grow` values, and sample + build rendered from §5. Two refinements are left for the board items: define H as a screen point (A-R3-2) and say how E15 is measured (A-R3-3). |

---

### Verdict: APPROVED
**Blocking issues**: 0
**Advisory issues**: 4 (A-R3-1…A-R3-4). Each is one line and can be done as decide-and-inform, or during the first sample round.
**Dimensions not assessed**: 0

This spec is ready for handoff to `/team-ui` Phase 2 (Visual Design). That starts with the owner's outside sample loop for ASSET-1, 2, 4, 5 and 7 and answers to R-1, R-2, R-3, R-4 and R-7. The AC-38 / AC-38b greyscale and contrast checks and the AC-39b AI-tell count can only pass on a rendered sample. Run them on the first sample, not only on the build.

### CONCERNS
- C-1: The lighter-red LOCKED pick assumes every red-text surface is dark in light mode as well (A-14). Check this on the first light-mode sample.
- C-2: The persistent HUD is ≈ 27 % against the 25 % aim, because of the owner-picked shop height. Risk only.
- C-3: `project.yaml` `targets: pc` would make this skill demand keyboard navigation. The spec and docs say "not required"; optionally set it in the config so a later run does not re-flag it.
