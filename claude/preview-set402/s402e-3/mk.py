# set 402e spot 3: dim colours + shot script made from s402d_shot.gd.txt : python mk.py <s402d_shot.gd.txt> <out .gd>
import sys
def lin(v): return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
def lum(c): return sum(a*lin(b) for a,b in zip((.2126,.7152,.0722),c))
BG=lum([v/255 for v in (28,40,49)])
def cr(c): return (lum(c)+.05)/(BG+.05)
def dim(c,t):   # same hue, darker, until contrast t on the plate
    k=1.0
    while cr([v*k for v in c])>t: k-=.005
    return [round(v*k,4) for v in c],round(k,2)
C={'next':(.93,.88,.76),'mute':(.6039,.6627,.702),'r-unc':(.498,.8196,.549),'r-epic':(.7882,.6353,.949),'r-legend':(.9412,.7843,.3765)}
import re
g=open(r'D:/GitHub/automon-scratch/s342h/g/data/ui_shop/shop_theme.tres',encoding='utf8').read()
C['r-rare']=tuple(float(x) for x in re.search(r'OddsRare/colors/font_color = Color\(([^)]*)\)',g)[1].split(',')[:3])
N={}
for n,c in C.items():
    d,k=dim(c,5.5 if n=='next' else 4.5); N[n]=d; print(n,'now %.1f'%cr(c),'-> %.1f'%cr(d),'k',k,[round(v*255) for v in d])
s=open(sys.argv[1],encoding='utf8').read()
def rep(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a); s=s.replace(a,b)
rep('			if v == "a1" or (v == "a2" and f == "card_frame_mute.png"):','			if FileAccess.file_exists(out + "/../frames/" + f): # spot 1 pick A1 is the base of every row')
rep('		for sv in root.find_children("*", "SubViewport"','		_dim(v)\n		for sv in root.find_children("*", "SubViewport"')
rep('func _initialize() -> void:','''const DIM := {%s}
func _dim(v: String) -> void: # spot 3: a1 = next round + 0 %%, a2 = 0 %% only; same place, size and hue, darker
	var ng: Label = pr.find_child("NextGold", true, false)
	if v == "a1": ng.add_theme_color_override("font_color", DIM["next"])
	else: ng.remove_theme_color_override("font_color")
	for it in pr.odds_row.get_children():
		if not it.name.begins_with("Odds_"): continue
		var l := it.get_node("Pct") as Label
		var on: bool = v != "now" and l.text == "0%%"
		if on: l.add_theme_color_override("font_color", DIM[str(it.name).trim_prefix("Odds_")])
		else: l.remove_theme_color_override("font_color")
		(it.get_node("Gem") as TextureRect).self_modulate = Color(0.5, 0.5, 0.5) if on else Color.WHITE
func _initialize() -> void:''' % ', '.join('"%s": Color(%s, %s, %s)'%(n,*d) for n,d in N.items()))
rep('		P["gold"] = 2.0\n','		P["round"] = 1.0\n')
s=s.replace('"-red"','"-r1"').replace('user://s402d','user://s402e')
s=s.replace('# set 402d (from s339zh_shot)','# set 402e spot 3 (from s402d_shot; spot 1 A1 footers in every row, last 3 shots = round 1). 402d (from s339zh_shot)')
open(sys.argv[2],'w',encoding='utf8',newline='\n').write(s)
