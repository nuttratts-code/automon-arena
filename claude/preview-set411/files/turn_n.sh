cd /d/GitHub/automon-scratch/s411fx; rm -f logs/tn.log
LIMIT=100 bash run.sh res://out/turn411n.gd 1366x768 tn D:/GitHub/automon-scratch/s411fx/n1 3 near 0 fire $1 | grep 'frame\|ERROR\|RUN' | cut -c8-200; grep -A3 'SCRIPT ERROR' logs/tn.log | head -8
