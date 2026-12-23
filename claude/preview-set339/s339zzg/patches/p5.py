# set 339zzg steps 6 + 7: battle panel values with the shop panel's icons; floor labels + the panel's own words in both languages
from lib import *
s=rd('scripts/ui/battle_team.gd')
s=sub(s,'        var ww := _w5num(ci, Vector2(gx, gy), String(L4_VAL.get(kd, kd)), 8, dim, false)\n','''        var it: Texture2D = load("res://data/ui_icons/px12s_%s.png" % String(V_ICON.get(kd, kd))) # 339zzg (audit #13): same icons as the shop panel
        var vk := maxf(ci.get_viewport().get_final_transform().get_scale().x, 0.01)
        var ww := maxf(1.0, roundf(11.8 * vk / 13.0)) * 13.0 / vk # whole screen pixels per icon pixel
        ci.draw_texture_rect(it, Rect2((Vector2(gx, gy - 3.5 - ww / 2.0) * vk).round() / vk, Vector2(ww, ww)), false, Color(1, 1, 1, 1.0 if bool(q[2]) else 0.35))
''')
s=sub(s,'const L4_NUM := {','const V_ICON := {"armhit": "armor"} # value key -> icon name of the shop panel\nconst L4_NUM := {')
s=sub(s,'Vector2(L, y + 47.0), "ตีทุก", 8','Vector2(L, y + 47.0), TH.ui_text("g_b_every"), 8')
s=sub(s,'"%.1f วิ" % cdv, 9, INK)','TH.ui_text("t_sec", {"t": "%.1f" % cdv}), 9, INK)')
s=sub(s,'    var rt := "อีก %.1f" % rem\n'.replace('    var','        var'),'        var rt := TH.ui_text("g_b_left", {"t": "%.1f" % rem})\n')
s=sub(s,'"ไม่มีสถานะ", 8, Color(MUTE, 0.4)','TH.ui_text("g_b_none"), 8, Color(MUTE, 0.4)')
wr('scripts/ui/battle_team.gd',s)
s=rd('scripts/ui/prep.gd')
s=sub(s,'    for l in col_labels: # labels draw above the cells\n        if l.get_parent() == board_grid:','    for i in 3: # 339zzg: the floor words follow the language\n        (col_labels[i] as Label).text = TH.ui_text(["col_back", "col_mid", "g_col_front"][i])\n    for l in col_labels: # labels draw above the cells\n        if l.get_parent() == board_grid:')
wr('scripts/ui/prep.gd',s)
texts({'g_b_every':('ตีทุก','Every'),'g_b_left':('อีก {t}','{t} left'),'g_b_none':('ไม่มีสถานะ','No effects'),'g_col_front':('หน้า →','Front →')})
print('p5 ok')
