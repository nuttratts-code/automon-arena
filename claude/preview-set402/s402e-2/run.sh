# bash run.sh   (S = this folder; needs <res>/plates from s339zh bake + ../s402d-1/frames as frames/, s402e2_shot.gd from mk2.py)
S=C:/Users/nuttr/AppData/Local/Temp/claude/s/137568935633/scratchpad/e2
for r in 1920x1080 1600x900; do for l in th en; do rm -f $S/r-$r-$l.log
LOG=$S/r-$r-$l.log LIMIT=200 bash /d/GitHub/automon-arena/.claude/scripts/godot-run.sh /d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s342h/g --fixed-fps 30 --resolution $r -s $S/s402e2_shot.gd -- $S/$r $l $r >/dev/null 2>&1 & done; done; wait
grep -hc DONE $S/r-*.log; grep -h "SCRIPT ERROR\|ERROR:" $S/r-*.log | sort | uniq -c | head
