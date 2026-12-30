# set 416f: p_hasht.sh <file no>: the battles of one file counted beside the running game (new game), against old-<n>.all of p_hash.sh (run that first)
G=/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
O=D:/GitHub/automon-scratch/s416/hash
for f in 0 167 334; do
  mkdir -p D:/GitHub/automon-scratch/s416/appdata-hasht$f
  APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-hasht$f" "$G" --headless --path D:/GitHub/automon-scratch/s339zzf/g -s D:/GitHub/automon-scratch/main/claude/preview-set416/p/p_hasht.gd -- $1 $f 167 $O/thr-$1-$f.txt 2>&1 | grep -E "ERROR|INFO screen" | head -5 &
done; wait
cat $O/thr-$1-*.txt > $O/thr-$1.all
echo "file $1 in a thread: $(wc -l < $O/thr-$1.all) battles, $(diff $O/old-$1.all $O/thr-$1.all | grep -c '^>') differ"
