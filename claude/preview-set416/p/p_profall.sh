# set 416d: p_profall.sh <tag> <args of p_all.gd after out> : p_all.gd with the function clock on; then p_profall.py lists what the slowest picture of every part did (its ms are too high)
T=$1; shift
L=D:/GitHub/automon-scratch/s416/logs
G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
"$G" --headless --path D:/GitHub/automon-scratch/s416 -s D:/GitHub/automon-arena/claude/preview-set416/p/p_prof.gd -- 6124 ${LIM:-90} 3 > $L/$T-prof.log 2>&1 &
sleep 2
export APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata" FREE=1 PROF=1
cd D:/GitHub/automon-arena
mkdir -p D:/GitHub/automon-scratch/s416/$T
AM_LANG=th LIMIT=${LIM:-90} LOG="$L/$T.log" bash .claude/scripts/godot-run.sh "$G" --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1600x900 --position 120,60 --remote-debug tcp://127.0.0.1:6124 -s D:/GitHub/automon-arena/claude/preview-set416/p/${SC:-p_all.gd} -- D:/GitHub/automon-scratch/s416/$T "$@" | tail -1 | cut -c1-80
wait
python claude/preview-set416/p/p_profall.py ${MIN:-30} $L/$T-prof.log
