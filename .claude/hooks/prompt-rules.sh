#!/bin/bash
# Set 254 (owner: "hook อ่านกฎก่อนเสมอ"): on EVERY owner message, print a short rule digest + the turn number of this chat,
# so the rules are read before acting (set 253 ran ~25 turns past HARD RULE 1 because nothing counted turns).
# Counter (set 288): count the owner's messages in the transcript the hook names (turn-count.py).
# The old per-session-id file (set 254) restarted at 1 whenever the app moved the chat to a new session id.
# Background <task-notification> prompts are not owner turns. Read-only. Never fails the prompt.
# Set 292 (owner A1): also print the chat size (k tokens of the last call); >= 250k = close-out due (set 293: 300k · set 295 C2: 250k)
# (measured 17-24 Nov: calls past 200k cost ~4.9M extra per chat vs ~2.6M for a new chat + close-out).
# Set 339b (owner 4 Dec): warn at >= 170k (estimate; an order that would pass 200k goes to the next chat), STOP at >= 200k, close-out + paste-message without asking (no cards since 6 Dec).
# Set 340 B1 (old): warn at >= 220k (last round), STOP at >= 250k (29 of 121 chats 26 Nov-3 Dec ran past 250k, max 350k).
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
in=$(cat 2>/dev/null)
py=$(command -v python || command -v python3)
r=$(printf '%s' "$in" | "$py" -I .claude/hooks/turn-count.py 2>/dev/null)
k=${r##* }; r=${r% *}; case "$k" in ''|*[!0-9]*) k=0 ;; esac
gd=$(git rev-parse --git-common-dir 2>/dev/null) && find "$gd" -maxdepth 1 -name 'claude-turns-*' -delete 2>/dev/null
case "$r" in
  bg\ *) echo "=== rules check (hook) · background notice, NOT an owner turn (owner turns so far: ${r#bg } · chat ${k}k tokens) ==="; exit 0 ;;
  ''|*[!0-9]*) n=0; echo "=== rules check (hook) · owner turn count unavailable — count the owner's messages yourself (HARD RULE 1) ===" ;;
  *) n=$r; echo "=== rules check (hook, set 292) · owner turn $n of this chat · chat ${k}k tokens ===" ;;
esac
echo "- Reply in Thai: 3-line header (ทำแล้ว/พบ · ต้องตัดสินใจ · ไม่แน่ใจ). Conflict check vs docs before acting. Ask everything up front (A/B + AskUserQuestion)."
echo "- EVERY owner order (each message, not only set start; owner rule set 299, 26 Nov): first write what you understood + EVERY unsure point (which version/picture, which spot/corner, keep or remove, clash with an earlier decision, method mock vs real) → ask with AskUserQuestion BEFORE any edit or run. Never pick an unsure point yourself; 100 % clear = go."
echo "- Open the CLAUDE.md topic-table skill for this task BEFORE working (UI → ui-work · bug → find-cause · values → balance-import · code → merge-code)."
echo "- HARD 3 gate before main · 5 cause before fix · 6 values need AMCFG1+cfgdiff · 8 ripple line · 9 security + secret grep."
if [ "$k" -ge 200 ] 2>/dev/null; then
  echo "⛔ STOP — HARD RULE 1: chat ${k}k tokens ≥ 200k (owner set 339b, 4 Dec). Do NOT ask the owner: push what is done, put this order into the next-chat paste-message, run skill close-out NOW and give the paste-message only — never start_session (owner 6 Dec, same set number)."
elif [ "$k" -ge 170 ] 2>/dev/null; then
  echo "⚠ HARD RULE 1: chat ${k}k tokens ≥ 170k → estimate this order: if it would push the chat past 200k, do NOT start it — close out and carry it to the next chat without asking (owner set 339b). Else finish it, push, and tell the owner in Thai this is the last round."
elif [ "$n" -ge 15 ] 2>/dev/null; then
  echo "⚠ HARD RULE 1: turn $n ≥ 15 → finish the current step only, push, then run skill close-out and tell the owner in Thai to open a new chat. Do NOT start new work here."
elif [ "$n" -ge 12 ] 2>/dev/null; then
  echo "- HARD RULE 1: turn $n — close-out due at 15; warn the owner in Thai before taking a new task."
fi
exit 0
