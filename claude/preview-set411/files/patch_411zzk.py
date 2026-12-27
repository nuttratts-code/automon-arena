# 411zzk: builds the owner's picks into the sample. Reads bak-411zzk (= g before this round), writes g. run: python -I patch_411zzk.py
# numbers = r63c (symbol + digits, one 1-dot edge, the tags' soft shadow) · lightning 2 lines x0.70 (L1) · plain hit = 3 thin scratches (K3)
# · burn / shock hurt pictures out, the shake stays · flames of the heal buff teal
import os, re
R = "D:/GitHub/automon-scratch/s411fx/"
B, O = R + "bak-411zzk/", R + "g/scripts/ui/"
rd = lambda n: open(B + n, encoding="utf-8", newline="").read().replace("\r\n", "\n")
def wr(n, s): open(O + n, "w", encoding="utf-8", newline="\n").write(s)
def sub(s, a, b, n=1):
    assert s.count(a) == n, (s.count(a), a[:90])
    return s.replace(a, b)
def rsub(s, a, b, n=1):
    s, k = re.subn(a, lambda m: b, s, flags=re.S)
    assert k == n, (k, a[:90])
    return s

# ---- numbers
wr("dmg_digits.gd", '''extends "res://scripts/ui/px_num.gd"
# Set 411zzk SAMPLE (owner, r63c-shadow.jpg): a fight number = the game's own pixel digits (edge 1 dot, soft shadow 1 dot right + down),
# before them the 12x12 picture of the stat tag with the same edge + shadow (it carries both in its file, 13x13).
const GAP := 3 # empty dots between the last dot of the symbol and the first dot of the digits
var icon: Texture2D = null:
	set(v):
		icon = v
		_solid = _span(v)
		_rebuild()
var _solid := Vector2i.ZERO # first column of the symbol without its shadow, how many there are

static var _spans := {}
static func _span(t: Texture2D) -> Vector2i:
	if t == null: return Vector2i.ZERO
	if not _spans.has(t):
		var im := t.get_image()
		var a := im.get_width()
		var b := -1
		for y in im.get_height():
			for x in im.get_width():
				if im.get_pixel(x, y).a > 0.5:
					a = mini(a, x)
					b = maxi(b, x)
		_spans[t] = Vector2i(a, b - a + 1)
	return _spans[t]

func _rebuild() -> void:
	super()
	if icon == null: return
	custom_minimum_size.x = (_solid.y + GAP + _rows[0].length()) * dot # without the shadow, so that symbol + digits stand on the middle
	update_minimum_size()

func _draw() -> void:
	if icon != null:
		var top := (size.y - 11 * dot) * 0.5 - dot # 12 dots high beside 8: two more above, two more below
		draw_texture_rect(icon, Rect2(Vector2(-_solid.x * dot, top), Vector2(icon.get_size()) * dot), false)
		draw_set_transform(Vector2((_solid.y + GAP - 1) * dot, 0))
	super()
''')

