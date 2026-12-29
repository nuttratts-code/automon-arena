#!/usr/bin/env bash
# set 403b, B1: pack.sh <project copy> <name> — export the pack of that copy, then run it outside any project folder
export APPDATA="D:\\GitHub\\automon-scratch\\s339zzf\\appdata403\\$2"
W=D:/GitHub/automon-scratch/s339zzf/exp403; X=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
mkdir -p "$W/run_$2" "D:/GitHub/automon-scratch/s339zzf/appdata403/$2"
cd D:/GitHub/automon-arena || exit 1
LIMIT=170 LOG="$W/export_$2.log" bash .claude/scripts/godot-run.sh "$X" --headless --path "$1" --export-pack Web "$W/run_$2/game.pck" | tail -1
grep -iE "error|template" "$W/export_$2.log" | sort | uniq -c | head -8 | cut -c1-200
ls -la "$W/run_$2" | tail -n +4
cp "$W/pack403.gd" "$W/run_$2/pack403.gd"
cd "$W/run_$2" || exit 1
LIMIT=60 LOG="$W/pack_$2.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$X" --rendering-driver opengl3 --position 6000,200 --audio-driver Dummy --resolution 1366x768 --main-pack "$W/run_$2/game.pck" -s "$W/run_$2/pack403.gd" -- "$W/pack_$2.png" | tail -1
grep -E "^INFO" "$W/pack_$2.log" | cut -c1-260
