#!/usr/bin/env bash
# godot-run.sh — run Godot with a time limit; on a hang kill the WHOLE process tree,
# retry once, then stop and say where it hung (owner A1 B1 C1, 6 Dec 2026).
# Usage: [LIMIT=60] [LOG=file] bash .claude/scripts/godot-run.sh <godot exe> <godot args...>
#   LIMIT = seconds per try (default 60 = tests; use LIMIT=240 for shot / sample runs)
#   LOG   = log file (default: $TMPDIR or /tmp + godot-run-<time>.log); stdout+stderr go there
# Exit: Godot's own exit code · 124 = hung twice (see the HANG lines + log tail).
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

for try in 1 2; do
  echo "=== try $try · limit ${LIMIT}s · $(date +%T) · $*" >> "$LOG"
  "$@" < /dev/null >> "$LOG" 2>&1 &
  pid=$!
  t=0
  while kill -0 "$pid" 2>/dev/null && [ "$t" -lt "$LIMIT" ]; do sleep 1; t=$((t + 1)); done
  if ! kill -0 "$pid" 2>/dev/null; then
    wait "$pid"; rc=$?
    echo "GODOT-RUN: done try $try in ${t}s · exit $rc · log $LOG"
    exit "$rc"
  fi
  kill_tree "$pid"; wait "$pid" 2>/dev/null
  echo "HANG: try $try passed ${LIMIT}s — killed Godot · last log lines:"
  tail -n 8 "$LOG" | sed 's/^/  | /'
done
echo "GODOT-RUN: HUNG TWICE — stopped, tell the owner where it hung (log $LOG)"
exit 124
