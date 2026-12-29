# set 415y-3: y3_run.sh <game folder> <tag> <script under preview-set415> <args after out>  (LIM = s, RES = window)
G=$1; T=$2; S=$3; shift; shift; shift
mkdir -p D:/GitHub/automon-scratch/s415y3/appdata/$T D:/GitHub/automon-scratch/s415y3/$T D:/GitHub/automon-scratch/s415y3/logs
export APPDATA="D:\\GitHub\\automon-scratch\\s415y3\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
rm -f "D:/GitHub/automon-scratch/s415y3/logs/$T.log"
AM_LANG=${LG:-th} LIMIT=${LIM:-560} LOG="D:/GitHub/automon-scratch/s415y3/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy ${FIX---fixed-fps 60} --path $G --resolution ${RES:-1920x1080} --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set415/$S -- D:/GitHub/automon-scratch/s415y3/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR" "D:/GitHub/automon-scratch/s415y3/logs/$T.log" | cut -c1-420 | head -${MAX:-40}
