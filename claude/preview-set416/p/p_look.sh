# set 416g: p_look.sh <tag> "<part args>" ... : p_look.gd on s416/fo (before 416e) and s416/fn (now), both with fixed phases (p_fix2.sh first), all side by side, then compared. ONLY=fn = the new side alone
S=D:/GitHub/automon-scratch/s416; H=D:/GitHub/automon-arena/claude/preview-set416/p; T=$1; shift
cd D:/GitHub/automon-arena || exit 1
for w in ${ONLY:-fo fn}; do for a in "$@"; do
  k=${a// /}; d=$S/cmp/$T-$w/$k; mkdir -p $d $S/appdata-l$w$k $S/logs; rm -f $d/*.png
  ( APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-l$w$k" AM_LANG=th LIMIT=${LIM:-110} LOG="$S/logs/l-$T-$w-$k.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --audio-driver Dummy --fixed-fps 60 --path $S/$w --resolution 1600x900 --position 6000,200 -s $H/p_look.gd -- $d $a | tail -1 | cut -c1-60
    echo "$w $a:"; grep -hE "^(DONE|FAIL)|SCRIPT ERROR|Parse Error|NOT THERE|NO FIGHT" "$S/logs/l-$T-$w-$k.log" | cut -c1-200 | head -6 ) &
done; done; wait
python $H/p_cmp.py $T-fo $T-fn $(for a in "$@"; do echo ${a// /}; done)
