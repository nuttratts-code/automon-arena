# set 415z-3: z3_run.sh <game folder> <tag> <args after out> : one run of z3_shots.gd, pictures in automon-scratch/s415z3/<tag>
G=$1; T=$2; shift; shift
mkdir -p D:/GitHub/automon-scratch/s415z3/appdata/$T D:/GitHub/automon-scratch/s415z3/$T D:/GitHub/automon-scratch/s415z3/logs
: > D:/GitHub/automon-scratch/s415z3/logs/$T.log
export APPDATA="D:\\GitHub\\automon-scratch\\s415z3\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=${LIM:-100} LOG="D:/GitHub/automon-scratch/s415z3/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path $G --resolution ${RES:-1920x1080} --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set415/z3/z3_shots.gd -- D:/GitHub/automon-scratch/s415z3/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR|^ *at: .*(battle_view|afx_bar|attack_fx|dmg_num|stage3d|z3_shots)" "D:/GitHub/automon-scratch/s415z3/logs/$T.log" | grep -v "INFO BOX" | sort | uniq -c | sort -k2 | cut -c1-230 | head -${MAX:-14}
