# 411zzf: looks for the owner's pick. Reads the untouched sample (s411fx/g), writes only into the copy gzf.
import re
G = "D:/GitHub/automon-scratch/s411fx/g/scripts/ui/"
C = "C:/Users/nuttr/AppData/Local/Temp/claude/s/292885710980/scratchpad/gzf/"
O = C + "scripts/ui/"
rd = lambda n: open(G + n, encoding="utf-8", newline="").read().replace("\r\n", "\n")
def wr(n, s): open(O + n, "w", encoding="utf-8", newline="\n").write(s)
def sub(s, a, b, n=1):
    assert s.count(a) == n, (s.count(a), a[:80])
    return s.replace(a, b)

# ---- numbers with a symbol
d = rd("dmg_digits.gd")
d = sub(d, "\tsuper()", "\tsuper._draw()")
d = sub(d, "func _draw() -> void:\n", '''# 411zzf: a symbol before the digits. icon = the 12x12 picture of the stat tag, or glyph = a small one in the colour of the number
const SYM := {
	"atk": [".....WWW", "....WWWW", "...WWWW.", "W.WWWW..", "WWWWW...", ".WWW....", "WWWWW...", "WW.W...."],
	"burn": ["...W....", "..WW....", "..WWW.W.", ".WWWWWW.", "WWWWWWW.", "WWWWWWW.", "WWWWWWW.", ".WWWWW.."],
	"shock": ["...WWWW.", "..WWWW..", ".WWWW...", ".WWWWWW.", "...WWW..", "..WWW...", ".WWW....", ".WW....."],
	"armor": ["WWWWWWW.", "WWWWWWW.", "WWWWWWW.", "WWWWWWW.", "WWWWWWW.", ".WWWWW..", "..WWW...", "...W...."],
	"heal": ["..WWW...", "..WWW...", "WWWWWWW.", "WWWWWWW.", "WWWWWWW.", "..WWW...", "..WWW...", "........"],
	"hp": [".WW.WW..", "WWWWWWW.", "WWWWWWW.", "WWWWWWW.", ".WWWWW..", "..WWW...", "...W....", "........"],
	"multi": ["WW....WW", "WWW..WWW", ".WWWWWW.", "..WWWW..", "..WWWW..", ".WWWWWW.", "WWW..WWW", "WW....WW"],
}
static var arm := 1 # the small plus: how long one arm is
func _lead() -> int: return arm + (3 if icon != null else 4) if plus else 0
var icon: Texture2D = null
var glyph := ""
var plus := false

func _rebuild() -> void:
	super()
	if glyph != "":
		var rows := _rows.duplicate()
		for r in 8:
			if glyph != "": rows[r] = SYM[glyph][r] + "." + rows[r]
		_rows = rows
	custom_minimum_size = Vector2((_rows[0].length() + 3 + (11 if icon != null else 0) + _lead()) * dot, 11 * dot)
	update_minimum_size()

func _draw() -> void:
	_body()
	if not plus: return
	draw_set_transform(Vector2.ZERO)
	var c := Vector2i(arm + 1, 5) # middle of the plus = the middle row of the digits
	var y0 := (size.y - 11 * dot) * 0.5
	for ring in [1, 0]:
		for y in range(-arm - 1, arm + 2):
			for x in range(-arm - 1, arm + 2):
				var on := (x == 0 and absi(y) <= arm) or (y == 0 and absi(x) <= arm)
				var near := false
				for q in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
					var a: Vector2i = Vector2i(x, y) + q
					if (a.x == 0 and absi(a.y) <= arm) or (a.y == 0 and absi(a.x) <= arm): near = true
				if (ring == 1 and near) or (ring == 0 and on):
					draw_rect(Rect2(Vector2(c.x + x, c.y + y) * dot + Vector2(0, y0), Vector2(dot, dot)), LINE if ring == 1 else color)

func _body() -> void:
	draw_set_transform(Vector2(_lead() * dot, 0))
	if icon != null:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var y := (size.y - 11 * dot) * 0.5
		draw_texture_rect(icon, Rect2(Vector2(-dot, y - dot), Vector2(13, 13) * dot), false)
		draw_set_transform(Vector2((11 + _lead()) * dot, 0))
''')
wr("dmg_digits.gd", d)

