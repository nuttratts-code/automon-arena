#!/usr/bin/env bash
# set 411zh: rec.sh <plain|arena> <out folder> [ids,…] — records from the copy D:/GitHub/automon-scratch/vfxhub/g, window off the screen (README "Effects tab")
HERE=$(cd "$(dirname "$0")" && pwd)
W=D:/GitHub/automon-scratch/vfxhub
TAG=$1_${3%%,*} # own user folder + log per run, so 4 can run at once
mkdir -p "$W/appdata/$TAG" "$W/logs" "$2"
cp "$HERE/rec.gd" "$W/g/out/vfx_rec.gd"
export APPDATA="D:\\GitHub\\automon-scratch\\vfxhub\\appdata\\$TAG"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=${LIMIT:-580} LOG="$W/logs/$TAG.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path "$W/g" --resolution 1366x768 --position 6000,200 -s res://out/vfx_rec.gd -- "$2" "$1" $3 | tail -1
grep -E "^(INFO|DONE)|SCRIPT ERROR|SHADER ERROR|Parse Error" "$W/logs/$TAG.log" | cut -c1-220 | head -40
