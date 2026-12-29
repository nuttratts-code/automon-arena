# set 415z: z_run.sh <tag> <script.gd> <args after out>  (LIM = s, RES = window). Runs on the COPY s415z/g only
T=$1; S=$2; shift; shift
mkdir -p D:/GitHub/automon-scratch/s415z/appdata/$T D:/GitHub/automon-scratch/s415z/$T D:/GitHub/automon-scratch/s415z/logs
export APPDATA="D:\\GitHub\\automon-scratch\\s415z\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=${LIM:-90} LOG="D:/GitHub/automon-scratch/s415z/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s415z/g --resolution ${RES:-1920x1080} --position 6000,200 -s D:/GitHub/automon-scratch/s415z/scripts/$S -- D:/GitHub/automon-scratch/s415z/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR" "D:/GitHub/automon-scratch/s415z/logs/$T.log" | cut -c1-${W:-420} | head -${MAX:-40}
