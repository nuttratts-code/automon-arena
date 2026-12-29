# 411zze: the picked hurts (A7 + B6) go in, old + losing looks out. Reads bak-411zzd (= the sample with every look), writes g.
S='D:/GitHub/automon-scratch/s411fx/'; G=S+'g/scripts/ui/'
open(G+'afx_tick.gd','w',encoding='utf-8',newline='').write(open(S+'afx_tick.src.gd',encoding='utf-8').read())
s=open(S+'bak-411zzd/attack_fx.gd',encoding='utf-8',newline='').read(); nl='\r\n' if '\r\n' in s else '\n'
def one(s,a,b):
    assert s.count(a)==1,(s.count(a),a); return s.replace(a,b)
s=one(s,'static var _bodies := {} # texture path',"static var _shapes := {} # texture path -> frame 1 itself (411zze)"+nl+'static var _bodies := {} # texture path')
s=one(s,'_bodies[key] = im.get_region(Rect2i(0, 0, fw, im.get_height())).get_used_rect()','_shapes[key] = im.get_region(Rect2i(0, 0, fw, im.get_height()))'+nl+'\t\t_bodies[key] = (_shapes[key] as Image).get_used_rect()')
a='func hit(group: String, from_id: Variant, to_id: Variant, lv: int'
s=one(s,a,'''# 411zze: share of the way from the middle of the box to its edge (way = half the box) where the picture ends
static func rim(s: Sprite3D, way: Vector2) -> float:
	var b := body(s)
	var im: Image = _shapes[s.texture.resource_path]
	for i in range(20, 5, -1):
		var p := (b.get_center() + way * (i / 20.0)) / s.pixel_size
		var x := int(im.get_width() / 2.0 + (-p.x if s.flip_h else p.x))
		var y := int(im.get_height() / 2.0 - p.y)
		if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height() and im.get_pixel(x, y).a > 0.5: return i / 20.0
	return 0.3

'''.replace('\n',nl)+a)
open(G+'attack_fx.gd','w',encoding='utf-8',newline='').write(s); print('ok')
