# zn.sh <look> <ms,..> <case ..> : stills of one look, several cases at once (at most 4)
cd /d/GitHub/automon-scratch/s411fx
K=$1; M=$2; shift 2
for c in "$@"; do mkdir -p zm/$K; LIMIT=55 bash run.sh res://out/chk411zm.gd 1366x768 zn_${K}_$c D:/GitHub/automon-scratch/s411fx/zm/$K $c "$M" $K > zm/$K-$c.txt 2>&1 & done; wait
for c in "$@"; do echo "== $c"; cut -c1-200 zm/$K-$c.txt | tail -5; done
