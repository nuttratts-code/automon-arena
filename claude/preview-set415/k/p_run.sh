# set 415p: p_run.sh <tag> <script.gd> <args of the script after out>
T=$1; S=$2; shift; shift
mkdir -p D:/GitHub/automon-scratch/s411fx/appdata/$T
export APPDATA="D:\\GitHub\\automon-scratch\\s411fx\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=${LIM:-560} LOG="D:/GitHub/automon-scratch/s411fx/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s339zzf/g --resolution ${RES:-1920x1080} --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set415/k/$S -- D:/GitHub/automon-scratch/s411fx/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error"  "D:/GitHub/automon-scratch/s411fx/logs/$T.log" | cut -c1-300 | sort | uniq -c | sort -rn | head -12
