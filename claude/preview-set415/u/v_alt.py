# set 415u part 4: SAMPLES ONLY. Writes changed copies of four scripts to s415u/alt (the sample itself is not touched); v_shots.gd puts them in place in memory.
# env ALT = flags: J1 chip jumps at its place, J2 chip is born big over the head and goes to its place, M1 the body takes the colour, M2 = M1 + bigger light,
# N1 sign over the head as long as it lasts, N2 the creature is grey as long as it lasts. Any N: + a chip with its time, like stun
import os
from PIL import Image, ImageDraw
S = "D:/GitHub/automon-scratch/s339zzf/g/scripts/ui/"
O = "D:/GitHub/automon-scratch/s415u/alt/"
os.makedirs(O, exist_ok=True)
def edit(name, pairs):
    s = open(S + name, encoding="utf-8", newline="").read().replace("\r\n", "\n")
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:80])
        s = s.replace(a, b)
    open(O + name, "w", encoding="utf-8", newline="\n").write(s)
# the sign "no skills": a ring with a bar across = forbidden. White on nothing, like the other icons (128 px)
k = 4
im = Image.new("L", (128 * k, 128 * k), 0)
d = ImageDraw.Draw(im)
import math
R0, W = 42 * k, 13 * k
c = 64 * k
d.ellipse([c - R0, c - R0, c + R0, c + R0], outline=255, width=W)
q = (R0 - W / 2) * math.sqrt(0.5)
d.line([(c - q, c - q), (c + q, c + q)], fill=255, width=W)
a = im.resize((128, 128), Image.LANCZOS)
w = Image.new("RGBA", (128, 128), (255, 255, 255, 0)); w.putalpha(a); w.save(O + "n_nosk.png")

