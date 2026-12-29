# set 411l: look 7 = the one that plays (F5), its picture inside the sample, the red tip between the back bird's legs
import io
B='D:/GitHub/automon-scratch/s411fx/g/scripts/ui/'
def sub(f,a,b):
    s=io.open(B+f,encoding='utf-8',newline='').read()
    assert s.count(a)==1,(f,a[:40],s.count(a))
    io.open(B+f,'w',encoding='utf-8',newline='').write(s.replace(a,b))
sub('afx_look3.gd','static var look := 0','static var look := 7 # 411l: 7 = the fire that plays, 0 = 411g')
sub('afx_look5.gd','static func mats(fx: Node3D) -> void:\n','''static func mats(fx: Node3D) -> void:
	if tex == null: # 411l: one place for the demo, perf411.gd and the shots
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://art/fx411/wisp.png"))
		im.convert(Image.FORMAT_L8)
		im.generate_mipmaps()
		tex = ImageTexture.create_from_image(im)
''')
sub('afx_look7.gd','* lerpf(1.0, 0.60, rest) * (1.0 - 0.7 * out) * r.randf_range(0.78, 1.18)','* lerpf(1.0, 0.60 - 0.18 * (1.0 - smoothstep(0.1, 0.6, absf(a[0]))), rest) * (1.0 - 0.7 * out) * r.randf_range(0.78, 1.18) # 411l: what is left stays below the feet of the creature behind')