n = rd("dmg_num.gd")
n = sub(n, "var stage: Node3D\n", '''# 411zzf: what stands before the number
const SYMS := {"hit": "atk", "reflect": "atk", "shock": "shock", "burn": "burn", "+armor": "armor", "+heal": "heal", "+hpUp": "hp", "+healHitUp": "heal", "+atkUp": "atk",
	"+burnHitUp": "burn", "+shockHitUp": "shock", "+multiUp": "multi", "+armorHitUp": "armor", "+revive": "hp"}
static var look := 0  # 0 = none (as before), 1 = picture of the stat tag, 2 = small sign in the colour of the number
static var plus := false # "+" before what makes a creature stronger for the rest of the fight (…Up)

var stage: Node3D
''')
n = sub(n, "\tn.text = text\n\tn.color", '''	var sy: String = SYMS.get(why, "")
	if look == 1 and sy != "": n.icon = load("res://data/ui_icons/px12s_%s.png" % sy)
	if look == 2: n.glyph = sy
	n.plus = plus and why.ends_with("Up")
	n.text = text
	n.color''')
wr("dmg_num.gd", n)

# ---- lightning form 2: thinner / fewer lines (light, rays, dark scene untouched)
a = rd("attack_fx.gd")
a = sub(a, "const LAST := [", "static var thin2 := 0 # 411zzf: 0 = as before, 1 / 2 = weaker lines of form 2\nconst W2 := [1.0, 0.70, 0.52]\nconst LAST := [")
a = sub(a, "for i in (0 if full else 2):", "for i in (0 if full else [2, 2, 1][thin2]):")
a = sub(a, "star], 0.32 * 0.8 * (1.0 - 0.35 * step)", "star], 0.32 * 0.8 * W2[thin2] * (1.0 - 0.35 * step)")
a = sub(a, "for i in (4 if full else 2):", "for i in (4 if full else [2, 2, 1][thin2]):")
a = sub(a, "(0.24 if i < 2 else 0.14) * (1.0 - 0.4 * step)", "(0.24 if i < 2 else 0.14) * W2[thin2] * (1.0 - 0.4 * step)")
a = sub(a, "var w := 0.74 * 0.62 * (1.0 - q * 0.62)", "var w: float = 0.74 * 0.62 * W2[thin2] * (1.0 - q * 0.62)")
wr("attack_fx.gd", a)

# ---- plain hit: three scratches (looks 1-3)
b = rd("afx_buf.gd")
b = sub(b, "\t} else if (kind == 7) {", '''	} else if (kind == 14) { // 411zzf: three claw marks. front = look, sink = one pixel of the creature (share of the quad)
		if (front > 1.5 && front < 2.5) p = (floor(p / sink) + 0.5) * sink;
		p = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * p; p.y *= flip; p.x *= way;
		vec2 dir = normalize(vec2(0.62, -1.0)); vec2 s = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
		float v = 0.0; float g = 0.0; float dk = 0.0; float heat = 0.0;
		for (int i = 0; i < 3; i++) {
			float k = float(i) - 1.0; float t = h - float(i) * 0.014;
			float len = k == 0.0 ? 0.66 : 0.52; float mid = -0.08 * k;
			float x = (s.x - mid) / len; float q = (x + 1.0) * 0.5;
			float fan = front > 2.5 ? mix(0.50, 1.45, clamp(q, 0.0, 1.0)) : 1.0;
			float y = s.y + 0.05 - k * 0.205 * fan - 0.075 * (1.0 - x * x);
			float head = smoothstep(0.0, 0.055, t) * 1.02; float tail = smoothstep(0.085, 0.235, t) * 1.02;
			float inq = step(tail, q) * step(q, head) * step(0.0, t);
			float w = (front > 2.5 ? 0.046 : (front > 1.5 ? 0.056 : 0.064)) * 1.75 * pow(clamp(q, 0.0, 1.0), 0.62) * pow(clamp(1.0 - q, 0.0, 1.0), 0.42) * (1.0 - 0.55 * smoothstep(0.09, 0.235, t)) * min(1.0, smoothstep(0.0, 0.30, head - q) + step(1.0, head));
			if (front > 1.5 && front < 2.5) {
				float one = step(abs(y), w * 0.95) * inq; float rim = step(abs(y), w * 0.95 + sink * 1.15) * step(tail - 0.03, q) * step(q, head + 0.03) * step(0.0, t) * step(0.02, w);
				v = max(v, one); dk = max(dk, rim); heat = max(heat, one * (abs(y) < w * 0.5 ? 1.0 : 0.42));
			} else {
				float tear = (vn(vec2(q * 9.0 + seed, y * 60.0)) - 0.5) * 0.5 * (1.0 - q);
				float one = (1.0 - smoothstep(w * 0.55, w + 0.004, abs(y) + tear * w)) * inq;
				v = max(v, one); heat = max(heat, one * (1.05 - 0.55 * abs(y) / max(w, 0.002) - t * 1.3));
				g = max(g, exp(-pow(y / (w + 0.05), 2.0)) * inq * 0.42 * smoothstep(0.0, 0.2, q) * smoothstep(1.0, 0.8, q));
				dk = max(dk, exp(-pow((y + 0.025) / (w * 1.15 + 0.022), 2.0)) * inq * 0.60 * smoothstep(0.0, 0.15, q) * smoothstep(1.0, 0.9, q));
			}
		}
		if (front > 1.5 && front < 2.5) { a = max(v, dk * 0.88); c = v > 0.5 ? (heat > 0.7 ? vec3(1.0) : col) : deep * 0.30 * a; }
		else { c = ramp(clamp(heat, 0.0, 1.0)) * v + col * g * 0.5; a = v * 0.95; c += deep * 0.16 * dk * (1.0 - a); a = a + dk * (1.0 - a); }
	} else if (kind == 7) {''')
