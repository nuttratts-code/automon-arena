# set 416e: p_ends.sh <tag> <game folder> <case>...: p_ends.gd, all cases side by side (fixed step)
cd D:/GitHub/automon-arena || exit 1
T=$1; P=$2; shift; shift
S=D:/GitHub/automon-scratch/s416; G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
for k in "$@"; do
  mkdir -p $S/cmp/$T/end$k $S/appdata-end$k-$T
  ( APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-end$k-$T" AM_LANG=th LIMIT=${LIM:-80} LOG="$S/logs/$T-end$k.log" bash .claude/scripts/godot-run.sh $G --audio-driver Dummy --fixed-fps 60 --path $P --resolution 1600x900 --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set416/p/p_ends.gd -- $S/cmp/$T/end$k $k > /dev/null
  echo "$T $k: $(grep -hE '^(INFO|DONE|FAIL)|ERROR' $S/logs/$T-end$k.log | cut -c1-200 | head -6 | tr '\n' ' ')" ) &
done
wait
