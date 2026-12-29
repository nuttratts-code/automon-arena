#!/usr/bin/env bash
# set 339zzf: run.sh <script res:// or path> <game root> <th|en> <WxH> <tag> [args...] — own user:// folder, window off the screen
export APPDATA='D:\GitHub\automon-scratch\s339zzf\appdata'
SCR=$1; ROOT=$2; LG=$3; WH=$4; TAG=$5; shift 5
cd D:/GitHub/automon-arena || exit 1
AM_LANG=$LG LIMIT=${LIMIT:-400} LOG="D:/GitHub/automon-scratch/s339zzf/logs/$TAG.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path "$ROOT" --resolution "$WH" --position 6000,200 -s "$SCR" -- "$@" | tail -1
grep -E "^(INFO|DONE|SHOTS)|SCRIPT ERROR" "D:/GitHub/automon-scratch/s339zzf/logs/$TAG.log" | cut -c1-300 | head -40
