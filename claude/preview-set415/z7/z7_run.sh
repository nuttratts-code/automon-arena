# set 415z-3: z3_run2.sh, set 415z-5: SC = script, B = folder. <game folder> <tag> <args after out> : one run of z3_shots.gd, pictures in automon-scratch/s415z7/<tag>
B=${B:-D:/GitHub/automon-scratch/s415z7}; G=$1; T=$2; shift; shift
mkdir -p $B/appdata/$T $B/$T $B/logs
: > $B/logs/$T.log
export APPDATA="${B//\//\\}\\appdata\\$T"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=${LIM:-100} LOG="$B/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path $G --resolution ${RES:-1920x1080} --position 6000,200 -s ${SC:-D:/GitHub/automon-arena/claude/preview-set415/z7/z7_life.gd} -- $B/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR|^ *at: .*(battle_view|afx_bar|attack_fx|dmg_num|stage3d|z3_shots|z7_life|battle_team|detail_panel)" "$B/logs/$T.log" | grep -v "INFO BOX" | sort | uniq -c | sort -k2 | cut -c1-230 | head -${MAX:-14}
