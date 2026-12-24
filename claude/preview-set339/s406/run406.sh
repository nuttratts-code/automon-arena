#!/usr/bin/env bash
# set 406: run406.sh <game root> <out folder (D:/...)> — the parts of shadow406.gd at the same time, window off the screen, own user:// each
HERE=$(cd "$(dirname "$0")" && pwd -W)
ROOT=$1; OUT=$2
mkdir -p "$OUT"
cd D:/GitHub/automon-arena || exit 1
part() {
	mkdir -p "$OUT/appdata_$1"
	APPDATA=$(cygpath -w "$OUT/appdata_$1") AM_LANG=th LIMIT=150 LOG="$OUT/$1.log" bash .claude/scripts/godot-run.sh \
		D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy \
		--path "$ROOT" --resolution 1920x1080 --position 6000,200 -s "$HERE/shadow406.gd" -- "$OUT" "$1" > "$OUT/$1.run" 2>&1
}
for p in ${PARTS:-battle prep1 prep3 move fight}; do part $p & done
wait
for p in ${PARTS:-battle prep1 prep3 move fight}; do echo "== $p · $(tail -1 "$OUT/$p.run")"; grep -E '^(FAIL|ok  |INFO|DONE)|SCRIPT ERROR|SHADER ERROR|Parse Error' -A1 "$OUT/$p.log" | grep -v '^--' | cut -c1-260 | sort -u | head -20; done
