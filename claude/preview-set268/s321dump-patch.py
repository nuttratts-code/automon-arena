# set 321 note 310: harness dump of every visible Control rect at the 8_prepH shot (env S321DUMP=1). Sample only.
import sys, os, shutil
g = sys.argv[1]
p = os.path.join(g, 'tests', 's239_prep.gd')
s = open(p, encoding='utf-8').read()
old = '\t\tawait _shot(out, "8_prepH_hybrid")\n'
assert s.count(old) == 1, 'shot line'
new = ('\t\tif OS.get_environment("S321DUMP") == "1":\n'
       '\t\t\t_dump321(root)\n') + old
s = s.replace(old, new)
s += '''

func _dump321(n: Node, depth: int = 0) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is Control:
		var c := n as Control
		var r := c.get_global_rect()
		var ct := c.get_global_transform_with_canvas()
		var p0 := ct * Vector2.ZERO
		var p1 := ct * c.size
		if r.size.x > 0 and r.size.y > 0:
			var tx := ""
			if c is Label: tx = (c as Label).text.replace("\\n", " ")
			elif c is Button: tx = (c as Button).text
			print("D321 %s%s [%s] ui=(%.1f,%.1f %.1fx%.1f) px=(%.0f,%.0f)-(%.0f,%.0f) %s" % ["  ".repeat(depth), c.name, c.get_class(), r.position.x, r.position.y, r.size.x, r.size.y, p0.x, p0.y, p1.x, p1.y, tx])
	for ch in n.get_children():
		_dump321(ch, depth + 1)
'''
s = s.replace('    ', '\t') if False else s
shutil.copy(p, p + '.s321dump')
open(p, 'w', encoding='utf-8').write(s)
print('ok')
