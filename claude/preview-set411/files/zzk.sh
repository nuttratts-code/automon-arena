# zzk.sh <out folder> <ms,..> <case> ... : stills of the sample g, at most 4 at once
O=$1; M=$2; shift 2; mkdir -p $O
for c in "$@"; do rm -f /d/GitHub/automon-scratch/s411fx/logs/zzk_$c.log; LIMIT=100 bash /d/GitHub/automon-scratch/s411fx/run_p.sh res://out/chk411zzk.gd 1366x768 zzk_$c $O $c "$M" > $O/$c.txt 2>&1 & done; wait
for c in "$@"; do echo "== $c"; tail -n 6 $O/$c.txt | cut -c1-220; done
