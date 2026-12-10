# CLAUDE.md history (moved out set 344 D1, 10 Dec 2026)

Owner pick D1 (weekly review 3–10 Dec): history inside CLAUDE.md rule lines (old thresholds, cost estimates, "after X happened" stories) lives here; every rule keeps its full text in CLAUDE.md (owner standing answer C, set 220). Each block = the exact text that was replaced.

## HARD RULE 1 trigger (thresholds 250k → 300k → 250k → 220k/250k → 200k, cost estimates, hook history; "New-task card" overruled by owner 6 Dec paste-message rule)

**Close-out block (trigger: merging a code branch to main, or the user says it's done/live, or ~15 turns in one chat, or the chat reaches 250k tokens (set 292 A1 · 300k in set 293 · 250k in set 295 C2 after a cost estimate: best point ~190–220k, 250k costs 0–10 % more than 200k, 300k 5–20 %, 400k 20–50 % — every call re-sends the whole chat); the UserPromptSubmit hook `.claude/hooks/prompt-rules.sh` prints the turn number + a rule digest on every owner message and warns from turn 12, set 254; since set 288 it counts the owner's messages in the chat transcript via `turn-count.py`, so a new session id mid-chat no longer resets it and background notices are not turns; since set 292 it also prints the chat size in k tokens and gives the close-out warning at ≥ 250k; set 340 B1: ≥ 220k = "last round of this chat", ≥ 250k = STOP, close-out now — 29 of 121 chats ran to 350k; **owner set 339b, 4 Dec: ≥ 200k = close-out + New-task card WITHOUT asking the owner; an order Claude estimates would push the chat past 200k is not started — it goes into the next chat's paste-message; hook warns from 170k**).

## HARD RULE 1 mid-set (old 250k)

At ~15 turns or 250k tokens mid-set:

## HARD RULE 1 next chat (why: a card stays linked to the old chat, which gets woken for reports and costs tokens; replaced set 268 B1)

**Next chat = paste-message only (owner 6 Dec, replaces set 268 B1 one-click card): a card from `start_session` stays linked to the old chat, which then gets woken for reports and costs tokens; so Claude never opens a card — the owner presses New session and pastes the message.

## HARD RULE 3 origin

**Merge gate (rule 31 Oct, after set 62 shipped a broken build):**

## HARD RULE 3 follow-ups origin

(set 249 C1: 8 set-240 follow-ups reached main ungated)

## HARD RULE 6 origin

**Check before tuning (user rule 7 Nov, set 130):**

## HARD RULE 8 origin

**Ripple check (user rule set 186 A1 — fixes kept missing linked spots):**

## HARD RULE 9 origin

**Security at every step (user rule set 190 C1 — creators' work gets stolen/attacked):**

## Decisions: characters from the hub origin

**Characters come from the Hub (owner rule set 268, 21 Nov — after several rounds that ignored hub settings):**

## Decisions: ask before deciding origin

**Ask before deciding — every order (owner rule set 299, 26 Nov, after Claude guessed which version/corner/light):**

## Decisions: no write without a yes origin

**No write without a yes (owner rule set 339j, 4 Dec, after Claude moved the card price and rebuilt the strip border unasked):**

## Decisions: open it for the owner origin

**Open it for the owner (owner rule set 339u r4r cont. 5, 10 Dec — asked "กฏเปิด Godot ไปไหน"; it was never written down):**

## Topic table: ideas row

Ideas · "best way / tips" (brainstorm skill DELETED set 220 — too many tokens)

## Token saving: no side sessions origin

**No side sessions (owner 6 Dec, after a token check: 20 of 54 chats were side sessions, each a full extra chat plus wake-ups of the parent):**

## Token saving: connectors turned off (list)

(set 306: Pixelwright, Blender extension, Claude Docs, firecrawl, Playwright plugin)
