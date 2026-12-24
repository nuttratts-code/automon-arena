#!/bin/bash
# Set 409 B1 (owner, 24 Dec 2026): PreToolUse on Bash / PowerShell → command-guard.py (what it refuses is listed there).
# Exit 2 = refused with a message; no python or any error = the command goes on.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
py=$(command -v python || command -v python3) || exit 0
exec "$py" -I .claude/hooks/command-guard.py
