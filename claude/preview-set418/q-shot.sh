# bash q-shot.sh <th|en> : all 53 item cards + the other pages that show items, two game starts side by side. Pictures: automon-scratch/s418-food/q/out-<lang>
L=${1:-th}
D=D:/GitHub/automon-scratch/s418-food/q
G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
A="--rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080"
rm -f "$D/q-cards-$L.log" "$D/q-pages-$L.log"   # godot-run.sh adds to an old log
run() { AM_LANG=$L LIMIT=90 LOG="$D/$1-$L.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$G" $A -s "$D/$1.gd" -- "${@:2}" | tail -1; }
if [ "$L" = th ] && [ -z "${2:-}" ]; then C=(T1,T3,T4 X8,X2,X3 U8,U7,X9 T5,S7,S8 F6,T10,T11 T12,S5,U6 C1,T9,X7 S2,T6,C5 S1,C3,F1 U4,X6,X5 S6,C7,X1 T7,U3,C4 C6,U5,F2 S4,F3,X10 X11,C8,U2 X4,T8,D1 D2,D3,D4 D5,D6); else C=(T1,T3,T4 X8,X2,X3); fi   # a 2nd word = the two first groups only
run q-cards "$D/out-$L" dark $L "${C[@]}" &
run q-pages --shots "$D/out-$L" &
wait
grep -hE "SCRIPT ERROR|Parse Error|CLICK TEST|INFO bad|DONE|at: .*gd" "$D/q-cards-$L.log" "$D/q-pages-$L.log" | sort | uniq -c | head -20
