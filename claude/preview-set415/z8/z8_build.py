# set 415z-8: a fallen one keeps its shadow (A1) · in the lean only the creature + its shadow move (B1). python -I z8_build.py <game folder>
# On top of z7_build.py (boss life bars); refuses to run a second time.
import sys
G = sys.argv[1] + '/scripts/ui/'
def patch(name, pairs):
    p = G + name
    s = open(p, encoding='utf-8', newline='').read()
    crlf = '\r\n' in s
    s = s.replace('\r\n', '\n')
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:70])
        s = s.replace(a, b)
    open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', '\r\n') if crlf else s)
    print(name, len(pairs))

patch('stage3d.gd', [
('	v["shadow"].visible = not down and shown == group\n', '	v["shadow"].visible = shown == group # 415z-8 (owner A1): a fallen one keeps its shadow to the end of the fight\n'),
('func unit(group: String, id: Variant) -> Variant:\n', '''# 415z-8 (owner B1): where a creature belongs. A lean (attack_fx.gd _place, lunge) moves its picture and its shadow only; numbers, chips, lights and
# slashes stay here. Straight above / under its place = it comes up out of the ground (summon_fx.gd): they come up with it
static func stand_at(v: Dictionary) -> Vector3:
	var p: Vector3 = (v["spr"] as Sprite3D).position
	var h: Vector3 = v["home"]
	return p if is_equal_approx(p.x, h.x) and is_equal_approx(p.z, h.z) else h

func unit(group: String, id: Variant) -> Variant:
'''),
])
patch('afx_buf.gd', [
('''static func stands(v: Dictionary) -> Vector3: # where the creature is right now (it may be running)
	return (v["spr"] as Sprite3D).position
''', '''static func stands(v: Dictionary) -> Vector3: # 415z-8 (owner B1): its place, not where it leans to
	return ST3D.stand_at(v)
'''),
('static func stands(v', 'const ST3D := preload("res://scripts/ui/stage3d.gd")\nstatic func stands(v'),
])
patch('battle_team.gd', [
('''	var r: Variant = null
	for c in [u.position, u.end]:
''', '''	var xf := s.global_transform
	xf.origin = s.get_parent_node_3d().global_transform * (stage.get_script().stand_at(_grp(uid)) as Vector3)   # 415z-8 (owner B1): marks stay in a lean
	var r: Variant = null
	for c in [u.position, u.end]:
'''),
('cam.unproject_position(s.global_transform * l)', 'cam.unproject_position(xf * l)'),
])
patch('afx_hit.gd', [
('# where it stands now: it may lean forward for its own attack', '# 415z-8 (owner B1): its place, a lean does not move the slash'),
])
s = open(G + 'afx_fall.gd', encoding='utf-8', newline='').read().replace('\r\n', '\n')
s += '' if s.endswith('\n') else '\n'
a = s.index('# 415u (owner): a fall shakes the shadow too.')
b = s.index('static func add(fx: Node3D')
open(G + 'afx_fall.gd', 'w', encoding='utf-8', newline='').write(s[:a] + s[b:])
patch('afx_fall.gd', [
('{"shade": _shade(fx, v), "g"', '{"g"'),
('''		if v != null and is_instance_valid(v["spr"]): (v["spr"] as Sprite3D).offset = fx._rest(v["spr"])
''', '''		if v != null and is_instance_valid(v["spr"]):
			(v["spr"] as Sprite3D).offset = fx._rest(v["spr"])
			fx.stage._follow(v)
'''),
('''	if f.get("shade") != null and is_instance_valid(f["shade"]): f["shade"].queue_free()
	f["shade"] = null
''', ''),
('''		if f.get("shade") != null and is_instance_valid(f["shade"]):
			if not f.has("sh0"): f["sh0"] = [f["shade"].position, float(f["shade"].material_override.get_shader_parameter("strength"))]
			f["shade"].position = (f["sh0"][0] as Vector3) + Vector3.RIGHT * (s.offset - fx._rest(s)).x * s.pixel_size
			f["shade"].material_override.set_shader_parameter("strength", float(f["sh0"][1]) * (1.0 - smoothstep(TO, LAST, h)))
''', '''		fx.stage._follow(v) # 415z-8 (owner A1): its own shadow shakes with it and stays (415u: a copy that faded out)
'''),
])
