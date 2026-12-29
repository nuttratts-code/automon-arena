# set 415x: x_run.sh <tag> <script in w/, s/ ...> <args after out>  (LIM = s, RES = window, P = folder of the scripts)
T=$1; S=$2; shift; shift
mkdir -p D:/GitHub/automon-scratch/s415x/appdata/$T D:/GitHub/automon-scratch/s415x/$T D:/GitHub/automon-scratch/s415x/logs
export APPDATA="D:\\GitHub\\automon-scratch\\s415x\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
rm -f "D:/GitHub/automon-scratch/s415x/logs/$T.log"
AM_LANG=th LIMIT=${LIM:-560} LOG="D:/GitHub/automon-scratch/s415x/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s339zzf/g --resolution ${RES:-1920x1080} --position 6000,200 -s ${P:-D:/GitHub/automon-arena/claude/preview-set415}/$S -- D:/GitHub/automon-scratch/s415x/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR"  "D:/GitHub/automon-scratch/s415x/logs/$T.log" | cut -c1-420 | head -${MAX:-40}
