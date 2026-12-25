# shots.sh <out folder name> : fire, form 1 2 3 side by side + sheets a, b
cd /d/GitHub/automon-scratch/s411fx
for i in 1 2 3; do : > logs/fire$i.log; bash run.sh res://out/t411.gd 1366x768 fire$i D:/GitHub/automon-scratch/s411fx/$1/f$i $i near -200,-60,0,30,70,130,230,400,600,800 fire 2>&1 | grep -v 'sets\|from' & done; wait
K=D:/GitHub/automon-scratch/s411fx/$1; python lv.py $K $K/a.jpg -200,-60,0,30,70 & python lv.py $K $K/b.jpg 130,230,400,600,800; wait
