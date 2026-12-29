#!/usr/bin/env bash
# set 415k: as automon-scratch/s411fx/run_p.sh, with the language first: run_l.sh <th|en> <script> <WxH> <tag> [args...]
LANG_=$1; SCR=$2; WH=$3; TAG=$4; shift 4
mkdir -p D:/GitHub/automon-scratch/s411fx/appdata/$TAG
export APPDATA="D:\\GitHub\\automon-scratch\\s411fx\\appdata\\$TAG"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=$LANG_ LIMIT=${LIMIT:-120} LOG="D:/GitHub/automon-scratch/s411fx/logs/$TAG.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution "$WH" --position 6000,200 -s "$SCR" -- "$@" | tail -1
grep -E "^(INFO|DONE|CLICK| *FAIL)|SCRIPT ERROR|SHADER ERROR|Parse Error" "D:/GitHub/automon-scratch/s411fx/logs/$TAG.log" | cut -c1-260 | head -${LINES_MAX:-60}
