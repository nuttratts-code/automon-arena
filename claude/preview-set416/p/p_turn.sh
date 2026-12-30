# set 416e: p_turn.sh <tag> "<part args>" ... : p_all.gd, each part on the old game (s416/ge = before 416e) and then on the new one (s416/nw = a copy of the sample's scripts now), one after the other, V-Sync on. Read: p_turn.sh read <min ms> <tag> ...
S=/d/GitHub/automon-scratch/s416; H=D:/GitHub/automon-arena/claude/preview-set416/p
T=$1; shift
if [ "$T" = read ]; then
  M=$1; shift
  for t in "$@"; do for d in $S/t-$t-*-o; do n=${d%-o}; echo "#### $(basename $n) (old, new)"; V=1 python $H/p_all.py $M $d/*.csv $n-n/*.csv | cut -c1-150; done; done; exit
fi
[ -d $S/nw ] || cp -r $S/ge $S/nw
rm -r $S/nw/scripts && cp -r /d/GitHub/automon-scratch/s339zzf/g/scripts $S/nw/scripts
for a in "$@"; do
  k=t-$T-${a// /}
  POS=120,60 LIM=${LIM:-170} GAME=D:/GitHub/automon-scratch/s416/ge bash $H/p_run.sh $k-o p_all.gd $a | grep -E "FAIL|ERROR|note|in front|DONE"
  POS=120,60 LIM=${LIM:-170} GAME=D:/GitHub/automon-scratch/s416/nw bash $H/p_run.sh $k-n p_all.gd $a | grep -E "FAIL|ERROR|note|in front|DONE"
done
