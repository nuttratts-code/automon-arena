# run.sh <tag> <from> <to> : one part of the owner's last fight as pictures
mkdir -p "D:/GitHub/automon-scratch/s415z8/appdata/${1:?}" D:/GitHub/automon-scratch/s415z8/fr D:/GitHub/automon-scratch/s415z8/logs
export APPDATA="D:/GitHub/automon-scratch/s415z8/appdata/${1:?}"
cd D:/GitHub/automon-arena || exit 1
AM_LANG=th LIMIT=280 LOG="D:/GitHub/automon-scratch/s415z8/logs/${1:?}.log" bash .claude/scripts/godot-run.sh D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --path D:/GitHub/automon-scratch/s339zzf/g --resolution 1920x1080 --position 6000,200 -s D:/GitHub/automon-scratch/s415z8/last_fight.gd -- D:/GitHub/automon-scratch/s415z8/fr D:/GitHub/automon-scratch/s415z8/replays.json "$2" "$3" | tail -2
