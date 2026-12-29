#!/usr/bin/env bash
# godot-run.sh — run Godot with a time limit; on a hang kill the WHOLE process tree,
# retry once, then stop and say where it hung (owner A1 B1 C1, 6 Dec 2026).
# Usage: [LIMIT=60] [LOG=file] bash .claude/scripts/godot-run.sh <godot exe> <godot args...>
#   LIMIT = seconds per try (default 60 = tests; use LIMIT=240 for shot / sample runs)
#   LOG   = log file (default: $TMPDIR or /tmp + godot-run-<time>.log); stdout+stderr go there
# Exit: Godot's own exit code · 124 = hung twice (see the HANG lines + log tail)
#   · 125 = stopped early, no second try: a script error ended the test's start function
#   (_initialize, or _init of the -s script), so quit() is never reached and the window
#   would stay empty until the limit (set 404). Check: test-godot-run.sh beside this file.
# Why a tree kill: on Windows the *_console.exe starts the real Godot exe as a child;
# plain `timeout` kills only the wrapper and leaves Godot running. Never kill by image
# name (taskkill /IM) — that would also close the owner's open editor.
set -u
LIMIT="${LIMIT:-60}"
LOG="${LOG:-${TMPDIR:-/tmp}/godot-run-$(date +%Y%m%d-%H%M%S).log}"
[ $# -ge 1 ] || { echo "usage: [LIMIT=60] bash $0 <godot exe> <args...>"; exit 2; }

kill_tree() {  # $1 = bash pid of the background job
  local wp=""
  [ -r "/proc/$1/winpid" ] && wp=$(cat "/proc/$1/winpid")
  if [ -n "$wp" ] && command -v taskkill >/dev/null 2>&1; then
    taskkill //F //T //PID "$wp" >/dev/null 2>&1
  else
    pkill -KILL -P "$1" 2>/dev/null; kill -KILL "$1" 2>/dev/null
  fi
}

SCRIPT=""; prev=""
for a in "$@"; do case "$prev" in -s|--script) SCRIPT="$a";; esac; prev="$a"; done

start_died() {  # $1 = log size before this try · true + one line (where · first error) when the start function died
  tail -c +$(($1 + 1)) "$LOG" 2>/dev/null | ME="$SCRIPT" awk '
    { sub(/\r$/, "") }
    /^SCRIPT ERROR:/ { if (first == "") first = $0; open = 1; next }
    open && /^ +at: / { open = 0
      if (where == "" && (/at: _initialize \(/ || (ENVIRON["ME"] != "" && index($0, "at: _init (" ENVIRON["ME"] ":")))) { where = $0; sub(/^ +at: /, "", where) } }
    END { if (where == "") exit 1; print where " · first error: " substr(first, 1, 160) }'
}

for try in 1 2; do
  from=$(wc -c 2>/dev/null < "$LOG" || echo 0); why=""
  echo "=== try $try · limit ${LIMIT}s · $(date +%T) · $*" >> "$LOG"
  "$@" < /dev/null >> "$LOG" 2>&1 &
  pid=$!
  t=0
  while kill -0 "$pid" 2>/dev/null && [ "$t" -lt "$LIMIT" ]; do
    sleep 1; t=$((t + 1))
    if why=$(start_died "$from"); then sleep 3; t=$((t + 3)); break; fi  # 3 s: it may still end by itself
  done
  if ! kill -0 "$pid" 2>/dev/null; then
    wait "$pid"; rc=$?
    echo "GODOT-RUN: done try $try in ${t}s · exit $rc · log $LOG"
    exit "$rc"
  fi
  kill_tree "$pid"; wait "$pid" 2>/dev/null
  if [ -n "$why" ]; then
    echo "GODOT-RUN: STOPPED after ${t}s — script error in $why · log $LOG"
    exit 125
  fi
  echo "HANG: try $try passed ${LIMIT}s — killed Godot · last log lines:"
  tail -n 8 "$LOG" | sed 's/^/  | /'
done
echo "GODOT-RUN: HUNG TWICE — stopped, tell the owner where it hung (log $LOG)"
exit 124