n = rd("dmg_num.gd")
n = sub(n, "# Digits = dmg_digits.gd (the game's own px_num digits, thicker edge). Every move is a whole dot, so the digits stay sharp.",
"""# Digits = dmg_digits.gd (the game's own px_num digits). Every move is a whole dot, so the digits stay sharp.
# 411zzk, the owner's rule: damage = symbol + white digits · got back (heal, armor, revive) = coloured digits only · buff = symbol + digits in the colour of the stat.""")
n = rsub(n, r"const COLS := [^\n]*\n", """const ROW := 13.0 # dots from one number to the next: a symbol is 12 high + its shadow
const SYMS := {"hit": "atk", "reflect": "atk", "burn": "burn", "shock": "shock",
	"+atkUp": "atk", "+multiUp": "multi", "+burnHitUp": "burn", "+shockHitUp": "shock", "+armorHitUp": "armor", "+healHitUp": "heal", "+hpUp": "hp"} # not in here = no symbol
const WHITE := [Color8(222, 226, 232), Color8(255, 255, 255), Color8(140, 140, 140)] # middle, top 2 rows, bottom 2 rows
const TEAL := [Color8(70, 190, 150), Color8(150, 240, 205), Color8(30, 110, 90)] # more heal: the three tones of its cross
""")
n = rsub(n, r"\tn\.text = text\n.*?\tn\.modulate\.a = 0\.0\n", '''	n.text = text
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if SYMS.has(why): n.icon = load("res://data/ui_icons/px12s_%s.png" % SYMS[why])
	n.shade = 1
	var c: Array = WHITE if not good else TEAL
	if good and why != "+healHitUp":
		var m: Color = BUF.color(BUF.WHAT.get(why.substr(1), "heal"))
		c = [m, m.lerp(Color.WHITE, 0.30), Color(m.r * 0.55, m.g * 0.55, m.b * 0.55)]
	n.color = c[0]
	n.light = c[1]
	n.dark = Color.WHITE.lerp(Color8(92, 170, 235), 0.55) if big else c[2]
	n.modulate.a = 0.0
''')
n = rsub(n, r"const LOW := [^\n]*\n", 'const SUMS := ["shock", "burn"] # 411v: several of one beat = one number. 411zzk: they stand on the body like a hit (r63c), what is taken = the next row on top; a row under the hit is cut by the stat tags\n')
n = sub(n, "\tvar slot := -1 if why in LOW else 0\n", "\tvar slot := 0\n")
n = sub(n, "why in LOW or", "why in SUMS or")
n = rsub(n, r"\tif slot < 0 and mine\.any[^\n]*\n", """\tfor f in mine: # big numbers under it (and itself, when big) take half a big row more on each side
		if f["px"] == 4 and int(f["slot"]) < slot: live[-1]["base"] += 1.0 if int(f["slot"]) == 0 else 2.0
	if big and slot > 0: live[-1]["base"] += 1.0
""")
n = sub(n, "\twhile slot in used: slot += 1\n", "\twhile slot in used: slot += 1\n\tif big and not used.is_empty(): slot = maxi(slot, int(used.max()) + 1) # never squeezed in between small ones\n")
n = sub(n, "\t\tvar dot := maxf(1.0, roundf(float(f[\"px\"]) * tall / 1061.0)) / one\n", "\t\tvar small := maxf(1.0, roundf(3.0 * tall / 1061.0)) / one # dot of the small numbers: all rows of a pile are counted in it\n\t\tvar large := maxf(1.0, roundf(4.0 * tall / 1061.0)) / one\n\t\tvar dot := large if f[\"px\"] == 4 else small\n")
n = rsub(n, r"\(roundf\(up\) \+ hop \+ 11\.0 \* float\(f\[\"slot\"\]\) - float\(f\[\"base\"\]\) / float\(f\[\"px\"\]\)\) \* dot\)", "(roundf(up) + hop) * dot + ROW * (small * float(f[\"slot\"]) + (large - small) * 0.5 * float(f[\"base\"])))")
wr("dmg_num.gd", n)

