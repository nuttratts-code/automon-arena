#!/bin/sh
# usage: tw3.sh <tag> — 3 twitch runs (real time, noshot) on s342h/g 1920x1061, prints tap-frame window 08-17
G="/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
T=$1
cd /d/GitHub/automon-scratch/s342h/g || exit 1
O=D:/GitHub/automon-scratch/s342h/out_s339u4r5c
mkdir -p ../out_s339u4r5c
for k in 1 2 3; do
  L=../s339u4r5c_${T}${k}_twitch.log
  "$G" --path . --resolution 1920x1061 -s res://tools/card3d_test/s339u4r_twitch.gd -- $O ${T}_tw$k click noshot > $L 2>&1
  echo "== $T run $k"; grep -E "SCRIPT ERROR|Parse Error" $L | head -3
  grep S339U4R_TAP $L | sed 's/.*TAP //'
  for s in D_shop E_board; do printf "%s " $s; grep "S339U4R_DT $s" $L | awk '$3>=5 && $3<=17 {printf "%s:%.0f ", $3, $4}'; echo; done
done
