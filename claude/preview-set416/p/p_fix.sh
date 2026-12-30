# set 416b: two copies for comparing pages with moving cards: gb = the old game, gn = the new one, in both every random phase starts at the same place
S=/d/GitHub/automon-scratch/s416
[ -d $S/gn ] || cp -r $S/gb $S/gn
rm -r $S/gn/scripts $S/gb/scripts
cp -r /d/GitHub/automon-scratch/s339zzf/g/scripts $S/gn/scripts
cp -r /d/GitHub/automon-scratch/s339zzf/bak-416-scripts $S/gb/scripts
for g in gn gb; do
  sed -i -E 's/get_instance_id\(\) % ([0-9]+)/7 % \1/g' $S/$g/scripts/ui/card3d/*.gd $S/$g/scripts/ui/*.gd
  sed -i 's/^\(\t*\)_rebuild_never$//; s/^var _rng := RandomNumberGenerator.new()/var _rng := (func() -> RandomNumberGenerator:\n\tvar r := RandomNumberGenerator.new()\n\tr.seed = 5\n\treturn r).call() as RandomNumberGenerator/' $S/$g/scripts/ui/round_box.gd
done
