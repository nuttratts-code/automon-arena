# set 415y-3: y3_all.sh <game folder> <games at once> <list files under s415w/lists...>: every line = "<tag> <script> <args>"; one result per game in s415y3/all.txt
D=D:/GitHub/automon-arena/claude/preview-set415; G=$1; N=$2; shift; shift
cd D:/GitHub/automon-scratch/s415w/lists || exit 1
cat "$@" | sort -u -k1,1 | MAX=400 xargs -P $N -L 1 bash $D/y3/y3_run.sh $G > D:/GitHub/automon-scratch/s415y3/all.txt 2>&1
grep -c ^DONE D:/GitHub/automon-scratch/s415y3/all.txt
