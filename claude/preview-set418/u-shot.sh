# bash u-shot.sh <th|en> : the built item card, its looks and real presses. Pictures: automon-scratch/s418-food/u/out
L=${1:-th}
D=D:/GitHub/automon-scratch/s418-food/u
G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
cp D:/GitHub/automon-arena/claude/preview-set418/u-cards.gd.txt $D/u-cards.gd
rm -f "$D/cards-$L.log"
AM_LANG=$L LIMIT=90 LOG="$D/cards-$L.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$G" --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080 -s "$D/u-cards.gd" -- "$D/out" dark $L win:X10,D6,X9 boss:X9,T10 sc:T10,X7,F1 win:T8,X8,C4 | tail -1
grep -hE "SCRIPT ERROR|Parse Error|ERROR|TEST|CARD|PANEL|DONE|at: .*gd" "$D/cards-$L.log" | head -40
