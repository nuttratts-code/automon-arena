# zzc.sh <out dir> <ms,..> <case ...> : stills of 411zzc, at most 4 at once
cd /d/GitHub/automon-scratch/s411fx
O=$1; M=$2; shift 2
mkdir -p $O
for c in "$@"; do rm -f logs/zzc_$(basename $O)_$c.log; LIMIT=100 bash run_p.sh res://out/chk411zzc.gd 1366x768 zzc_$(basename $O)_$c D:/GitHub/automon-scratch/s411fx/$O $c "$M" > $O/$c.txt 2>&1 & done; wait
for c in "$@"; do echo "== $O $c"; tail -n 6 $O/$c.txt | cut -c1-240; done
