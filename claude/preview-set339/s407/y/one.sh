#!/usr/bin/env bash
# one.sh <run name> <layout> [args]: trial copy s407y/g, own user:// folder, window off the screen
mkdir -p "D:/GitHub/automon-scratch/s407y/appdata/$1"
export APPDATA="D:\\GitHub\\automon-scratch\\s407y\\appdata\\$1"
AM_LANG=th LIMIT=${LIM:-300} LOG="D:/GitHub/automon-scratch/s407y/$1.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --position 6000,200 --audio-driver Dummy --path D:/GitHub/automon-scratch/s407y/g --resolution 1920x1061 -s D:/GitHub/automon-scratch/s407y/pos407y.gd -- D:/GitHub/automon-scratch/s407y/shots "${@:2}" 2>&1 | tail -1 | cut -c1-200
