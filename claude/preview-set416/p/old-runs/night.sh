cd D:/GitHub/automon-arena/claude/preview-set416/p
export SC=p_tick.gd SECS=13
BOSS=4 bash p_ops.sh gboss; BOSS=14 bash p_ops.sh gboss2; FULL=1 bash p_ops.sh gfull; DBG=1 bash p_ops.sh gdbg
SC=p_ops.gd FULL= bash p_ops.sh gops 2
unset SC SECS
for p in "start 1" "end" "pages" "late 0" "late 1" "mid 0" "mid 1"; do bash p_turn.sh gz "$p"; done
echo ALLDONE
