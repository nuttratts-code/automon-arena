#!/bin/bash
# Set 368c 5a (owner C1, 16 Dec; idea from Donchitos CCGS validate-read, MIT — ideas only, own code):
# PreToolUse on Read. A whole-file Read (no offset/limit) of a .md doc under a repo's claude/ folder that is > 40 KB
# is refused (exit 2) and its headings are printed, so the retry greps or reads one section (CLAUDE.md Token saving:
# "never read whole docs"). Ranged reads and every other file pass. Read-only; any error = let the Read through.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
py=$(command -v python || command -v python3) || exit 0
exec "$py" -I .claude/hooks/read-guard.py
