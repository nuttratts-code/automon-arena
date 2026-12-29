# zzb.sh <out dir> <1|4 bolts of form 3> <ms,..> <case ...> : stills, at most 4 at once
cd /d/GitHub/automon-scratch/s411fx
O=$1; L=$2; M=$3; shift 3
mkdir -p $O
for c in "$@"; do LIMIT=70 bash run_p.sh res://out/chk411zzb.gd 1366x768 zzb_$(basename $O)_$c D:/GitHub/automon-scratch/s411fx/$O $c "$M" $L > $O/$c.txt 2>&1 & done; wait
for c in "$@"; do echo "== $O $c"; cut -c1-220 $O/$c.txt | tail -6; done
