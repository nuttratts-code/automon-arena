#!/usr/bin/env bash
# runx.sh <script> <lang> <WxH> "<out> <args…>" …  — like run2.sh, free arguments, all at once
S=$1; L=$2; W=$3; shift 3; cd /d/GitHub/automon-scratch/s339zzf || exit 1; n=0
for c in "$@"; do n=$((n+1)); set -- $c; o=$1; shift; t="x_${o}"; rm -f logs/$t.log; LIMIT=${LIMIT:-100} bash run.sh D:/GitHub/automon-scratch/s407/$S D:/GitHub/automon-scratch/s339zzf/g $L $W $t D:/GitHub/automon-scratch/s407/$o "$@" > logs/$t.out 2>&1 & T="$T $t"; done; wait
for t in $T; do echo "== $t"; grep -v "^DONE" logs/$t.out | cut -c1-230; grep -nE "SCRIPT ERROR|^ERROR|WARNING|Parse" logs/$t.log | grep -v "leaked\|RID" | sort -t: -k2 -u | head -8 | cut -c1-240; done
