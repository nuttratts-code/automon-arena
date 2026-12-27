# zza.sh <out dir> <look 0 1 2> <violet night 0 1> <ms,..> <case ...> : stills, at most 4 at once
cd /d/GitHub/automon-scratch/s411fx
O=$1; L=$2; N=$3; M=$4; shift 4
mkdir -p $O
for c in "$@"; do LIMIT=55 bash run_p.sh res://out/chk411zza.gd 1366x768 zza_$(basename $O)_$c D:/GitHub/automon-scratch/s411fx/$O $c "$M" $L $N > $O/$c.txt 2>&1 & done; wait
for c in "$@"; do echo "== $O $c"; cut -c1-220 $O/$c.txt | tail -6; done
