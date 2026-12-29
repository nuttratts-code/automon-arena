# 415q: q_run.sh <shots folder> <alt> [noshield]
S=$1; a=$2
mkdir -p D:/GitHub/automon-scratch/s415q/appdata/$S$a D:/GitHub/automon-scratch/s415q/$S D:/GitHub/automon-scratch/s415q/logs
export APPDATA="D:\\GitHub\\automon-scratch\\s415q\\appdata\\$S$a"; cd D:/GitHub/automon-arena
AM_LANG=th LIMIT=100 LOG="D:/GitHub/automon-scratch/s415q/logs/$S$a.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s415q/g --resolution 1920x1080 --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set415/q/q_shots.gd -- D:/GitHub/automon-scratch/s415q/$S $a $3 | tail -1
grep -hE "^(DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR" D:/GitHub/automon-scratch/s415q/logs/$S$a.log | sort | uniq -c
