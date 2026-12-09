#!/bin/sh
# usage: meas.sh <tag>  → 1920x1061 real-time runs of the r4r probes (split, live, twitch noshot) in s342h/g
G="/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
cd /d/GitHub/automon-scratch/s342h/g || exit 1
T=$1; O=D:/GitHub/automon-scratch/s342h/out_s339u4r_fix
for p in split live; do
  "$G" --path . --resolution 1920x1061 -s res://tools/card3d_test/s339u4r_$p.gd -- $O ${T}_$p $p > ../s339u4r_fix_${T}_$p.log 2>&1
done
"$G" --path . --resolution 1920x1061 -s res://tools/card3d_test/s339u4r_twitch.gd -- $O ${T}_tw click noshot > ../s339u4r_fix_${T}_twitch.log 2>&1
cd ..
grep -h "S339U4R_BASE\|S339U4R_SPLIT\|S339U4R_IDLE\|S339U4R_LIVE\|S339U4R_FILLN" s339u4r_fix_${T}_split.log s339u4r_fix_${T}_live.log
grep -h "S339U4R_TAP\|S339U4R_DT [DE]_" s339u4r_fix_${T}_twitch.log | awk '$1=="S339U4R_TAP"{print; next} {if ($4+0 > 30) print}'
grep -h "SCRIPT ERROR\|Parse Error" s339u4r_fix_${T}_*.log | head -5
