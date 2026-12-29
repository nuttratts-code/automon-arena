# set 339zzg: keep the value icons alive (a texture held only by a local variable is freed before the frame is drawn = grey box)
from lib import *
s=rd('scripts/ui/battle_team.gd')
s=sub(s,'        var it: Texture2D = load("res://data/ui_icons/px12s_%s.png" % String(V_ICON.get(kd, kd)))','        if not _vtex.has(kd):\n            _vtex[kd] = load("res://data/ui_icons/px12s_%s.png" % String(V_ICON.get(kd, kd)))\n        var it: Texture2D = _vtex[kd]')
s=sub(s,'const V_ICON := {','static var _vtex := {} # kept: a texture only a local variable holds is freed before the frame is drawn\nconst V_ICON := {')
wr('scripts/ui/battle_team.gd',s)
print('p6 ok')
