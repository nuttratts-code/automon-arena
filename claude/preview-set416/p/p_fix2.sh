# set 416e: p_fix2.sh [old]: copies with every random phase fixed (as p_fix.sh): s416/fo = the game before 416e (only with "old"), s416/fn = the sample now
S=/d/GitHub/automon-scratch/s416
do1() { # <copy> <scripts>
  [ -d $S/$1 ] || cp -r $S/ge $S/$1
  rm -r $S/$1/scripts && cp -r $2 $S/$1/scripts
  sed -i -E 's/get_instance_id\(\) % ([0-9]+)/7 % \1/g' $S/$1/scripts/ui/card3d/*.gd $S/$1/scripts/ui/*.gd
  sed -i 's/^var _rng := RandomNumberGenerator.new()/var _rng := (func() -> RandomNumberGenerator:\n\tvar r := RandomNumberGenerator.new()\n\tr.seed = 5\n\treturn r).call() as RandomNumberGenerator/' $S/$1/scripts/ui/round_box.gd
}
[ "$1" = old ] && do1 fo /d/GitHub/automon-scratch/s339zzf/bak-416e-scripts &
do1 fn /d/GitHub/automon-scratch/s339zzf/g/scripts &
wait
