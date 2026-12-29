#!/usr/bin/env bash
# set 339zzn-3: shot3.sh <game folder name> <th|en> <out name> <rule|pics|grid|cells|uv|dbg|handle> [WxH]  (parts can run at the same time)
export APPDATA="D:\\GitHub\\automon-scratch\\s339zzf\\appdata403\\zzn_$3"; mkdir -p "D:/GitHub/automon-scratch/s339zzf/appdata403/zzn_$3"
L="D:/GitHub/automon-scratch/s339zzf/logs/zzn_$3.log"; rm -f "$L"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=$2 LIMIT=170 LOG="$L" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --position 6000,200 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/$1 --resolution ${5:-1920x1061} -s D:/GitHub/automon-arena/claude/preview-set339/s339zzn3/shot339zzn3.gd -- D:/GitHub/automon-scratch/s339zzf/zzn/$3 a $2 $4 | tail -1
grep -E "^INFO (box|rule|sway|grid)|SCRIPT ERROR|SHADER ERROR|Parse Error|error\(" "$L" | cut -c1-420 | sort -u | head -20
