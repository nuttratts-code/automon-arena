#!/usr/bin/env bash
# set 339zzd shots. bash run.sh <game root> <th|en> <dark|light> <WxH> <tag>
# own APPDATA: the owner's game may be running on the same user:// folder · --position: off the screen
export APPDATA='C:\Users\nuttr\AppData\Local\Temp\claude\s\636588795388\scratchpad\appdata'
X=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
W=D:/GitHub/automon-scratch/s339zzd
AM_LANG=$2 LIMIT=${LIMIT:-100} LOG="$W/$5.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$X" --rendering-driver opengl3 --audio-driver Dummy --path "$1" --resolution "$4" --position 6000,200 -s "$W/s339zzd_shot.gd" -- "$W/shots" "$5" "$3" | tail -1
echo "$5 · script errors $(grep -c 'SCRIPT ERROR' "$W/$5.log")"
grep -hE "^(INFO|SHOT)|SCRIPT ERROR" "$W/$5.log" | cut -c1-420
