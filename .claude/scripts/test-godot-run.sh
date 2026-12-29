#!/usr/bin/env bash
# test-godot-run.sh — checks godot-run.sh with fake programs, no Godot needed (~20 s, set 404).
# Usage: bash .claude/scripts/test-godot-run.sh [other copy of godot-run.sh]
set -u
W="${1:-$(dirname "$0")/godot-run.sh}"
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
E='SCRIPT ERROR: Invalid assignment of property'
run() {  # name · wanted exit code · most seconds · what the fake program does
  local s=$SECONDS rc took
  LIMIT=8 LOG="$D/$1.log" bash "$W" bash -c "$4" fake -s res://tests/a.gd > "$D/$1.out" 2>&1; rc=$?; took=$((SECONDS - s))
  if [ "$rc" = "$2" ] && [ "$took" -le "$3" ]; then echo "ok   $1 (exit $rc, ${took}s)"; else echo "FAIL $1: exit $rc wanted $2 · ${took}s, at most $3s"; fi
}
{
  run start-dies   125 9  "echo '$E'; echo '   at: _initialize (res://tests/b.gd:5)'; sleep 40" &
  run ctor-dies    125 9  "echo '$E'; echo '   at: _init (res://tests/a.gd:5)'; sleep 40" &
  run other-ctor   0   12 "echo '$E'; echo '   at: _init (res://scripts/x.gd:5)'; sleep 5" &
  run harmless     0   12 "echo '$E'; echo '   at: page (res://tests/a.gd:5)'; sleep 5" &
  run ends-anyway  0   12 "echo '$E'; echo '   at: _initialize (res://tests/a.gd:5)'; sleep 2" &
  run fails        1   8  "exit 1" &
  run plain-hang   124 40 "sleep 40" &
  wait
} | sort | tee "$D/all"
! grep -q '^FAIL' "$D/all"
