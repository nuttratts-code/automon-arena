#!/usr/bin/env bash
# set 415n: n_run.sh <tag> <args of n_film.gd after out>; several can run at the same time (own appdata + log)
T=$1; shift
mkdir -p D:/GitHub/automon-scratch/s411fx/appdata/$T
export APPDATA="D:\\GitHub\\automon-scratch\\s411fx\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=100 LOG="D:/GitHub/automon-scratch/s411fx/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080 --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set415/k/n_film.gd -- D:/GitHub/automon-scratch/s411fx/$T "$@" | tail -1
grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR" "D:/GitHub/automon-scratch/s411fx/logs/$T.log" | cut -c1-200 | head -24
