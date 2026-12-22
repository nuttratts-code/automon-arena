# bash run.sh <res> <mode...>
R="$1"; shift
mkdir -p D:/GitHub/automon-scratch/s339zo/out-$R
for m in "$@"; do rm -f D:/GitHub/automon-scratch/s339zo/r-$R-$m.log
LOG=D:/GitHub/automon-scratch/s339zo/r-$R-$m.log LIMIT=200 bash /d/GitHub/automon-arena/.claude/scripts/godot-run.sh /d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s342h/g --resolution $R -s D:/GitHub/automon-scratch/s339zo/s339zo_shot.gd -- D:/GitHub/automon-scratch/s339zo/out-$R $m D:/GitHub/automon-scratch/r38port/godot/data/ui_shop D:/GitHub/automon-scratch/s339zo/light >/dev/null 2>&1 & done; wait
grep -hE "^DONE|^MISS|^ICON|HANG|^GODOT" D:/GitHub/automon-scratch/s339zo/r-$R-*.log | sort | uniq -c | cut -c1-150
grep -hE -A2 "SCRIPT ERROR|Parse Error" D:/GitHub/automon-scratch/s339zo/r-$R-*.log | sort | uniq -c | head -20 | cut -c1-200
