# zzd.sh <out dir> <ms,..> <case[:pick] ...> : stills of 411zzd, all at once (give at most 4)
cd /d/GitHub/automon-scratch/s411fx
O=$1; M=$2; shift 2
mkdir -p $O
for a in "$@"; do c=${a%%:*}; p=""; d=$O; case $a in *:*) p=${a##*:}; d=$O/p$p; mkdir -p $d;; esac
t=zzd_$(echo $O | tr / _)_$c$p; rm -f logs/$t.log; LIMIT=100 bash run_p.sh res://out/chk411zzd.gd 1366x768 $t D:/GitHub/automon-scratch/s411fx/$d $c "$M" $p > $O/$c$p.txt 2>&1 & done; wait
for a in "$@"; do c=${a%%:*}; p=""; case $a in *:*) p=${a##*:};; esac; echo "== $c$p"; tail -n 5 $O/$c$p.txt | cut -c1-200; done
