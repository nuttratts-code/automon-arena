#!/bin/sh
# usage: e2_meas.sh <tag> → meas.sh (split/live/twitch) + 2 more twitch runs + render_split + tapframe, 1920x1061 real time, s342h/g
G="/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
T=$1
sh /d/GitHub/automon-scratch/main/claude/preview-set339/s339u-detail/r4/r4r/s339u4r_fix_meas.sh $T > /d/GitHub/automon-scratch/s342h/s339u4r_e2_${T}_meas.txt 2>&1
cd /d/GitHub/automon-scratch/s342h/g || exit 1
O=D:/GitHub/automon-scratch/s342h/out_s339u4r_e2
for k in 2 3; do
  "$G" --path . --resolution 1920x1061 -s res://tools/card3d_test/s339u4r_twitch.gd -- $O ${T}_tw$k click noshot > ../s339u4r_fix_${T}${k}_twitch.log 2>&1
done
"$G" --path . --resolution 1920x1061 -s res://tools/card3d_test/s339u4r_render_split.gd -- $O ${T}_rs rsplit > ../s339u4r_fix_${T}_rsplit.log 2>&1
"$G" --path . --resolution 1920x1061 -s res://tools/card3d_test/s339u4r_tapframe.gd -- $O ${T}_tf tapframe > ../s339u4r_fix_${T}_tapframe.log 2>&1
echo DONE $T
