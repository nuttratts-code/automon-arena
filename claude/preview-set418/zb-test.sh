# bash zb-test.sh ["a b c h1 h2"] (h1 h2 = the other two thirds of the arrow pictures of c, t = only the time and the numbers) : plays way 11 in the sample game, one game start per part, side by side. Pictures + logs: automon-scratch/s418-food/zb
G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
Z=D:/GitHub/automon-scratch/s418-food/zb
cp D:/GitHub/automon-arena/claude/preview-set418/zb-test.gd.txt $Z/zb-test.gd
rm -f $Z/test-*.log
for p in ${1:-a b c}; do
  a="--part $p"; [ "${p:0:1}" = h ] && a="--part c --half ${p:1}"; [ $p = t ] && a="--part c --ways"
  AM_LANG=th LIMIT=80 LOG="$Z/test-$p.log" bash D:/GitHub/automon-arena/.claude/scripts/godot-run.sh "$G" --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080 -s $Z/zb-test.gd -- --shots "$Z/out" $a | tail -1 &
done; wait
for p in ${1:-a b c}; do echo "== $p"; grep -E "FAIL|PASS|SCRIPT ERROR|Parse|WAY|DONE|at: .*(give|zb-test|popups|app)" "$Z/test-$p.log" | cut -c1-200 | head -${2:-22}; done
