#!/usr/bin/env bash
# set 339zv offer shots. bash run.sh <game root> <th|en> <dark|light> <WxH> <tag> <rune|food> <full 0|1>
X=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
W=D:/GitHub/automon-scratch/s339zv
rm -f "D:/GitHub/automon-scratch/s339zv/offer-$5.log"
AM_LANG=$2 LIMIT=240 LOG="$W/offer-$5.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$X" --rendering-driver opengl3 --audio-driver Dummy --path "$1" --resolution "$4" -s "$W/s339zv_offer.gd" -- "$W/offer" "$3" "$5" "$6" "$7" | tail -1
echo "$5 · script errors $(grep -c 'SCRIPT ERROR' "$W/offer-$5.log")"
grep -h "^PANEL" "$W/offer-$5.log"
