# set 416b: p_tests.sh <g|gb> <names>... : the sample's Godot tests, each file in its own process, 5 at a time
W=$1; shift
S=/d/GitHub/automon-scratch/s416; G=D:/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
P=D:/GitHub/automon-scratch/s339zzf/g; [ $W = gb ] && P=D:/GitHub/automon-scratch/s416/gb
export S G P W
printf '%s\n' "$@" | xargs -P 5 -I{} bash -c 'mkdir -p $S/appdata-t$W-{}; APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-t$W-{}" TESTS_ONLY={} timeout ${LIM:-540} $G --headless --path $P -s res://tests/run.gd > $S/logs/t-$W-{}.log 2>&1; echo "$W {} exit $? : $(grep "GODOT TESTS" $S/logs/t-$W-{}.log)"; grep "^FAIL" $S/logs/t-$W-{}.log | cut -c1-230'
