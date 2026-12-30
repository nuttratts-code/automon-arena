#!/usr/bin/env bash
# set 417: shoot.sh <out dir> <log name> <light|dark> — the run end page of the sample, own user:// folder
export APPDATA="D:\\GitHub\\automon-scratch\\s339zzf\\appdata403\\s417-$3"; mkdir -p "D:/GitHub/automon-scratch/s339zzf/appdata403/s417-$3"
L="D:/GitHub/automon-scratch/s339zzf/logs/$2.log"; rm -f "$L"
W=D:/GitHub/automon-arena/.claude/worktrees/brave-nobel-8472b6
LIMIT=120 LOG="$L" bash "$W/.claude/scripts/godot-run.sh" D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe \
  --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1600x900 --position 6000,200 \
  -s "$W/claude/preview-set417/s417_end.gd" -- --out "$1" "--$3" | tail -1
grep -E "^S417|Parse Error|SCRIPT ERROR" "$L" | cut -c1-260 | head -12
