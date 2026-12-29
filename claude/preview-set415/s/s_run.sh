# set 415s: s_run.sh <tag> <script in s/ or k/> <args after out>  (LIM = s, RES = window)
T=$1; S=$2; shift; shift
mkdir -p D:/GitHub/automon-scratch/s415s/appdata/$T D:/GitHub/automon-scratch/s415s/$T D:/GitHub/automon-scratch/s415s/logs
export APPDATA="D:\\GitHub\\automon-scratch\\s415s\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
rm -f "D:/GitHub/automon-scratch/s415s/logs/$T.log"
AM_LANG=th LIMIT=${LIM:-560} LOG="D:/GitHub/automon-scratch/s415s/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s339zzf/g --resolution ${RES:-1920x1080} --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set415/$S -- D:/GitHub/automon-scratch/s415s/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR"  "D:/GitHub/automon-scratch/s415s/logs/$T.log" | cut -c1-420 | head -${MAX:-40}
