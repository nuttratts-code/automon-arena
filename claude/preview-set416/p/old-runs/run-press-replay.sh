# set 416: p_run.sh <tag> <script in p/> <args after out> ; DBG=1 = with a debugger attached, as F5 in the editor does (p_dbg.py listens)
# RES = window · LIM = s · run alone, no --fixed-fps
T=$1; S=$2; shift; shift
mkdir -p D:/GitHub/automon-scratch/s416/appdata-press-replay D:/GitHub/automon-scratch/s416/$T D:/GitHub/automon-scratch/s416/logs
export APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-press-replay"
cd D:/GitHub/automon-arena || exit 1
rm -f "D:/GitHub/automon-scratch/s416/logs/$T.log"
D=""
if [ "${DBG:-0}" = 1 ]; then
  python claude/preview-set416/p/p_dbg.py 6123 ${LIM:-200} &
  D="--remote-debug tcp://127.0.0.1:6123"
  sleep 1
fi
AM_LANG=th LIMIT=${LIM:-200} LOG="D:/GitHub/automon-scratch/s416/logs/$T.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --audio-driver Dummy --path ${GAME:-D:/GitHub/automon-scratch/s339zzf/g} --resolution ${RES:-1600x900} --position ${POS:-6000,200} $D -s D:/GitHub/automon-arena/claude/preview-set416/p/$S -- D:/GitHub/automon-scratch/s416/$T "$@" | tail -1
echo "== $T"; grep -E "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR" "D:/GitHub/automon-scratch/s416/logs/$T.log" | cut -c1-${W:-420} | head -${MAX:-60}
