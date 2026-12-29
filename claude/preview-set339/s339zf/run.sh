S=C:/Users/nuttr/AppData/Local/Temp/claude/s/222847437632/scratchpad/zf
for r in 1920x1080 1600x900; do for l in ${L:-th en}; do mkdir -p $S/$r; rm -f $S/r-$r-$l.log
LOG=$S/r-$r-$l.log LIMIT=90 bash /d/GitHub/automon-arena/.claude/scripts/godot-run.sh /d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s342h/g --resolution $r -s $S/s339zf_shot.gd -- $S/$r $l $r >/dev/null 2>&1 & done; done; wait
grep -hc DONE $S/r-*.log; grep -h "SCRIPT ERROR\|ERROR:" $S/r-*.log | sort | uniq -c | head
