#!/usr/bin/env bash
# set 339zzm-2: probe339.sh <th|en> <log name> [args for probe339.gd] — window off the screen, own user:// folder per log name
export APPDATA="D:\\GitHub\\automon-scratch\\s339zzf\\appdata403\\$2"
mkdir -p "D:/GitHub/automon-scratch/s339zzf/appdata403/$2"
L="D:/GitHub/automon-scratch/s339zzf/logs/$2.log"; T=$2; LG=$1; shift 2
rm -f "$L"
cd D:/GitHub/automon-arena || exit 1
OUT=$(AM_LANG=$LG LIMIT=200 LOG="$L" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --position 6000,200 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1061 -s D:/GitHub/automon-scratch/main/claude/preview-set339/s339zzm-2/probe339.gd -- "$@" | tail -1)
echo "== $T · ${OUT#GODOT-RUN: }"
grep -E "^FAIL|^INFO|SCRIPT ERROR|Parse Error" "$L" | cut -c1-420 | head -${MAX:-40}