wr("afx_buf.gd", b)

h = rd("afx_hit.gd")
h = sub(h, "static func gap(rate", "static var look := 0 # 411zzf: 0 = the blade, 1 light scratches, 2 pixel scratches, 3 thin scratches that spread\nstatic func gap(rate")
h = sub(h, "\tvar r := RandomNumberGenerator.new()\n\tr.seed = int(f[\"seed\"]) + 7", '''	if look > 0:
		var fit := minf(size * 1.75, float(f["tall"]) * 1.55) * (1.12 if look == 3 else 1.0)
		BUF.card(fx, 14, false, 122, Vector2(fit, fit), c + fx._up() * float(f["tall"]) * 0.04, o.merged({"turn": turn, "flip": up, "front": float(look), "sink": 2.0 * minf(float(f["px"]), 0.05) / fit}))
	var r := RandomNumberGenerator.new()
	r.seed = int(f["seed"]) + 7''')
h = sub(h, "\tBUF.card(fx, 7, ", "\tif look == 0: BUF.card(fx, 7, ")
h = sub(h, "\tBUF.card(fx, 6, ", "\tif look == 0: BUF.card(fx, 6, ")
h = sub(h, "for i in 12:", "for i in (12 if look == 0 else 7):")
wr("afx_hit.gd", h)

