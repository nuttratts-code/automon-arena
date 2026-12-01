## UX Review: Prep / Shop screen (หน้าร้านค้า)
**Date**: 2026-12-01
**Reviewer**: ux-review skill (CCGS /team-ui trial, set 327)
**Document**: design/ux/shop-screen.md (draft v2)
**Checklist**: 3A (UX Spec). The file has no `> **Template**:` line, so 3A was assumed from the file name (not `hud.md` / `interaction-patterns.md`).
**Platform Target**: PC first, 1920×1061 (reference) + 1366×768 (owner, set 327, OQ-1). Phone sizes DEFERRED, not reviewed as blockers.
**Input methods used for the review**: touch + mouse (`project.yaml` `platform.input: [mouse, touch]`, technical-preferences "Input Methods: Mouse, Touch"). Keyboard and gamepad not required (see CONCERN C-1).
**Accessibility Tier**: Basic+ (committed in design/accessibility-requirements.md, owner D1).
**Rules source for alignment**: no GDD with a "UI Requirements" section exists; checked against claude/shop-merge-rules.md S-1, S-2, S-3, S-6, S-11 (the game's source of truth).

Owner LOCKED decisions (§16) were not treated as defects. Where a locked decision carries a risk it is noted as such.

---

### Completeness: 12/15 sections present (3 partial)
- [x] Document header — Status, Platform/scope, Base, Related. Author is only implied ("ux-designer" inside the Status line). Advisory.
- [x] Purpose & Player Need — player-side ("turns gold into a stronger team"); no literal "arrives wanting to ___" line, but the goal is clear.
- [x] Player Context on Arrival — round 1 and late-game cases, untimed.
- [x] Navigation Position
- [x] Entry & Exit Points — popups (card sheet, tribes, odds, runes, legend) are listed in §3 but not as exit/return rows in §4. Advisory.
- [x] Layout Specification — wireframe, numbered placement grid E1…E14, screen-px table, text table, painted-piece table, card sub-grid, hierarchy. Very strong.
- [~] States & Variants — empty (S1), populated (S2), error (S11), timers (toast 3.5 s) present. No loading state (resume / load save → what shows before data arrives?). Advisory.
- [x] Interaction Map — touch + mouse, every target mapped to an IP id.
- [ ] **Data Requirements — PARTIAL: a flat list only. No source system, owner, update trigger or null handling per element.** (Issue 1, BLOCKING)
- [~] Events Fired — list present, but not mapped one-to-one to player actions; no null explanation for actions with no event (IP-19 select / cancel, sheet open / close, hover). Advisory.
- [x] Transitions & Animations — prep ↔ fight enter/exit, press < 100 ms, panel timing.
- [~] Input Method Completeness — one line, no ticked block per method; every drag has a tap path (good). Advisory.
- [x] Accessibility Requirements — §12.1 per AX item, §12.2 DEFERRED list. AX-10 missing (Issue 2).
- [x] Localization — fixed-width slots named. Unbounded texts not covered (Issue 6).
- [x] Acceptance Criteria — 33 criteria (AC-01…AC-44).

---

### Quality Issues: 13 found (4 BLOCKING, 9 ADVISORY)

1. **Data Requirements have no source, owner, trigger or null rule** [BLOCKING]
   - What's wrong: §8 is a one-line list. A builder cannot tell which script/state owns gold, odds, tribe counts, foe %, runes held, or what the UI shows when a value is missing (e.g. foe % before the foe is picked, runes 0, free rerolls 0, hub data missing for a creature).
   - Where: §8.
   - Fix: a table — element · source (game state / prep.gd field / hub json) · owner (never "UI") · update trigger (round start, buy, sell, reroll, lock, merge, rune change) · null display. Most rows are already known from the r38 build; this is a write-down, not a redesign.

2. **Contrast (AX-10) is not specified or tested; merge vs drop ring is colour-only (AX-3)** [BLOCKING]
   - What's wrong: Basic+ commits AX-10 (small text ≥ 4.5:1, big ≥ 3:1, text over the 3D scene on a plate or 1 px dark outline). The spec never mentions it. Risky spots: red price (and the S4 "price red") on a tribe-coloured body at 45 % colour / 62 % brightness; E7 sell hint (red Mitr text in the dock); E8 toast (is it on a plate? not stated). Also IP-17 / S8 / S9: drop target = green ring, merge target = gold ring — same shape, colour only. AX-3 lists "merge target" as a decision-changing state, and AC-38 asks for it in greyscale, but the spec gives no non-colour difference to pass with.
   - Where: §12.1, §6 S4/S8/S9, §14.
   - Fix: add AX-10 lines for each text-on-colour pair + an AC "sampled contrast ≥ 4.5:1 / 3:1 on light and dark shots"; state E8/E7 plate or outline; give merge vs drop a shape difference (or record an owner exception).

3. **AC-31 forbids code-drawn rings, but no ring pieces are in the asset list** [BLOCKING]
   - What's wrong: AC-31 fails "state rings today" and "dock outline". The states still need: picked ring (S9), merge gold ring, drop green ring (S8/IP-17), selected socket 2.5 px edge, red dock outline (IP-08), board column labels / rims. §17 lists only latch, empty coin, bought slot, dividers. So the build cannot pass AC-31 without new art or an owner exception that does not exist yet — a hidden open item outside §15.
   - Where: §14 AC-31, §17, interaction-patterns IP-08 / IP-17.
   - Fix: add ASSET rows for each ring/outline (or one shared 9-slice ring piece in 2 tints + a shape mark), or ask the owner for a written exception; put the question in §15 as R-5.

4. **Placement ACs are not measurable yet: visible-edge ↔ node-rect conversion is undefined** [BLOCKING]
   - What's wrong: every §5.2/§5.3 number is a *visible painted edge* (§5.0), but the proposed check (§14 method) dumps node rects. The bridge is the nine_frame `grow` value, which §5.5 leaves as "one value, measured once (assumed equal on 4 sides)" — no number. Until those numbers exist, AC-01…AC-10 cannot be computed from a dump, and the ±2 px tolerance is smaller than the unknown grow offset. The layout dump tool itself is "(proposed)", not yet existing.
   - Where: §5.5, §14 method, AC-01…AC-11.
   - Fix: write the measured `grow` per piece type (plate, tray, socket, reroll/lock, card) into §5.5 now, and state "visible edge = rect + grow" in the method; or measure visible edges from the flat screenshot (pixel scan) instead of the dump, and say which.

5. **R1 cross-check marks ✓ outside the spec's own tolerance** [ADVISORY]
   - §5.3: E1 R1 y 30 vs 26.5 (Δ 3.5), E12 bottom 1030 vs 1034.5 (Δ 4.5), E13 bottom 1030 vs 1034.5 (Δ 4.5), E13 top Δ 3.4 — all marked ✓ while §14 tolerance is ±2 px at A. §16 says the bottom row is "28 px at 1061 … within tolerance", but the bottom edges measured are 31 px from the screen bottom. Either the build moves ~4 px (owner will see it move → a "why did it change" round) or the numbers are wrong. Fix: mark these Δ > 2 as "moves" like E10, and tell the owner before the next sample.

6. **Unbounded texts in fixed boxes** [ADVISORY]
   - S13 Fight label "สู้บอส: name" and S12 confirm text sit in the 152 × 48 bu Fight button (FightTitle 18 bu) with no max length or overflow rule; E4 card name (Latin, x 20…w−21.5 ≈ 54 bu at 11 bu) has no max characters or shrink/ellipsis rule; toast max 500 bu but no max characters. Fix: max chars + overflow behaviour (shrink to ≥ AX-2 floor, then ellipsis) for each.

7. **Spacing values outside A2 without a stated exception** [ADVISORY — pain (b)]
   - E3 column uses 4 bu gaps (E3a→E3b, E3c→E3d); A2 has 12 / 12 / 6 / 8 (+5 shop plate). E10 tribes panel and E11 bench tray use an inner pad of 5 (row 39 in 49; sockets inset 5) while the OQ-2 exception names only the shop plate. Fix: either extend the written exception (owner) or change to A2 values. Also E7 centre x CL+114 vs the card area centre CL+113 (card area CL−139…CL+365).

8. **Screen-px values inside a bu system** [ADVISORY — pain (b)]
   - Selected socket edge "2.5 px" (§6, §12.1, §16) and E11 R1 notes are in screen px; hud.md §2 says nothing is placed in screen px. At 1366×768 2.5 px is ~1.6 bu, at 1920 ~1.1 bu — the edge changes weight per size. Fix: state it in bu (e.g. 1.5 bu) or as a painted piece (ties to Issue 3).

9. **Pattern library not updated for spec changes** [ADVISORY]
   - E14 changes the card sheet to clamp 12 / gap 12 and width min(330, W_L−24); IP-01 still says clamp 8, gap 10, width min(330, screen−16). Same gesture must have one definition. Fix: update IP-01 (or flag it in the library's gaps list). IP-19 was correctly added as a new pattern.

10. **AC-41 needs another document** [ADVISORY]
    - "IP-01…IP-19 behave as written in interaction-patterns.md" — a tester must open a second file. AC-42 already shows the right form; do the same for IP-03/05/06/08/10/11/15 (one line each), or accept the cross-reference knowingly.

11. **No performance criterion** [ADVISORY]
    - §10 says press answer < 100 ms, but no AC checks it, and technical-preferences has no frame budget yet. Fix: AC "prep screen interactive ≤ N ms after round start; press feedback < 100 ms at 1366×768".

12. **Next-round shop level not on the screen** [ADVISORY — rules]
    - S-6: the shop screen shows shop level, next round's level and odds. E3d shows Lv + odds; next level appears only in the odds popup (IP-13). Acceptable if the owner agrees the popup counts; say so in the spec.

13. **Assumed items outside §15** [ADVISORY — pain (c)]
    - 12 "(assumed)" marks; §15 tracks 4 (R-1…R-4). Untracked: E11b feet at socket bottom −13, S1 tribes panel hidden with no rows, gold up to 3 digits, `grow` equal on 4 sides, divider reuse from plate.png, latch not a tap target (IP-12). Fix: list them as R-5…R-n or decide them (most are "small things: decide and inform").

---

### GDD Alignment: ALIGNED (minor gap)
- No GDD UI Requirements section exists; rules checked: S-1 untimed ✓ · S-2 bench full → sell first (S3 error toast) ✓, reroll ✓, lock across rounds ✓, sell refund formula (AC-43) ✓, 5 rarities (frame + price) ✓ · S-3 buy + merge with full bench (IP-04/06, S3) ✓, max Lv3 ✓ · S-6 first free slot or chosen slot ✓, reroll only unlocked ✓, empty-board confirm (S12/IP-15) ✓, tap-select then tap-destination (IP-19) ✓ · S-11 level-up toast on entry ✓.
- Gap: S-6 "next round level" shown only in the popup (Issue 12).
- Risk (not a defect): shop-merge-rules V12.7 carries a proposed bench 5 → 6 pending balance-import, while the owner locked 5 sockets (OQ-6). The spec already shows 6 still fits (gaps 41 / 78); keep that note.
- No UI element changes game state without a rule behind it.

### Accessibility: GAPS
- Target tier: Basic+ (PC sizes required).
- AX-1 tap ≥ 24 px: pass at 1366×768 for every listed target (E3b/E3c 35.2, E3d 30.4, E9 32, cards/sockets/Fight ≥ 44). Checked against §5.2 numbers.
- AX-2 text ≥ 10 px: pass (smallest 9 bu = 14.4 px at P). E7 sell hint "Mitr 16" is not in the §5.4 style table — add it.
- AX-3 colour: latch, empty coin, owned mark, tribe disc pass on paper. **Merge vs drop ring colour-only (Issue 2).** Selected socket open (R-4). Owned mark 4 bu = 6.4 px at P is small; AC-38 greyscale shot will tell.
- AX-4 / AX-9: covered by AC-10, AC-23, AC-44.
- AX-5: covered (AC-22).
- AX-6: covered (IP-19, §11).
- **AX-7 flash: no limit stated for the Fight "ready" loop.** Advisory: add "Fight loop ≤ 3 changes/s".
- **AX-10 contrast: not addressed (Issue 2).**
- AX-11 tabular: AC-32 ✓. AX-12 settings remembered: not applicable to this screen (no settings here).
- Phone failures: DEFERRED list (§12.2) — not counted, per owner OQ-1.

### Pattern Library: INCONSISTENCIES FOUND
- All interactive components reference IP ids ✓; new pattern IP-19 flagged and added ✓.
- IP-01 card sheet clamp/gap/width differs from E14 (Issue 9).
- IP-08 red dock outline and IP-17 coloured rings conflict with AC-31 "no code-drawn lines" (Issue 3).

---

### Owner-pain check (does the spec make each pain testable?)
| Pain | Result | Why |
|---|---|---|
| (a) Looks AI-made | **Mostly testable** | Header cites ui-patterns §2–§4; AC-30 "only Fight glows" ✓, AC-31 painted pieces ✓, AC-32 fonts ✓, AC-34/35 measurable look values ✓, LOCKED painted-piece list ✓. Missing: no AC that counts the §4 tell list on the final shot (emoji icons — the wireframe still uses ⟳ 🔒 ◉ ⚔ glyphs as placeholders —, gradient text, glass/blur, equal spacing). Add one AC: "§4 tell count on light + dark shot = 0 (Fight glow exempt)". |
| (b) Placement without system | **Mostly testable** | Every element E1…E14 has anchor + named line + size + gap, and the arithmetic checks out (E1, E3, E4, E9, E11, E12, E13 recomputed: all consistent at A and P). Holes: 4 bu gaps and pad 5 outside A2 (Issue 7), screen-px edge (Issue 8), E11b feet and E4L assumed, E14 "side of item" does not say which side wins. |
| (c) Too many fix rounds | **Partial** | §15 has only 4 small, isolated items ✓. But Issue 3 (ring art vs AC-31), Issue 4 (grow numbers), Issue 5 (bottom row moves ~4 px) and 6+ untracked "(assumed)" marks (Issue 13) are each a likely extra round if found during the build instead of now. |
| (d) Build ≠ sample | **Partial** | Method + tolerances (±2 px A, ±1.5 px P) and the "render the next sample from §5 numbers" rule are right. Not yet measurable: visible-edge vs rect conversion undefined (Issue 4); dump tool only proposed; R1 ✓ marks break the stated tolerance (Issue 5); tolerances vary across files (±1 px AC-02/03, ±2 px method, ±1 bu hud.md, ±0.5 bu AC-33) — pick one table. Look ACs AC-35/36 are qualitative. |

---

### Verdict: NEEDS REVISION
**Blocking issues**: 4 — Data Requirements table (1) · AX-10 contrast + colour-only merge/drop ring (2) · ring/outline art vs AC-31 (3) · grow numbers / visible-edge measurement for the placement ACs (4).
**Advisory issues**: 9 (Issues 5–13).
**Dimensions not assessed**: 0 (GDD alignment checked against shop-merge-rules because no GDD UI Requirements section exists).

Address the 4 blocking issues above, then re-run `/ux-review`. None of them asks to change a LOCKED owner decision; Issues 2 (shape for merge vs drop) and 3 (ring art or exception) need an owner answer, Issues 1 and 4 are write-downs from the existing build.

### CONCERNS
- C-1 `project.yaml` lists `targets: [pc, web, mobile-landscape]`; the skill's derivation rule would then require keyboard navigation and Tab focus order. Not applied: `platform.input: [mouse, touch]`, technical-preferences and the owner say keyboard is not required. If the config is kept, set the rule explicitly to avoid a later review failing on it.
- C-2 game-concept.md and player-journey.md still describe the phone as a primary target ("often on a phone held in landscape"); the spec is PC-first by owner OQ-1. Not a spec defect; the phone layout pass will need its own review.
- C-3 hud.md total persistent HUD ≈ 27 % vs the 25 % aim (owner-picked Z1 height) — risk only, locked.
