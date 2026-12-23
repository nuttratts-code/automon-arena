# set 339zzg: message words, stronger red line, silver border on the drag script's findings
from lib import *
s=rd('scripts/ui/tip_plate.gd')
s=sub(s,'Color(1.0, 0.62, 0.58)','Color(1.7, 0.55, 0.5)')
wr('scripts/ui/tip_plate.gd',s)
s=rd('scripts/ui/prep.gd')
s=sub(s,'    var said: Array = list.map(func(x: Variant) -> String: return TH.food(str(x)))','    var up := "ร้านขึ้นเป็นระดับ "\n    var said: Array = list.map(func(x: Variant) -> String: return TH.ui_text("g_shop_up", {"n": str(x).trim_prefix(up).get_slice(" ", 0)}) if str(x).begins_with(up) else TH.food(str(x)))')
wr('scripts/ui/prep.gd',s)
texts({'g_shop_up':('ร้านขึ้นเป็น Lv {n}','Shop is now Lv {n}')})
s=io.open('D:/GitHub/automon-scratch/s339zzf/patch/mkshot.py',encoding='utf-8').read()
s=s.replace('\te.position = w\n\te.global_position = w\n\treturn e','\te.position = root.get_final_transform() * w\n\te.global_position = e.position\n\treturn e')
io.open('D:/GitHub/automon-scratch/s339zzf/patch/mkshot.py','w',encoding='utf-8').write(s)
print('p4 ok')
