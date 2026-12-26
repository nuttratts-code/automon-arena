# set 411r (on bak-411q): fire form 3 only. 1 = sparks never bigger than a creature's own pixels · 2 = side flames / strands that would lie over a neighbour go behind the creatures.
G = 'D:/GitHub/automon-scratch/s411fx/g/scripts/ui/'
def rd(p): return open(G + p, encoding='utf-8', newline='').read()
def wr(p, s): open(G + p, 'w', encoding='utf-8', newline='').write(s)
def sub(s, a, b):
    assert s.count(a) == 1, (s.count(a), a[:90])
    return s.replace(a, b)

s = rd('afx_fire.gd')
s = sub(s, '\tvar px: float = f["px"]\n', '\tvar px: float = f["px"] if lv < 3 else minf(f["px"], 0.05) # 411r: a boss without a picture is a 16x16 block (0.1875); creatures are 0.029-0.048\n')
wr('afx_fire.gd', s)

s = rd('afx_look8.gd')
s = sub(s, '\tmark(fx, f, h)\n\t_part(fx, f, "fire"', '\tmark(fx, f, h)\n\tif not f.has("near"): f["near"] = _near(fx, f, foot)\n\t_part(fx, f, "fire"')
s = sub(s, 'static func _fire(fx: Node3D, f: Dictionary, foot: Vector3, hw: float) -> Array:\n', '''# 411r: the bodies beside the target (same lane, standing, not the attacker) as [left, right] in world x at the depth of the fire, worked out once at the hit
static func _near(fx: Node3D, f: Dictionary, foot: Vector3) -> Array:
	var out := []
	var g: Dictionary = fx.stage.groups.get(f["g"], {})
	var home: Vector3 = g[f["to"]]["home"]
	var x0: float = fx.stage.on_screen(foot).x
	var one: float = fx.stage.on_screen(foot + Vector3.RIGHT).x - x0
	for id in g:
		var u: Dictionary = g[id]
		if id == f["to"] or id == f["from"] or u.get("down") == true or absf(u["home"].z - home.z) > 0.8: continue
		var b: Rect2 = fx.body(u["spr"])
		var at: Vector3 = u["home"] + Vector3.RIGHT * b.position.x
		out.append([foot.x + (fx.stage.on_screen(at).x - x0) / one, foot.x + (fx.stage.on_screen(at + Vector3.RIGHT * b.size.x).x - x0) / one])
	return out

# does this flame or strand ever lie over one of them? Same way of moving as the shader's vertex().
static func _over(c: Array, near: Array) -> bool:
	if near.is_empty(): return false
	var w: float = c[1].r
	var m: Color = c[3]
	var lo := 0.0
	var hi := 0.0
	if c[1].b < 0.5: # a flame leans by m.r of its height
		lo = minf(0.0, m.r * c[1].g) - w * 0.5
		hi = maxf(0.0, m.r * c[1].g) + w * 0.5
	else: # a strand slides along (m.r, m.g), sways and gets thinner
		for i in 9:
			var q := i / 8.0
			var x := m.r * m.b * pow(q, 0.82) + m.g * m.a * (sin(c[1].a * 6.2832 + q * 4.5) - sin(c[1].a * 6.2832)) * q
			var half := w * 0.5 * lerpf(0.62, 1.0, smoothstep(0.0, 0.25, q)) * lerpf(1.0, 0.45, smoothstep(0.30, 1.0, q))
			lo = minf(lo, x - half)
			hi = maxf(hi, x + half)
	for n in near:
		if c[0].x + hi > n[0] and c[0].x + lo < n[1]: return true
	return false

static func _fire(fx: Node3D, f: Dictionary, foot: Vector3, hw: float) -> Array:
''')
s = sub(s, '\tvar back := []\n\tvar front := []\n\t# smoke, behind', '\tvar back := []\n\tvar front := []\n\tvar near: Array = f.get("near", [])\n\t# smoke, behind')
s = sub(s, '0.14 if on else 0.10, a[3], a[5], 1.0, 1.0, 0.0, 0.0)\n\tfor i in 16:\n\t\tvar side :=', '''0.14 if on else 0.10, a[3], a[5], 1.0, 1.0, 0.0, 0.0)
		if _over(front[-1], near):
			if on: front.pop_back() # it already burns behind them
			else: back.append(front.pop_back())
	for i in 16:
		var side :=''')
s = sub(s, 'born, r.randf_range(0.18, 0.28), 0.05, 0.98, 0.95, 0.72)\n\tif mid:', 'born, r.randf_range(0.18, 0.28), 0.05, 0.98, 0.95, 0.72)\n\t\tif _over(front[-1], near): back.append(front.pop_back())\n\tif mid:')
wr('afx_look8.gd', s)
