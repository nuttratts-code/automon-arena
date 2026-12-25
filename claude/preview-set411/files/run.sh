#!/usr/bin/env bash
# set 411: run.sh <res:// script> <WxH> <tag> [args...] — own user:// folder, window off the screen
SCR=$1; WH=$2; TAG=$3; shift 3
mkdir -p D:/GitHub/automon-scratch/s411fx/appdata/$TAG
export APPDATA="D:\\GitHub\\automon-scratch\\s411fx\\appdata\\$TAG"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=${LIMIT:-240} LOG="D:/GitHub/automon-scratch/s411fx/logs/$TAG.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s411fx/g --resolution "$WH" --position 6000,200 -s "$SCR" -- "$@" | tail -1
grep -E "^(INFO|DONE)|SCRIPT ERROR|SHADER ERROR|Parse Error" "D:/GitHub/automon-scratch/s411fx/logs/$TAG.log" | sort | uniq -c | sort -rn | cut -c1-220 | head -${LINES_MAX:-30}
