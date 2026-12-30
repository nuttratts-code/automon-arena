# set 416b: p_same.sh <file no>... : p_same.gd on golden battle files, half a file per process
G=/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
for i in "$@"; do for f in 0 250; do FROM=$f "$G" --headless --path D:/GitHub/automon-scratch/s339zzf/g -s D:/GitHub/automon-arena/claude/preview-set416/p/p_same.gd -- $i 2>&1 | grep -E "INFO|FAIL|ERROR" & done; done; wait
