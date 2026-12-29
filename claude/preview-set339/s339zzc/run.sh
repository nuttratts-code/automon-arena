#!/usr/bin/env bash
# set 339zzc shots. bash run.sh <script name without .gd> <game root> <th|en> <dark|light> <WxH> <tag> [more args]
X=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
W=D:/GitHub/automon-scratch/s339zzc
# --position: off the screen, so the shot window does not pop up in the owner's way (a minimised window draws nothing = blank picture)
rm -f "D:/GitHub/automon-scratch/s339zzc/$1-$6.log"
AM_LANG=$3 LIMIT=${LIMIT:-240} LOG="$W/$1-$6.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$X" --rendering-driver opengl3 --audio-driver Dummy --path "$2" --resolution "$5" --position 6000,200 -s "$W/$1.gd" -- "$W/shots" "$6" "$4" "${@:7}" | tail -1
echo "$6 · script errors $(grep -c 'SCRIPT ERROR' "$W/$1-$6.log")"
grep -hE "^(OK|BAD|INFO|SHOT)" "$W/$1-$6.log"
