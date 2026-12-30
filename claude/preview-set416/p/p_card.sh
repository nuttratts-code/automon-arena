# set 416c: p_card.sh <tag> <game folder>: p_card.gd, five cases side by side (fixed step)
cd D:/GitHub/automon-arena || exit 1
for c in "0 x16" "3 skip" "6 now"; do
  set -- "$1" "$2" $c
  n=card$3$4
  mkdir -p D:/GitHub/automon-scratch/s416/cmp/$1/$n D:/GitHub/automon-scratch/s416/appdata-$n-$1
  ( APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-$n-$1" AM_LANG=th LIMIT=100 LOG="D:/GitHub/automon-scratch/s416/logs/$1-$n.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --audio-driver Dummy --fixed-fps 60 --path $2 --resolution 1600x900 --position 6000,200 -s D:/GitHub/automon-arena/claude/preview-set416/p/p_card.gd -- D:/GitHub/automon-scratch/s416/cmp/$1/$n $3 $4 | tail -1
  grep -hE "^(INFO|DONE|FAIL)|ERROR" "D:/GitHub/automon-scratch/s416/logs/$1-$n.log" | cut -c1-260 | head -8 ) &
done
wait
