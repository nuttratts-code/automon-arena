# set 416b: p_shot.sh <tag> <part>... : p_cmp.gd, every part in its own window at the same time (fixed step, so the load changes nothing). GAME=D:/GitHub/automon-scratch/s416/gb = the old game
T=$1; shift
mkdir -p D:/GitHub/automon-scratch/s416/logs
cd D:/GitHub/automon-arena || exit 1
for p in "$@"; do
  mkdir -p D:/GitHub/automon-scratch/s416/cmp/$T/$p D:/GitHub/automon-scratch/s416/appdata-$p-oc
  ( APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-$p-oc" AM_LANG=th LIMIT=${LIM:-110} LOG="D:/GitHub/automon-scratch/s416/logs/c-$T-$p.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --audio-driver Dummy --fixed-fps 60 --path ${GAME:-D:/GitHub/automon-scratch/s339zzf/g} --resolution 1600x900 --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set416/p/p_cmp.gd -- D:/GitHub/automon-scratch/s416/cmp/$T/$p $p | tail -1
  grep -hE "^(INFO|DONE|FAIL)|SCRIPT ERROR|Parse Error|SHADER ERROR" "D:/GitHub/automon-scratch/s416/logs/c-$T-$p.log" | cut -c1-300 | head -12 ) &
done
wait
