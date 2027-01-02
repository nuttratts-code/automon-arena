# bash r-shot.sh : three game starts side by side (now, backpack, chest). Pictures: automon-scratch/s418-food/r/<name>/
G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
run() { AM_LANG=th LIMIT=90 LOG="D:/GitHub/automon-scratch/s418-food/r/$1.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$G" --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080 -s D:/GitHub/automon-scratch/s418-food/r/r-shot.gd -- --shots "D:/GitHub/automon-scratch/s418-food/r/$1" --icon "$2" | tail -1; }
rm -f D:/GitHub/automon-scratch/s418-food/r/*.log
run now none & run backpack D:/GitHub/automon-arena/claude/preview-set418/r-backpack-b.png & run chest D:/GitHub/automon-arena/claude/preview-set418/r-chest-b.png & wait
grep -hE "SCRIPT ERROR|Parse Error|INFO|at: .*r-shot" D:/GitHub/automon-scratch/s418-food/r/*.log | sort | uniq -c | cut -c1-200 | head -24
