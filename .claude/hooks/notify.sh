#!/bin/bash
# Set 368c 5d (owner D1, 16 Dec; idea from Donchitos CCGS notify, MIT — ideas only, own code):
# Notification hook (matcher permission_prompt|idle_prompt) → Windows toast, so the owner sees that Claude waits.
# Built-in Windows PowerShell 5.1 + WinRT only: no module, no package (HARD RULE 9 part 2). Not Windows (cloud) = nothing.
# The message goes to PowerShell through an env var (never pasted into a command line); XML-escaped in notify.ps1. Never fails.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
command -v powershell.exe >/dev/null 2>&1 || exit 0
in=$(cat 2>/dev/null)
py=$(command -v python || command -v python3)
msg=$(printf '%s' "$in" | PYTHONIOENCODING=utf-8 "$py" -I -c 'import json,sys
try: print(str(json.load(sys.stdin).get("message") or "")[:200])
except Exception: pass' 2>/dev/null)
AM_NOTIFY_MSG="$msg" powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .claude/hooks/notify.ps1 >/dev/null 2>&1
exit 0
