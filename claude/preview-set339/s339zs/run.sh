#!/usr/bin/env bash
# set 339zs shots. bash run.sh <game root> <out root> <th|en> <dark|light> <WxH> <tag>
X=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
AM_LANG=$3 LIMIT=240 LOG="$2/$6.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$X" --rendering-driver opengl3 --audio-driver Dummy --path "$1" --resolution "$5" -s "$2/s339zs_shot.gd" -- "$2/$6" "$4" "$6"
echo "$6 exit $? · script errors $(grep -c 'SCRIPT ERROR' "$2/$6.log")"
