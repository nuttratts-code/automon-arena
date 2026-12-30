# bash mock.sh <tag> <picA> <picB> <near|lin> <width px>
D=D:/GitHub/automon-scratch/s418-food
AM_LANG=th LIMIT=60 LOG="$D/$1.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080 -s $D/mock2.gd -- $D/out dark "$1" "$2" "$3" "$4" "$5" | tail -1
grep -E "^CARD|^PANEL|^SCALE|SCRIPT ERROR|ERROR:" "$D/$1.log" | head -8
