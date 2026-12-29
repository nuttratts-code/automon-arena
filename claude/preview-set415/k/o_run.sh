# set 415o: o_run.sh <tag> <args of o_over.gd after out>
T=$1; shift
mkdir -p D:/GitHub/automon-scratch/s411fx/appdata/$T
export APPDATA="D:\\GitHub\\automon-scratch\\s411fx\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=80 LOG="D:/GitHub/automon-scratch/s411fx/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080 --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set415/k/o_over.gd -- D:/GitHub/automon-scratch/s411fx/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO side|DONE|FAIL)|SCRIPT ERROR|Parse Error" "D:/GitHub/automon-scratch/s411fx/logs/$T.log" | cut -c1-480 | head -8
