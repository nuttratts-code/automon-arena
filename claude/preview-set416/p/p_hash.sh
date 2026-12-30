# set 416b: p_hash.sh <file no>: the battles of one file, old game (s416/gb) and new game (s339zzf/g), 3 parts each at once, then compared
G=/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
O=D:/GitHub/automon-scratch/s416/hash; mkdir -p $O
for f in 0 167 334; do
  "$G" --headless --path D:/GitHub/automon-scratch/s339zzf/g -s D:/GitHub/automon-arena/claude/preview-set416/p/p_hash.gd -- $1 $f 167 $O/new-$1-$f.txt 2>&1 | grep ERROR &
  "$G" --headless --path D:/GitHub/automon-scratch/s416/gb -s D:/GitHub/automon-arena/claude/preview-set416/p/p_hash.gd -- $1 $f 167 $O/old-$1-$f.txt 2>&1 | grep ERROR &
done; wait
cat $O/old-$1-*.txt > $O/old-$1.all; cat $O/new-$1-*.txt > $O/new-$1.all
echo "file $1: $(wc -l < $O/new-$1.all) battles, $(diff $O/old-$1.all $O/new-$1.all | grep -c '^>') differ"
