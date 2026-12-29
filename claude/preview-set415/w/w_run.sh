# set 415w: w_run.sh <tag> <script in w/, s/ ...> <args after out>  (LIM = s, RES = window, P = folder of the scripts)
T=$1; S=$2; shift; shift
mkdir -p D:/GitHub/automon-scratch/s415w/appdata/$T D:/GitHub/automon-scratch/s415w/$T D:/GitHub/automon-scratch/s415w/logs
export APPDATA="D:\\GitHub\\automon-scratch\\s415w\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
rm -f "D:/GitHub/automon-scratch/s415w/logs/$T.log"
AM_LANG=th LIMIT=${LIM:-560} LOG="D:/GitHub/automon-scratch/s415w/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s339zzf/g --resolution ${RES:-1920x1080} --position 6000,200 -s ${P:-D:/GitHub/automon-arena/claude/preview-set415}/$S -- D:/GitHub/automon-scratch/s415w/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR"  "D:/GitHub/automon-scratch/s415w/logs/$T.log" | cut -c1-420 | head -${MAX:-40}
