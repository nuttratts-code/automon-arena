#!/usr/bin/env bash
# zzq_run.sh <work folder> <tag> <speed> <max s> <fire|bolt|mix> <round> <hits> : read-only, window off the screen, own user:// folder, 16-26 s a run (2 at once is fine)
# then: cd <work folder>, python zzq_sheet.py (reads the tags m12x1 + m3x2; change the list for others)
S=$1; TAG=$2; shift 2
mkdir -p "$S/ad_$TAG"
export APPDATA="$(cygpath -w "$S/ad_$TAG")"
HERE=$(cygpath -m "$(cd "$(dirname "$0")" && pwd)")
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=90 LOG="$S/$TAG.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path "${P:-D:/GitHub/automon-scratch/s339zzf/g}" --resolution 1920x1061 --position 6000,200 -s "$HERE/zzq_hitrec.gd" -- "$S/$TAG" "$@" | tail -1
grep -E "^(INFO|DONE)|SCRIPT ERROR|Parse Error" "$S/$TAG.log" | sort | uniq -c | cut -c1-300 | head
