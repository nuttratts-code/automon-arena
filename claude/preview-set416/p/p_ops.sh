# set 416g: p_ops.sh <tag> [rounds] : p_ops.gd on the old game (s416/ge) and the new one (s416/nw = the sample's scripts now) in turns, nothing else running
S=/d/GitHub/automon-scratch/s416; H=D:/GitHub/automon-arena/claude/preview-set416/p
[ -d $S/nw ] || cp -r $S/ge $S/nw
rm -r $S/nw/scripts && cp -r /d/GitHub/automon-scratch/s339zzf/g/scripts $S/nw/scripts
for i in $(seq ${2:-1}); do for w in ${SIDE:-ge nw}; do POS=120,60 LIM=60 GAME=D:/GitHub/automon-scratch/s416/$w bash $H/p_run.sh $1-$w-$i ${SC:-p_ops.gd} | grep -v "^exit\|before the scene"; done; done
