#!/bin/bash
# Set 411zzh (owner 27 Dec, answer A1): the chat-size warning of prompt-rules.sh also after every button answer.
# Why: UserPromptSubmit runs on typed messages only; 411zzf went on through button answers to 324k with no warning.
# PostToolUse on AskUserQuestion. Same limits as prompt-rules.sh (change both): >= 170k warn, >= 200k stop; silent below.
# Plain stdout of a PostToolUse hook does not reach Claude, so the line goes out as JSON additionalContext.
# Read-only. Any error = silent, never blocks the answer.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
py=$(command -v python || command -v python3) || exit 0
r=$("$py" -I .claude/hooks/turn-count.py 2>/dev/null)
k=${r##* }
case "$k" in ''|*[!0-9]*) exit 0 ;; esac
if [ "$k" -ge 200 ]; then
  m="⛔ STOP — HARD RULE 1: chat ${k}k tokens ≥ 200k (seen after a button answer). Do NOT start the answered work: push what is done, put the answers into the next-chat paste-message, run skill close-out NOW, never start_session."
elif [ "$k" -ge 170 ]; then
  m="⚠ HARD RULE 1: chat ${k}k tokens ≥ 170k (seen after a button answer) → estimate the answered work: if it would push the chat past 200k, do NOT start it — close out and carry the answers to the next chat without asking. Else finish it, push, and tell the owner in Thai this is the last round."
else
  exit 0
fi
printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$m"
exit 0
