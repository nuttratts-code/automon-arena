# set 339zzg step 2b: button padding, run end fits, details sheet keeps its margins
from lib import *
s=rd('scripts/ui/pop_skin.gd')
s=sub(s,'            e.set_content_margin(s, old.get_content_margin(s))','            e.set_content_margin(s, maxf(old.get_content_margin(s), 12.0 if s % 2 == 0 else 6.0)) # not in the tree yet = Godot default box with no room')
wr('scripts/ui/pop_skin.gd',s)
s=rd('scripts/ui/run_end.gd')
s=sub(s,'    left.add_theme_constant_override("separation", 10)\n','    left.add_theme_constant_override("separation", 7)\n')
s=sub(s,'    title = TH.label("", 30, "ok", "display_b")','    title = TH.label("", 26, "ok", "display_b")')
s=sub(s,'UV.make(tc, int(u["level"]), 44, false)','UV.make(tc, int(u["level"]), 40, false)')
s=sub(s,'var details: ScrollContainer\n','var details: ScrollContainer\nvar details_plate: PanelContainer # the plate keeps its margins while the list scrolls\n')
a=s.index('\tdetails.anchor_left = 0.46\n'); b=s.index('\tdetails.horizontal_scroll_mode')
blk=s[a:b]; s=s[:a]+s[b:]
s=sub(s,'    _sheet(details)\n','')
s=sub(s,'    details.visible = false\n    add_child(details)\n','    details.visible = false\n    details_plate = PanelContainer.new()\n    details_plate.name = "DetailsPlate"\n'+blk.replace('details.','details_plate.')+'    details_plate.visible = false\n    _sheet(details_plate)\n    details_plate.add_child(details)\n    add_child(details_plate)\n')
s=sub(s,'    details.visible = on\n','    details.visible = on\n    details_plate.visible = on\n')
wr('scripts/ui/run_end.gd',s)
print('p2b ok')
