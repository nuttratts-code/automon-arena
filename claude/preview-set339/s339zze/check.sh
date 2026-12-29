#!/usr/bin/env bash
# set 339zze: check.sh <game root> <suites> <log name> — tests with their own user:// folder, prints failures only
export APPDATA='C:\Users\nuttr\AppData\Local\Temp\claude\s\726939414688\scratchpad\appdata'
L="C:/Users/nuttr/AppData/Local/Temp/claude/s/726939414688/scratchpad/$3.log"
cd D:/GitHub/automon-arena || exit 1
TESTS_ONLY=$2 LIMIT=200 LOG="$L" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --headless --path "$1" -s res://tests/run.gd >/dev/null 2>&1
grep -E "^FAIL|GODOT TESTS" "$L" | cut -c1-260
echo "script errors $(grep -c 'SCRIPT ERROR' "$L")"
