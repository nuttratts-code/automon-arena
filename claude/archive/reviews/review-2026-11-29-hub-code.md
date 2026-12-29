# Hub code review — set 317 (29 Nov 2026, cloud, /code-review max on tools/asset-hub)

Scope: tools/asset-hub (app.js, server.mjs, check.js, hub_add.py, sketch_prep.py, index.html, style.css, tests), focus sets 309–315. Single pass (no subagents in the fork), each finding checked against the code. Checks run: check_unit 39/39 (2 skipped: owner file not in git) · 400 random pictures through PXC.ds, no crash · 3,727 jaggy fixes + 2,000 `clean` runs keep lines connected.

## Fixed in set 317 (owner C1: proven, nothing the owner sees changes)
| # | Where | Bug | Proof |
|---|---|---|---|
| F7 | hub_add.py | A form-3 frames job (`--form 3`, also the page button on ร่าง 3) wrote the creature's FORM-1 `shadow`; form 3 keeps `shadow3` since set 267 | test copy: old code moved `shadow.round` to the form-3 sheet, new code moves `shadow3.round` only · owner hub.json checked: no form-1 shadow points at a form-3 round (not hit yet) |
| F9 | server.mjs | GETs answered any Host name → a web page using DNS rebinding could read hub.json + art (HARD RULE 9 ③) | test server: Host 127.0.0.1:port / localhost:port → 200 · other host or no port → 403 |
| F12 | server.mjs | one failed or slow `codex --version` kept the GPT button off until restart | success still cached; a failure is checked again after 60 s |
| F10 | tests/e2e_sketch.py | `wait(pg, 1500)` sat inside a comment → the slider/canvas checks could read before the picture loaded | wait restored |

## Next set (invisible fixes, but each needs a browser check on a hub test copy WITH pictures — owner pictures are not in git, so not provable here)
| # | Where | Bug |
|---|---|---|
| F1 | app.js skMerge / skUpload / skStyle | take the server's new rev but copy only one round / the style → the next save can silently overwrite other server changes (e.g. a Claude frames round) |
| F2 | app.js skPoll | editor closed before the 2–4 min GPT job ends → page never learns the new rev → next edit gets 409 and is thrown away; reopening shows no sketch |
| F3 | server.mjs runSketch | takes the newest PNG from ANY Codex session folder made after the start → another Codex job's picture can be saved as this creature's sketch (needs a real Codex run → PC) |
| F4 | app.js propAccept / applyMoves | a step proposal can still be accepted while the piece tab shows → paints into the piece, not the picture |
| F6 | app.js applyMoves | accepted step pixels go into the chosen layer even when it is hidden → they vanish on save |

## Owner picks (the fix changes what the owner sees) — DECIDED 10 Dec (set 339u-detail 5c chat): **A1 · B1 · C1 · D1** (all recommended); code set still to do = these 4 + F1–F4, F6 above (tools/asset-hub, merge-code gate + a browser check on a hub test copy with pictures)
- **A — F5 step 1 drops small black details:** every line-slider stop removes eye dots / nostrils that were black in the ★ (verified with node; set 312 `lines(★)` kept them). A1 always keep the ★'s black pixels, drop only colour-border bits (recommended) · A2 add a "black lines only" stop at the left of the slider · A3 keep as is.
- **B — F8 messages hidden behind the pixel editor:** toast + save flash sit under the dialog/backdrop → errors (no corners for AA, GPT without ★, upload failed) show nothing. B1 show messages inside the open editor (recommended) · B2 keep.
- **C — F11 grey view hides marker colours:** ขาวดำ turns the cyan (auto fix) / orange (no auto fix) / yellow (focus) marks into near-equal greys. C1 draw the marks above the grey filter (recommended) · C2 tell them apart by shape/dash · C3 keep.
- **D — F13 old GPT error keeps showing:** "ร่างไม่สำเร็จ: …" from a failed run shows every time that creature/form opens, until the next run or a restart. D1 show it only after that run, then clear (recommended) · D2 keep.
