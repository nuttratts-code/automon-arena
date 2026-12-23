#!/usr/bin/env bash
# set 339zzh: click.sh <game root> <th|en> <WxH> <log name> [headless | shots dir] — the mouse test of every page, own user:// folder
export APPDATA='D:\GitHub\automon-scratch\s339zzf\appdata'
L="D:/GitHub/automon-scratch/s339zzf/logs/$4.log"
cd D:/GitHub/automon-arena || exit 1
if [ "$5" = headless ]; then W=(--headless); S=(); else W=(--rendering-driver opengl3 --position 6000,200); S=(-- --shots "$5"); fi
AM_LANG=$2 LIMIT=240 LOG="$L" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe "${W[@]}" --audio-driver Dummy --path "$1" --resolution "$3" -s res://tests/click.gd "${S[@]}" | tail -1
grep -E "^FAIL|CLICK TEST|Parse Error" "$L" | cut -c1-240 | head -${MAX:-60}
