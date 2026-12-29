# set 415w: the owner's picks of 415v go into the sample (on top of 415u). usage: python -I w_build.py <game root>
# J1 chip grows at its place · M1 the body takes the colour, a debuff makes it dull · N3 forbidden sign + dull body while "no skills" lasts ·
# P1 Q2 chips "slower" (hourglass + plus) and "cooldown stop" (two bars, veil) · C1 their sentences in the detail panel
import sys, os, math
from PIL import Image, ImageDraw
G = sys.argv[1].rstrip("/") + "/"
S = G + "scripts/ui/"
def edit(path, pairs):
    s = open(path, encoding="utf-8", newline="").read()
    assert "\r\n" not in s, path
    for a, b in pairs:
        assert s.count(a) == 1, (path, s.count(a), a[:90])
        s = s.replace(a, b)
    open(path, "w", encoding="utf-8", newline="").write(s)

# --- pictures: white on nothing, 128 px, like the other chip icons
D = G + "data/ui_icons/r35d/"
k = 4
im = Image.new("L", (128 * k, 128 * k), 0)
d = ImageDraw.Draw(im)
R0, W, c = 42 * k, 13 * k, 64 * k
d.ellipse([c - R0, c - R0, c + R0, c + R0], outline=255, width=W)
q = (R0 - W / 2) * math.sqrt(0.5)
d.line([(c - q, c - q), (c + q, c + q)], fill=255, width=W)
w = Image.new("RGBA", (128, 128), (255, 255, 255, 0)); w.putalpha(im.resize((128, 128), Image.LANCZOS)); w.save(D + "n_nosk.png")
a = Image.open(D + "pause.png").convert("RGBA").getchannel("A") # the pause icon is taller than n_stun: same size as that one
a = a.crop(a.getbbox())
r = 74 / max(a.size)
a = a.resize((round(a.width * r), round(a.height * r)), Image.LANCZOS)
m = Image.new("L", (128, 128), 0); m.paste(a, (64 - a.width // 2, 64 - a.height // 2))
w = Image.new("RGBA", (128, 128), (255, 255, 255, 0)); w.putalpha(m); w.save(D + "n_halt.png")

# --- texts
edit(G + "data/ui_th.json", [("\"st_hitAmp\":", "\"st_nosk\": \"ใช้สกิลไม่ได้อีก {t} วินาที\",\n\"st_cdSlow\": \"คูลดาวน์ช้าลง {n}%\",\n\"st_halt\": \"หยุดคูลดาวน์อีก {t} วินาที\",\n\"st_hitAmp\":")])
edit(G + "data/ui_en.json", [("\"st_hitAmp\":", "\"st_nosk\": \"No skills for {t} s\",\n\"st_cdSlow\": \"Cooldown {n}% slower\",\n\"st_halt\": \"Cooldown stopped for {t} s\",\n\"st_hitAmp\":")])

# --- what the fight says → the creature's own values
edit(S + "battle_view.gd", [
    ("		\"cleanse\":\n			var v: Variant = units.get(int(e[\"to\"]))\n			if v != null:\n", """		"cleanse":
			var v: Variant = units.get(int(e["to"]))
			if v != null:
				var cw := str(e.get("what", ""))
				if cw == "bar": v["slowM"] = 1.0 # 415w: a new bar takes away what others put on the boss (battle.gd _boss_bar_cleanse)
				if cw == "bar" or (cw == "" and not e.has("r")): v["haltL"] = 0.0 # a boss's own cleanse (r = its rule) takes burn and shock only
"""),
    ("		\"buff\":\n			if str(e.get(\"what\")) == \"hpUp\":\n", """		"buff":
			var bv: Variant = units.get(int(e["to"]))
			if bv != null: # 415w: no skills + cooldown stop = ms that are left at the time T · slower multiplies and stays until the end
				match str(e.get("what")):
					"stun": # the chip comes with the picture, also while the clock stands still in the opening (the "cdl" list says the same time later)
						if float(bv.get("stunT", 0.0)) + float(bv.get("stunL", 0.0)) < float(e["t"]) + float(e["amount"]):
							bv["stunL"] = float(e["amount"])
							bv["stunT"] = float(e["t"])
					"silence":
						bv["silL"] = float(e["amount"])
						bv["silT"] = float(e["t"])
					"freeze": # several add up
						bv["haltL"] = maxf(0.0, float(bv.get("haltL", 0.0)) - (float(e["t"]) - float(bv.get("haltT", 0.0)))) + float(e["amount"])
						bv["haltT"] = float(e["t"])
					"cdSlowPct": bv["slowM"] = float(bv.get("slowM", 1.0)) * (1.0 + float(e["amount"]) / 100.0)
			if str(e.get("what")) == "hpUp":
"""),
    ("				v[\"down\"] = true\n				v[\"hp\"] = 0.0\n", "				v[\"down\"] = true\n				v[\"haltL\"] = 0.0 # 415w: who comes back starts a new cooldown; no skills and slower go on (battle.gd _revive_unit)\n				v[\"hp\"] = 0.0\n"),
    ("[\"trail\", \"mk_burn\", \"mk_shock\"]: v.erase(k)\n", "[\"trail\", \"mk_burn\", \"mk_shock\"]: v.erase(k)\n		v[\"cj\"] = null # 415w: chips too\n"),
])

# --- the body
edit(S + "attack_fx.gd", [
    ("	BUF.draw(self)\n", "	BUF.draw(self)\n	_body_col(tint)\n"),
    ("or not falls.is_empty()):\n		_step(", "or not falls.is_empty() or not dull.is_empty()):\n		_step("),
    ("	bufs = []\n	REV.clear(self)\n", "	bufs = []\n	dull = {}\n	REV.clear(self)\n"),
    ("func _light_up(f: Dictionary", '''# 415w (owner M1 N3): a buff colours the whole body for a moment, a debuff makes it dull; no skills = dull as long as it lasts
var dull := {} # unit id → true (set by battle_team.gd _run_chips)
func _body_col(tint: Dictionary) -> void:
	for id in dull: _add_col(tint, ["battle", id], Color(0.46, 0.48, 0.58), 0.85)
	for f in bufs:
		var h: float = f["t"]
		var c: Color = BUF.color(f["kind"])
		var back: bool = BUF.BACK.has(f["kind"])
		var m := c * (1.0 if back else lerpf(1.5, 3.2, 1.0 - smoothstep(0.05, 0.20, h)))
		_add_col(tint, [f["g"], f["to"]], Color(m.r, m.g, m.b), (0.80 if back else 0.72) * smoothstep(0.0, 0.05, h) * (1.0 - smoothstep(0.45, 0.85, h)))

func _add_col(tint: Dictionary, key: Array, c: Color, k: float) -> void: # t[4] = colour, t[5] = how much of it; the strongest one counts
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

# --- the chips
edit(S + "battle_team.gd", [
    ("	_run_jumps(_d)\n", "	_run_jumps(_d)\n	_run_chips(_d)\n"),
    ("[key, icon, buff?, ring, tip, plus?]", "[key, icon, buff?, ring, tip, plus?, how much (415w: time = when it ends)]"),
    ("{\"t\": \"%.1f\" % sl}), \"\"])\n	var st: Variant", """{"t": "%.1f" % sl}), "", float(v["stunT"]) + float(v["stunL"])])
	for q in [["nosk", "sil"], ["halt", "halt"]]: # 415w: no skills, cooldown stop
		var left := _time_left(v, q[1])
		if left > 0.0: now.append([q[0], q[0], false, clampf(left * 1000.0 / maxf(1.0, float(v[q[1] + "L"])), 0.0, 1.0), TH.ui_text("st_%s" % q[0], {"t": "%.1f" % left}), "", float(v[q[1] + "T"]) + float(v[q[1] + "L"])])
	var slow := snappedf((float(v.get("slowM", 1.0)) - 1.0) * 100.0, 0.1)
	if slow > 0.0: now.append(["cdSlow", "cd", false, -1.0, TH.ui_text("st_cdSlow", {"n": R_num(slow)}), "+", slow])
	var st: Variant"""),
    ("if val > 0.001: now.append([bk[0], bk[1], true, -1.0, TH.ui_text(\"st_%s\" % bk[0], {\"n\": R_num(val)}), \"+\"])", "if val > 0.001: now.append([bk[0], bk[1], true, -1.0, TH.ui_text(\"st_%s\" % bk[0], {\"n\": R_num(val)}), \"+\", val])"),
    ("if val > 0.0: now.append([dk[0], dk[1], false, -1.0, TH.ui_text(\"st_%s\" % dk[0], {\"n\": R_num(val)}), \"+\"])", "if val > 0.0: now.append([dk[0], dk[1], false, -1.0, TH.ui_text(\"st_%s\" % dk[0], {\"n\": R_num(val)}), \"+\", val])"),
    ("func _stun_left(v: Dictionary) -> float:", '''func _time_left(v: Dictionary, k: String) -> float: # s; k = sil (no skills), halt (cooldown stop)
	if float(v.get(k + "L", 0.0)) <= 0.0 or v.get("down") == true: return 0.0
	return maxf(0.0, float(v[k + "L"]) - maxf(0.0, float(view.clock) - float(v[k + "T"]))) / 1000.0

# 415w (owner J1): a chip that is new, or whose value went up, is twice its size at its place for JUMP_HOLD, then goes back in two steps, like the burn / shock marks.
# Several at once: one after the other. v["cj"] = key → [value, s since then]; null = just show them (after a skip)
const CHIP_GAP := 0.16
func _run_chips(d: float) -> void:
	var dt := d * clampf(float(view.speed), 0.0, 2.0)
	var fx: Variant = view.afx
	for v in view.units.values():
		if fx != null and is_instance_valid(fx):
			if _time_left(v, "sil") > 0.0: fx.dull[int(v["uid"])] = true
			else: fx.dull.erase(int(v["uid"]))
		var still: bool = v.has("cj") and v["cj"] == null
		if still: v["cj"] = {}
		var q: Dictionary = v.get_or_add("cj", {})
		var on := {}
		var wait := 0.0
		for e in _effects(v):
			var k: String = e[0]
			var val: float = e[6]
			on[k] = true
			if not q.has(k) or val > float(q[k][0]) + 0.05:
				q[k] = [val, 9.0 if still else -wait, q.has(k)]
				wait += CHIP_GAP
			else:
				q[k][0] = val
				q[k][1] = float(q[k][1]) + dt
		for k in q.keys():
			if not on.has(k): q.erase(k)

func _chip_now(v: Dictionary, e: Array, r: Rect2, own: bool, win: Rect2) -> Variant: # where the chip stands now, null = its turn has not come
	var cj: Variant = v.get("cj")
	var q: Variant = cj.get(e[0]) if cj is Dictionary else null
	if q == null or float(q[1]) >= JUMP_HOLD + 2.0 * JUMP_STEP - 0.001: return r
	if float(q[1]) < 0.0: return r if q[2] else null
	var n := clampi(int(floorf((float(q[1]) - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)
	var a := _px407(float(JUMP_PX[n]) * 1.1)
	var x := clampf(r.get_center().x - a * (0.75 if own else 0.25), win.position.x + _px407(1.0), win.end.x - a - _px407(1.0))
	return Rect2(_sn407(x), _sn407(maxf(r.end.y - a, win.position.y + _px407(1.0))), a, a)

func _stun_left(v: Dictionary) -> float:'''),
    ("	for i in mini(ef.size(), MK_CHIPS):\n		_mkchip(Rect2(cx + step * i, cy0, cell, cell), ef[i])\n", '''	var late := []   # 415w: chips that jump right now, in front of their neighbours
	for i in mini(ef.size(), MK_CHIPS):
		var cr := Rect2(cx + step * i, cy0, cell, cell)
		var at: Variant = _chip_now(v, ef[i], cr, own, win)
		if at == null: continue
		if at == cr: _mkchip(cr, ef[i])
		else: late.append([at, ef[i]])
	if _time_left(v, "sil") > 0.0:   # 415w (owner N3): the forbidden sign on the body as long as it can use no skill
		var a := _px407(64.0)
		_outlined("n_nosk", Rect2(_sn407(box.get_center().x - a * 0.5), _sn407(box.get_center().y - a * 0.5), a, a), Color8(255, 86, 86))
	for q in late: _mkchip(q[0], q[1])
'''),
])
print("ok")
