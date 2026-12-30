# set 416f: p_hash2.sh <new|thr> <file no 00 to 05>...: only the new game's side (new = p_hash.gd, thr = p_hasht.gd, beside the running game), 10 processes at once,
# against old-<n>.all of the old game (made by p_hash.sh, valid as long as scripts/battle.gd of the old game is the same file)
export G=/d/GitHub/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe O=D:/GitHub/automon-scratch/s416/hash K=$1 H=D:/GitHub/automon-scratch/main/claude/preview-set416/p; shift
export F=p_hash.gd; [ $K = thr ] && F=p_hasht.gd
for n in "$@"; do for f in 0 100 200 300 400; do echo "$n $f"; done; done | xargs -P 10 -L 1 bash -c 'mkdir -p D:/GitHub/automon-scratch/s416/appdata-h$1-$2; APPDATA="D:\\GitHub\\automon-scratch\\s416\\appdata-h$1-$2" timeout 300 "$G" --headless --path D:/GitHub/automon-scratch/s339zzf/g -s $H/$F -- $1 $2 100 $O/$K-$1-$2.txt 2>&1 | grep -E "ERROR|INFO screen" | head -3' x
for n in "$@"; do
  for f in 0 100 200 300 400; do cat $O/$K-$n-$f.txt; done > $O/$K-$n.all
  echo "file $n $K: $(wc -l < $O/$K-$n.all) battles of $(wc -l < $O/old-$n.all), $(diff $O/old-$n.all $O/$K-$n.all | grep -c '^[<>]') lines differ"
done
