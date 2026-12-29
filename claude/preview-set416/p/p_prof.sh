# set 416: p_prof.sh <tag> <args of p_perf.gd after out> : the game with the function clock on. Its numbers are too high (the clock costs time): use them to compare, not as ms
T=$1; shift
mkdir -p D:/GitHub/automon-scratch/s416/logs
G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
"$G" --headless --path D:/GitHub/automon-scratch/s416 -s D:/GitHub/automon-arena/claude/preview-set416/p/p_prof.gd -- 6124 ${LIM:-90} ${SLOW:-3} > D:/GitHub/automon-scratch/s416/logs/$T-prof.log 2>&1 &
sleep 2
export APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata"
cd D:/GitHub/automon-arena
AM_LANG=th LIMIT=${LIM:-90} LOG="D:/GitHub/automon-scratch/s416/logs/$T.log" bash .claude/scripts/godot-run.sh "$G" --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1600x900 --position 6000,200 --remote-debug tcp://127.0.0.1:6124 -s D:/GitHub/automon-arena/claude/preview-set416/p/p_perf.gd -- D:/GitHub/automon-scratch/s416/$T "$@" | tail -1
wait
grep -cE "SCRIPT ERROR|Parse Error" D:/GitHub/automon-scratch/s416/logs/$T.log D:/GitHub/automon-scratch/s416/logs/$T-prof.log
