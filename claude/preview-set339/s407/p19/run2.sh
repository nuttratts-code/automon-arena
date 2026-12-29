#!/usr/bin/env bash
# run2.sh <script> <out> <lang> <WxH> <case list> [<case list> …]  — every list its own Godot, all at once
S=$1; O=$2; L=$3; W=$4; shift 4; n=0
cd /d/GitHub/automon-scratch/s339zzf || exit 1
for c in "$@"; do n=$((n+1)); t="p_$(basename $O)_$n"; rm -f logs/$t.log; LIMIT=${LIMIT:-100} bash run.sh D:/GitHub/automon-scratch/s407/$S D:/GitHub/automon-scratch/s339zzf/g $L $W $t D:/GitHub/automon-scratch/s407/$O $c > logs/$t.out 2>&1 & done; wait
for i in $(seq 1 $n); do t="p_$(basename $O)_$i"; cat logs/$t.out | cut -c1-220; grep -nE "SCRIPT ERROR|^ERROR|WARNING|Parse" logs/$t.log | grep -v "leaked\|RID" | head -8 | cut -c1-240; done
