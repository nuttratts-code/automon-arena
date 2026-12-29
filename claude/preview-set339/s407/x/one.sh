#!/usr/bin/env bash
# one.sh <name>: one test window with its own user:// folder, off the screen
SP="C:/Users/nuttr/AppData/Local/Temp/claude/s/256120106506/scratchpad"
mkdir -p "$SP/appdata/$1" "$SP/shots"
export APPDATA="C:\\Users\\nuttr\\AppData\\Local\\Temp\\claude\\s\\256120106506\\scratchpad\\appdata\\$1"
rm -f "$SP/$1.log"
AM_LANG=th LIMIT=100 LOG="$SP/$1.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --position 6000,200 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1061 -s "$SP/pos407.gd" -- "$SP/shots" "$1" 2>&1 | tail -1 | cut -c1-200