# ---- lightning form 2: its lines x0.70, the light and the dark scene as they were
a = rd("attack_fx.gd")
a = sub(a, "star], 0.32 * 0.8 * (1.0 - 0.35 * step)", "star], 0.32 * 0.8 * THIN2 * (1.0 - 0.35 * step)")
a = sub(a, "(0.24 if i < 2 else 0.14) * (1.0 - 0.4 * step)", "(0.24 if i < 2 else 0.14) * THIN2 * (1.0 - 0.4 * step)")
a = sub(a, "var w := 0.74 * 0.62 * (1.0 - q * 0.62)", "var w := 0.74 * 0.62 * THIN2 * (1.0 - q * 0.62)")
a = sub(a, "const LAST := [", "const THIN2 := 0.70 # 411zzk (owner L1): width of the lines of lightning form 2\nconst LAST := [")
# ---- burn / shock hurts: no picture any more
a = rsub(a, r'const TICK := [^\n]*\n', "")
a = rsub(a, r'var ticks: Array = \[\][^\n]*\n', "")
a = rsub(a, r'# 411v: the moment shock or burn hurts\.[^\n]*\nfunc tick\(.*?\n\n(?=func buf)', "")
a = rsub(a, r'func _cut_ticks\(.*?\n\n(?=# 411x)', "")
a = rsub(a, r'\tfor f in ticks: f\["t"\][^\n]*\n', "")
a = rsub(a, r'\tticks = ticks\.filter[^\n]*\n', "")
a = rsub(a, r'\tfor f in ticks:\n\t\tvar v[^\n]*\n\t\tif v != null[^\n]*\n', "")
a = rsub(a, r'\tticks = \[\]\n', "")
a = sub(a, " or not ticks.is_empty()", "")
a = rsub(a, r'\tfor f in live:[^\n]*\n\t\tif absf\(float\(f\["t"\]\) - LEAD\) < 0\.10: _cut_ticks[^\n]*\n', "")
a = rsub(a, r', "tick": Color\([^)]*\)', "", 3)
wr("attack_fx.gd", a)
k = rd("afx_look8.gd")
k = sub(k, "(fx.live + fx.after + fx.ticks)", "(fx.live + fx.after)")
wr("afx_look8.gd", k)
v = rd("battle_view.gd")
v = rsub(v, r'\t+if why in \["shock", "burn"\] and speed < 8\.0 and afx[^\n]*\n\t+afx\.tick\([^\n]*\n', "")
wr("battle_view.gd", v)
for x in ["afx_tick.gd", "afx_tick.gd.uid"]:
    if os.path.exists(O + x): os.remove(O + x)   # kept in bak-411zzk

# ---- plain hit: three scratches in place of the blade (kinds 6 + 7)
b = rd("afx_buf.gd")
b = rsub(b, r"\t\} else if \(kind == 6\) \{.*?(?=\t\}\n\telse if \(kind == 11\))", '''	} else if (kind == 6) { // 411zzk: the plain hit = three thin scratches that spread, torn at the tail, a soft dark copy behind each
		p = mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * p; p.y *= flip; p.x *= way;
		vec2 dir = normalize(vec2(0.62, -1.0)); vec2 s = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
		float v = 0.0; float g = 0.0; float dk = 0.0; float heat = 0.0;
		for (int i = 0; i < 3; i++) {
			float k = float(i) - 1.0; float t = h - float(i) * 0.014;
			float x = (s.x + 0.08 * k) / (k == 0.0 ? 0.66 : 0.52); float q = (x + 1.0) * 0.5;
			float y = s.y + 0.05 - k * 0.205 * mix(0.50, 1.45, clamp(q, 0.0, 1.0)) - 0.075 * (1.0 - x * x);
			float head = smoothstep(0.0, 0.055, t) * 1.02; float tail = smoothstep(0.085, 0.235, t) * 1.02;
			float inq = step(tail, q) * step(q, head) * step(0.0, t);
			float w = 0.0805 * pow(clamp(q, 0.0, 1.0), 0.62) * pow(clamp(1.0 - q, 0.0, 1.0), 0.42) * (1.0 - 0.55 * smoothstep(0.09, 0.235, t)) * min(1.0, smoothstep(0.0, 0.30, head - q) + step(1.0, head));
			float tear = (vn(vec2(q * 9.0 + seed, y * 60.0)) - 0.5) * 0.5 * (1.0 - q);
			float one = (1.0 - smoothstep(w * 0.55, w + 0.004, abs(y) + tear * w)) * inq;
			v = max(v, one); heat = max(heat, one * (1.05 - 0.55 * abs(y) / max(w, 0.002) - t * 1.3));
			g = max(g, exp(-pow(y / (w + 0.05), 2.0)) * inq * 0.42 * smoothstep(0.0, 0.2, q) * smoothstep(1.0, 0.8, q));
			dk = max(dk, exp(-pow((y + 0.025) / (w * 1.15 + 0.022), 2.0)) * inq * 0.60 * smoothstep(0.0, 0.15, q) * smoothstep(1.0, 0.9, q));
		}
		c = ramp(clamp(heat, 0.0, 1.0)) * v + col * g * 0.5; a = v * 0.95; c += deep * 0.16 * dk * (1.0 - a); a = a + dk * (1.0 - a);
''')
b = rsub(b, r'\tcard\(fx, 7, false, 121, Vector2\.ONE[^\n]*\n', "")
b = sub(b, "# The blade of the plain hit (afx_hit.gd) is drawn here too (kinds 6 + 7).", "# The scratches of the plain hit (afx_hit.gd) are drawn here too (kind 6).")
b = b.replace("// blade: how it lies", "// scratches: how they lie").replace("// blade: -1 = goes upwards", "// scratches: -1 = go upwards")
# ---- flames of the heal buff: the teal of its cross, not the green of Max HP
b = sub(b, '"healHitUp": "hpbuf"', '"healHitUp": "healup"')
b = sub(b, '"hpbuf": Color("#7ee08f")', '"hpbuf": Color("#7ee08f"), "healup": Color8(70, 190, 150)')
b = sub(b, '"hpbuf": 0.09', '"hpbuf": 0.09, "healup": 0.0')
b = sub(b, 'static func color(kind: String) -> Color:\n', 'const HEALUP := [Color(0.36, 0.86, 0.60), Color(0.05, 0.36, 0.24)] # 411zzk: made brighter like the others its light turned to ice blue\nstatic func color(kind: String) -> Color:\n\tif kind == "healup": return HEALUP[0]\n')
b = sub(b, 'static func deep(kind: String) -> Color:\n', 'static func deep(kind: String) -> Color:\n\tif kind == "healup": return HEALUP[1]\n')
wr("afx_buf.gd", b)

