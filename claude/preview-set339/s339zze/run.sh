#!/usr/bin/env bash
# set 339zze: run.sh <script name in the scratchpad> <game root> <th|en> <dark|light> <WxH> <tag> — own APPDATA, window off the screen
export APPDATA='C:\Users\nuttr\AppData\Local\Temp\claude\s\726939414688\scratchpad\appdata'
S=C:/Users/nuttr/AppData/Local/Temp/claude/s/726939414688/scratchpad
cd D:/GitHub/automon-arena || exit 1
AM_LANG=$3 LIMIT=${LIMIT:-280} LOG="$S/$6.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path "$2" --resolution "$5" --position 6000,200 -s "$S/$1.gd" -- "$S/shots" "$6" "$4" | tail -1
grep -E "^(INFO|DONE)|SCRIPT ERROR" "$S/$6.log" | cut -c1-420