edit("battle_view.gd", [
    ("		\"buff\":\n			if str(e.get(\"what\")) == \"hpUp\":\n", "		\"buff\":\n			if str(e.get(\"what\")) == \"silence\" and units.has(int(e[\"to\"])):\n				units[int(e[\"to\"])][\"silL\"] = float(e[\"amount\"])\n				units[int(e[\"to\"])][\"silT\"] = float(e[\"t\"])\n			if str(e.get(\"what\")) == \"hpUp\":\n"),
])
edit("attack_fx.gd", [
    ("	BUF.draw(self)\n", "	BUF.draw(self)\n	_body_col(tint)\n"),
    ("or not falls.is_empty()):\n		_step(", "or not falls.is_empty() or not grey.is_empty()):\n		_step("),
    ("func _light_up(f: Dictionary", '''var grey := {} # 415u N2: id -> true, no skills now
func _body_col(tint: Dictionary) -> void:
	var alt := OS.get_environment("ALT")
	if "N2" in alt:
		for id in grey: _add_col(tint, [stage.shown, id], Color(0.46, 0.48, 0.58), 0.85)
	if not "M" in alt: return
	for f in bufs:
		var h: float = f["t"]
		var c: Color = BUF.color(f["kind"])
		var back: bool = BUF.BACK.has(f["kind"])
		var hot := 1.0 - smoothstep(0.05, 0.20, h)
		var m := c * (1.0 if back else lerpf(1.5, 3.2, hot))
		_add_col(tint, [f["g"], f["to"]], Color(m.r, m.g, m.b), (0.80 if back else 0.72) * smoothstep(0.0, 0.05, h) * (1.0 - smoothstep(0.45, 0.85, h)))

func _add_col(tint: Dictionary, key: Array, c: Color, k: float) -> void:
	var t: Array = tint.get(key, [0.0, 0.0, 0.0, 0.0])
	if t.size() < 6: t.append_array([c, 0.0])
	if k >= float(t[5]):
		t[4] = c
		t[5] = k
	tint[key] = t

func _light_up(f: Dictionary'''),
    ("		if t[0] + t[1] + t[2] < 0.004:\n			continue\n		if not tinted", "		if t[0] + t[1] + t[2] + (t[5] if t.size() > 5 else 0.0) < 0.004:\n			continue\n		if not tinted"),
    ("		(v[\"spr\"] as Sprite3D).modulate = Color(c.r, c.g, c.b, 1.0)\n", "		if t.size() > 5: c = c.lerp(t[4], float(t[5]))\n		(v[\"spr\"] as Sprite3D).modulate = Color(c.r, c.g, c.b, 1.0)\n"),
    ("		if t[0] + t[1] + t[2] >= 0.004:\n			continue\n		tinted.erase(k)", "		if t[0] + t[1] + t[2] + (t[5] if t.size() > 5 else 0.0) >= 0.004:\n			continue\n		tinted.erase(k)"),
])
edit("afx_buf.gd", [
    ("		var rx: float = f[\"rx\"]\n		var tall: float = f[\"tall\"]\n		var here", "		var more := 1.0 if not \"M2\" in OS.get_environment(\"ALT\") else 1.28\n		var rx: float = f[\"rx\"] * more\n		var tall: float = f[\"tall\"] * lerpf(1.0, more, 0.6)\n		var here"),
    ("_rise(fx, false, 114, foot, o, minf(float(f[\"px\"]), 0.05))", "_rise(fx, false, 114, foot, o, minf(float(f[\"px\"]), 0.05) * (more * more))"),
    ("_rise(fx, true, 123, foot, o, minf(float(f[\"px\"]), 0.05))", "_rise(fx, true, 123, foot, o, minf(float(f[\"px\"]), 0.05) * (more * more))"),
])
edit("battle_team.gd", [
    ("	_run_jumps(_d)\n", "	_run_jumps(_d)\n	_run_chips(_d)\n"),
    ("	var st: Variant = v.get(\"stat\")\n	if st is Dictionary:\n		for bk in BUFF_KEYS:", "	var nl := _sil_left(v)\n	if nl > 0.0 and \"N\" in OS.get_environment(\"ALT\"): now.append([\"nosk\", \"nosk\", false, nl / maxf(0.001, float(v[\"silL\"]) / 1000.0), \"\", \"\"])\n	var st: Variant = v.get(\"stat\")\n	if st is Dictionary:\n		for bk in BUFF_KEYS:"),
    ("func _stun_left(v: Dictionary) -> float:", '''func _sil_left(v: Dictionary) -> float:
	if float(v.get("silL", 0.0)) <= 0.0 or v.get("down") == true: return 0.0
	return maxf(0.0, float(v["silL"]) - (float(view.clock) - float(v["silT"]))) / 1000.0

# 415u samples: a chip that is new (or whose value went up) is shown big first. hold = s since then
func _run_chips(d: float) -> void:
	var alt := OS.get_environment("ALT")
	var dt := d * clampf(float(view.speed), 0.0, 2.0)
	for v in view.units.values():
		var fx: Variant = view.afx
		if fx != null and is_instance_valid(fx):
			if _sil_left(v) > 0.0: fx.grey[int(v["uid"])] = true
			else: fx.grey.erase(int(v["uid"]))
		if not "J" in alt: continue
		var q: Dictionary = v.get_or_add("cj", {})
		var on := {}
		var wait := 0.0
		for e in _effects(v):
			var val: String = str(e[4]) if e[0] not in ["stun", "nosk"] else str(v.get("stunT") if e[0] == "stun" else v.get("silT"))
			on[e[0]] = true
			if not q.has(e[0]) or q[e[0]][0] != val:
				q[e[0]] = [val, -wait]
				wait += 0.16 # several at once: one after the other
			else: q[e[0]][1] = float(q[e[0]][1]) + dt
		for k in q.keys():
			if not on.has(k): q.erase(k)

func _chip_big(v: Dictionary, e: Array, r: Rect2, box: Rect2, own: bool) -> Variant: # the chip's box now, null = not seen yet
	var alt := OS.get_environment("ALT")
	var q: Variant = (v.get("cj", {}) as Dictionary).get(e[0])
	if not "J" in alt or q == null: return r
	var h: float = q[1]
	if h < 0.0: return null
	if "J1" in alt:
		var n := clampi(int(floorf((h - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)
		if h >= JUMP_HOLD + 2.0 * JUMP_STEP: return r
		var a := _px407(JUMP_PX[n] * 1.1)
		return Rect2(_sn407(r.get_center().x - a * (0.75 if own else 0.25)), _sn407(r.end.y - a), a, a)
	var big := _px407(42.0) # stands on the head: higher up it would cover the bar and tags of the one behind
	var top := Vector2(box.get_center().x - big * 0.5, box.position.y - _px407(10.0))
	if h < 0.06: big = _px407(50.0)
	if h < 0.45: return Rect2(_sn407(box.get_center().x - big * 0.5), _sn407(top.y - (big - _px407(42.0)) * 0.5), big, big)
	var k := (h - 0.45) / 0.16
	if k >= 1.0: return r
	k = k * k
	var s := lerpf(big, r.size.x, k)
	var p := (top + Vector2(big, big) * 0.5).lerp(r.get_center(), k)
	return Rect2(_sn407(p.x - s * 0.5), _sn407(p.y - s * 0.5), _sn407(s), _sn407(s))

func _stun_left(v: Dictionary) -> float:'''),
    ("	for i in mini(ef.size(), MK_CHIPS):\n		_mkchip(Rect2(cx + step * i, cy0, cell, cell), ef[i])\n", '''	var late := []
	for i in mini(ef.size(), MK_CHIPS):
		var cr := Rect2(cx + step * i, cy0, cell, cell)
		var now: Variant = _chip_big(v, ef[i], cr, box, own)
		if now == null: continue
		if now == cr: _mkchip(cr, ef[i])
		else: late.append([now, ef[i]])
	if "N1" in OS.get_environment("ALT") and _sil_left(v) > 0.0:
		var a := _px407(64.0)
		var at := Rect2(_sn407(box.get_center().x - a * 0.5), _sn407(box.get_center().y - a * 0.5), a, a)
		_outlined("n_nosk", at, Color8(255, 86, 86))
	for q in late: _mkchip(q[0], q[1])
'''),
    ("static func icon_tex(key: String) -> Texture2D:\n", "static var _nosk: Texture2D = null\nstatic func icon_tex(key: String) -> Texture2D:\n	if key in [\"nosk\", \"n_nosk\", \"nosk_o\"]:\n		if _nosk == null: _nosk = ImageTexture.create_from_image(Image.load_from_file(\"D:/GitHub/automon-scratch/s415u/alt/n_nosk.png\"))\n		return _nosk\n"),
])
print("ok")