h = rd("afx_hit.gd")
h = sub(h, "a blade of light with a torn tail goes through the body (411zc; before: white with a black edge)", "three thin scratches go through the body (411zzk; before: one blade of light)")
h = sub(h, "several hits = one slash after another", "several hits = three scratches after three scratches")
h = rsub(h, r"const BLADE := [^\n]*\n", "")
h = rsub(h, r"\tvar full: float = size \* BLADE\n.*?(?=\tvar o := )", "")
h = rsub(h, r"\tBUF\.card\(fx, 7, [^\n]*\n\tBUF\.card\(fx, 6, [^\n]*\n", '''	var fit := minf(size * 1.75, float(f["tall"]) * 1.55) * 1.12 # they end on the body, never on the HP bar
	BUF.card(fx, 6, false, 122, Vector2(fit, fit), c + fx._up() * float(f["tall"]) * 0.04, o.merged({"turn": turn, "flip": up}))
''')
h = sub(h, "\tfor i in 12: # squares", "\tfor i in 7: # squares")
wr("afx_hit.gd", h)

# ---- demo page: keys 7 + 8 = number + shake, B and H show every number and colour
d = open(R + "bak-411zzk-demo.gd", encoding="utf-8", newline="").read().replace("\r\n", "\n")
d = rsub(d, r'\tif k != "hit": fx\.tick\([^\n]*\n', "")
d = sub(d, 'const GOOD := ["armor", "heal", "atkUp", "burnHitUp", "shockHitUp", "multiUp", "cdPct", "cleanse"]', 'const GOOD := ["armor", "heal", "atkUp", "burnHitUp", "shockHitUp", "multiUp", "armorHitUp", "healHitUp", "hpUp", "cdPct", "cleanse"]')
d = sub(d, "uid.values() + [foes[0]]", "uid.values() + foes")
d = sub(d, '"multiUp", "hpUp"]\n', '"multiUp", "armorHitUp", "healHitUp", "hpUp"]\n')
open(R + "g/scripts/fx411_demo.gd", "w", encoding="utf-8", newline="\n").write(d)
print("ok")