# ---- harness
k = open("D:/GitHub/automon-scratch/s411fx/g/out/chk411zze.gd", encoding="utf-8").read().replace("\r\n", "\n")
T1 = '[["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"], ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"], '
T2 = '[["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"], ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"], '
foe1 = ["WN-2", "HL-3", "PL-1", "PT-4", "PL-5", "WY-5"]; foe2 = ["PT-7", "PT-3", "WN-4", "PT-1", "WY-5", "HL-3"]
own1 = ["PL-7", "SF-7", "PL-1", "HL-3", "PT-2", "WY-1"]; own2 = ["SF-7", "PL-5", "PL-1", "HL-3", "PT-2", "WY-1"]
def plain(own, foe): return "[" + ", ".join(['[0, "%s", 1, "%s", 1, "plain", 0.0]' % (own[i], foe[i]) for i in range(6)] + ['[0, "%s", 1, "%s", 12, "num:hit", 0.0]' % (own[i], foe[i]) for i in range(6)]) + "]]"
nums = [("WN-2", "hit", 12), ("HL-3", "burn", 3), ("PL-1", "shock", 5), ("PT-4", "+armor", 20), ("PL-5", "+heal", 8), ("WY-5", "+hpUp", 30)]
nums2 = [("WN-2", "+atkUp", 4), ("HL-3", "+burnHitUp", 3), ("PL-1", "+shockHitUp", 5), ("PT-4", "+armorHitUp", 2), ("PL-5", "+healHitUp", 6), ("WY-5", "+multiUp", 1)]
pair = [("WN-2", "hit", 12), ("WN-2", "shock", 5), ("HL-3", "hit", 128), ("HL-3", "burn", 36), ("PL-1", "burn", 3), ("PT-4", "hit", 7), ("PT-4", "+armor", 20), ("PL-5", "reflect", 9), ("WY-5", "hit", 45), ("WY-5", "shock", 12)]
nm = lambda L: "[" + ", ".join('[0, "SF-7", 1, "%s", %d, "num:%s", 0.0]' % (i, v, w) for i, w, v in L) + "]]"
k = sub(k, "const CASES := {\n", "const CASES := {\n\t\"hit\": " + T1 + plain(own1, foe1) + ",\n\t\"hit_s\": " + T2 + plain(own2, foe2) + ",\n\t\"n1\": " + T1 + nm(nums) + ",\n\t\"n2\": " + T1 + nm(nums2) + ",\n\t\"n3\": " + T1 + nm(pair) + ",\n"
        + '\t"hit3": ' + T1 + '[[0, "HL-3", 1, "HL-3", 3, "plain", 0.0]]],\n\t"hitr": ' + T1 + '[[1, "HL-3", 0, "HL-3", 1, "plain", 0.0], [1, "WN-2", 0, "PL-7", 1, "plain", 0.0]]],\n\t"hit_o": ' + T2.split('], [')[0] + '], "boss", [[0, "SF-7", 1, "boss", 1, "plain", 0.0]]],\n')
k = sub(k, "\tcs = CASES", "\tcs = CASES") if "\tcs = CASES" in k else k
k = sub(k, "\tvar cs: Array = CASES[A[1]]\n", '''	var cs: Array = CASES[A[1]]
	var P: PackedStringArray = (A[3] if A.size() > 3 else "0,0,0,0").split(",") # symbol, plus, lines of lightning 2, look of the plain hit
	load("res://scripts/ui/dmg_num.gd").look = int(P[0])
	load("res://scripts/ui/dmg_num.gd").plus = P[1] != "0"
	load("res://scripts/ui/dmg_digits.gd").arm = maxi(1, int(P[1]))
	AFX.thin2 = int(P[2])
	AFX.HIT.look = int(P[3])
''')
k = k.replace('todo[0][5] in ["tickbolt", "tickfire", "heal", "clean", "plain"]', '(str(todo[0][5]).begins_with("num") or todo[0][5] in ["tickbolt", "tickfire", "heal", "clean", "plain"])')
k = k.replace('if e[5] in ["tickbolt", "tickfire", "heal", "clean", "plain"] else', 'if (str(e[5]).begins_with("num") or e[5] in ["tickbolt", "tickfire", "heal", "clean", "plain"]) else')
k = sub(k, '\t\t\tif str(e[5]).begins_with("tick"):', '''			if str(e[5]).begins_with("num"):
				nums.pop("battle", who["%d %s" % [e[2], e[3]]], str(e[4]), str(e[5]).substr(4), false)
				continue
			if str(e[5]).begins_with("tick"):''')
k = sub(k, "\tvar todo: Array = cs[2].duplicate()\n", '''	var nums: Control = load("res://scripts/ui/dmg_num.gd").new()
	nums.stage = app.stage
	nums.hold = true
	view.add_child(nums)
	var nt := 0.0
	var todo: Array = cs[2].duplicate()
''')
k = sub(k, "\t\tfx.seek(h - was)\n", "\t\tfx.seek(h - was)\n\t\tnums.seek(h - nt)\n\t\tnt = h\n")
k = sub(k, 'if e == cs[2][0] and not e[5] in', 'if e == cs[2][0] and not str(e[5]).begins_with("num") and not e[5] in')
open(C + "out/chk411zzf.gd", "w", encoding="utf-8", newline="\n").write(k)
print("ok")
