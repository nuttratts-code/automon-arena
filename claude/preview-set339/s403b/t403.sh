#!/usr/bin/env bash
# set 403b: t403.sh <game root> <th|en> <WxH> <log name> [args for click403.gd] — window off the screen.
# Every log name has its own user:// folder, so several parts can run at the same time.
export APPDATA="D:\\GitHub\\automon-scratch\\s339zzf\\appdata403\\$4"
mkdir -p "D:/GitHub/automon-scratch/s339zzf/appdata403/$4"
L="D:/GitHub/automon-scratch/s339zzf/logs/$4.log"; T=$4; R=$1; LG=$2; WH=$3; shift 4
rm -f "$L"
cd D:/GitHub/automon-arena || exit 1
OUT=$(AM_LANG=$LG LIMIT=200 LOG="$L" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --position 6000,200 --audio-driver Dummy --path "$R" --resolution "$WH" -s res://tests/click403.gd -- "$@" | tail -1)
echo "== $T · ${OUT#GODOT-RUN: }"
grep -E "^FAIL|^INFO|CLICK TEST|Parse Error" "$L" | sort | uniq -c | cut -c1-250 | head -${MAX:-40}
