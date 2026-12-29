# bash run.sh <suffix> <res...>   suffix "" = pass 1 (T lines) · "-2" = pass 2 (shots). S = this folder
S=C:/Users/nuttr/AppData/Local/Temp/claude/s/512082346632/scratchpad/f4
SUF="$1"; shift
for r in "$@"; do for l in th en; do rm -f $S/r-$r-$l$SUF.log; mkdir -p $S/$r
LOG=$S/r-$r-$l$SUF.log LIMIT=120 bash /d/GitHub/automon-arena/.claude/scripts/godot-run.sh /d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s342h/g --resolution $r -s $S/s402f4_shot.gd -- $S/$r $l >/dev/null 2>&1 & done; done; wait
grep -hE "^DONE|^PLACE|^DARK|^MISS|^COL|^T " $S/r-*$SUF.log | sort | uniq -c | cut -c1-170; grep -h "SCRIPT ERROR\|ERROR:\|Parse" $S/r-*$SUF.log | sort | uniq -c | head
