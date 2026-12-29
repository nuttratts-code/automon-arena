# both sizes at the same time: bash run_fight.sh <work dir>
W=$1; G=/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe; cd /d/GitHub/automon-arena
for r in 1920x1080 1600x900; do (LIMIT=100 LOG=$W/f$r.log bash .claude/scripts/godot-run.sh $G --rendering-driver opengl3 --audio-driver Dummy --path D:/GitHub/automon-scratch/s342h/g --resolution $r -s $W/s339z_fight.gd -- $W/f$r $r) & done; wait
