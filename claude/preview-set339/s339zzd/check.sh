#!/usr/bin/env bash
# set 339zzd: check.sh <game root> <suites> <log name> — tests with their own user:// folder, prints failures only
export APPDATA='C:\Users\nuttr\AppData\Local\Temp\claude\s\636588795388\scratchpad\appdata'
L="C:/Users/nuttr/AppData/Local/Temp/claude/s/636588795388/scratchpad/$3.log"
cd D:/GitHub/automon-arena || exit 1
TESTS_ONLY=$2 LIMIT=120 LOG="$L" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --headless --path "$1" -s res://tests/run.gd >/dev/null 2>&1
grep -E "^FAIL|GODOT TESTS" "$L" | cut -c1-230
echo "script errors $(grep -c 'SCRIPT ERROR' "$L")"
