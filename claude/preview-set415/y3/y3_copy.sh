# set 415y-3: the copy s415y2/g = the main sample as it is backed up or now + this build. y3_copy.sh <folder with the five scripts + ui_th/ui_en, or "main">
M=D:/GitHub/automon-scratch/s339zzf/g; C=D:/GitHub/automon-scratch/s415y2/g
for f in battle_team battle_view detail_panel stage3d attack_fx; do cp $M/scripts/ui/$f.gd $C/scripts/ui/$f.gd; done
cp $M/data/ui_th.json $M/data/ui_en.json $C/data/
python -I D:/GitHub/automon-arena/claude/preview-set415/y3/y3_build.py $C
