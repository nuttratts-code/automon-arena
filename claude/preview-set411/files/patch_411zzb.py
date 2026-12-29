# set 411zzb: new shapes for the lightning. Form 1 ball, form 2 the old strike from the sky, form 3 three balls + strike + burst (starts 0.70 s
# before the hit, everything else 0.36). bak-411zza + bak-411zza-demo.gd + afx_bolt.zzb.gd -> g
import shutil
def do(src, dst, pairs):
    s = open(src, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in pairs:
        assert s.count(a) == 1, (src, s.count(a), a[:100])
        s = s.replace(a, b)
    open(dst, "w", encoding="utf-8", newline="").write(s.replace("\n", "\r\n") if crlf else s)
UI = "g/scripts/ui/"
do("bak-411zza/attack_fx.gd", UI + "attack_fx.gd", [
 ("# 411zza: lightning forms 1 + 2\n", "# 411zza, 411zzb: the lightning forms\n"),
 ("static var violet_night := false # 411zza: the dark scene; false = blue as before (owner has not picked yet)", "static var violet_night := true # 411zzb (owner): the dark scene of the lightning is violet; false = blue as before"),
 ("const LAST := [", "const LEAD3 := 0.70         # 411zzb (owner d): lightning form 3 starts this long before the hit, its balls go round first\nconst LAST := ["),
 ("\t\tm.set_shader_parameter(\"solid\", p[\"solid\"] if k in [0, 5]", "\t\tm.set_shader_parameter(\"solid\", p[\"solid\"] if k in [0, 5]"),
 ("const NIGHT_V := ", "static func lead(lv: int, kind: String) -> float: return LEAD3 if lv == 3 and kind == \"bolt\" else LEAD\nconst NIGHT_V := "),
 ("\t_wear()\n\tFIRE.mats(self)\n", "\tBOLT.mats(self)\n\t_wear()\n\tFIRE.mats(self)\n"),
 ("\tFIRE.SWIRL.warm(self) # 411zm\n", "\tFIRE.SWIRL.warm(self) # 411zm\n\tBOLT.warm(self) # 411zzb\n"),
 ("\tRAY = p[\"ray\"]\n", "\tRAY = p[\"ray\"]\n\tBOLT.wear(self)\n"),
 ("lv: int, run: bool = true, kind: String = \"bolt\") -> void:\n", "lv: int, run: bool = true, kind: String = \"bolt\", ahead: float = -1.0) -> void: # ahead = s until the hit, -1 = as long as this kind needs\n"),
 ("\tif lv >= 2:\n\t\tvar n := 0\n", "\tif ahead < 0.0: ahead = lead(lv, kind)\n\tif lv >= 2:\n\t\tvar n := 0\n"),
 ("\"big\": lv >= 2, \"t\": 0.0,", "\"big\": lv >= 2, \"t\": LEAD - ahead, \"wait\": false,"),
 ("\tif run:\n\t\tfor f in hits: # 411za: a big strike of the same creature takes over its way\n\t\t\tif f[\"from\"] == from_id and f[\"g\"] == group: f[\"run\"] = null\n\t\tlive[-1][\"run\"] = _plan_run(group, from_id, v, b)\n",
  "\tif run and ahead > LEAD + 0.001: live[-1][\"wait\"] = true # 411zzb: a long start does not move the attacker earlier than any other strike\n\telif run: _set_out(live[-1], v, b)\n\n"
  "func _set_out(f: Dictionary, v: Dictionary, b: Rect2) -> void:\n\tf[\"wait\"] = false\n\tfor o in hits: # 411za: a big strike of the same creature takes over its way\n\t\tif o[\"from\"] == f[\"from\"] and o[\"g\"] == f[\"g\"]: o[\"run\"] = null\n\tf[\"run\"] = _plan_run(f[\"g\"], f[\"from\"], v, b)\n"),
 ("\tfor f in live: # the newest strike of an attacker moves it\n", "\tfor f in live:\n\t\tif f[\"wait\"] and float(f[\"t\"]) >= 0.0:\n\t\t\tvar v: Variant = stage.unit(f[\"g\"], f[\"to\"])\n\t\t\tif v != null and is_instance_valid(v[\"spr\"]): _set_out(f, v, body(v[\"spr\"]))\n\tfor f in live: # the newest strike of an attacker moves it\n"),
 ("\t\t\t\tif f[\"lv\"] == 2: BOLT.cage(self, f, v, h) # 411zza\n", "\t\t\t\tif f[\"lv\"] == 3: # 411zzb\n\t\t\t\t\tBOLT.orbs(self, f, v, h)\n\t\t\t\t\tBOLT.sky(self, f, v, h)\n"),
 ("# 411zza: the bolt of form 1", "# 411zzb: the ball of form 1"),
 ("static func _dark_of(f: Dictionary, h: float) -> float: return _dark_at(", "static func _dark_of(f: Dictionary, h: float) -> float:\n\tif f[\"kind\"] == \"bolt\" and int(f[\"lv\"]) == 3 and h < 0.0: return PRE * smoothstep(-LEAD3, -0.34, h) # 411zzb: dark while the balls go round\n\treturn _dark_at("),
 ("\tvar k := smoothstep(-LEAD, -0.10, h)\n", "\tvar k := smoothstep(-LEAD, -0.10, h) if f[\"lv\"] != 3 else smoothstep(-LEAD3, -0.40, h)\n"),
 ("int((h + LEAD) / STEP)", "int((h + LEAD3) / STEP)"),
 ("\t\tif lv == 2: BOLT.burst2(self, f, v, h)\n", "\t\tif lv == 3: BOLT.burst3(self, f, v, h) # 411zzb\n"),
 ("\t# bolts (411zza: form 3 only, form 2 = the cage)\n\tif full and step < 2:", "\t# bolts of form 2, as before 411zza. 411zzb: those of form 3 come earlier = BOLT.sky()\n\tif step < 2 and (not full or BOLT.lines == 4):"),
 ("\t\tfor i in (4 if full else 2):\n\t\t\tvar x: float = ([-4.6, -2.3, 0.3, 3.2] if full else [-2.0, 1.1])[i]", "\t\tfor i in (0 if full else 2):\n\t\t\tvar x: float = [-2.0, 1.1][i]"),
 ("(0.32 if i != 2 else 0.44) * (1.0 if full else 0.8) * (1.0 - 0.35 * step)", "0.32 * 0.8 * (1.0 - 0.35 * step)"),
 ("\tif full and h >= 0.028 and h < 0.135:", "\tif not full and h >= 0.028 and h < 0.135:"),
 ("var w := 0.74 * (1.0 if full else 0.62) * (1.0 - q * 0.62)", "var w := 0.74 * 0.62 * (1.0 - q * 0.62)"),
 ("[\"u4\", \"g1\", \"b1\", \"u1\", \"u2\", \"g3\", \"g4\", \"u3\", \"u7\", \"u0\", \"u6\", \"tu\", \"b1a\",", "[\"u4\", \"g1\", \"b1\", \"u1\", \"u2\", \"g3\", \"g4\", \"u3\", \"u7\", \"u0\", \"u6\", \"tu\", \"oa\", \"b1a\","),
 ("\t_put(_air, [1, ", "\t_put(_air, [\"ob\", 1, "),
])
s = open("bak-411zza/battle_view.gd", encoding="utf-8", newline="").read(); nl = "\r\n" if "\r\n" in s else "\n"; s = s.replace("\r\n", "\n")
a = s.index("\t\t# every event of one beat has the same time: look at the whole beat"); b = s.index("\t\tvar lv := clampi(int(a[\"level\"]), 1, 3) # set 411d")
s = s[:a] + "\t\tvar beat := _fx_beat(e, a, _fx_i - 1)\n\t\tvar also: Dictionary = beat[0]\n\t\tvar puts: Dictionary = beat[1]\n" + s[b:]
for x, y in [
 ("\t_fx_i = 0\n", "\t_fx_i = 0\n\t_fx_j = 0\n\t_fx_done = {}\n"),
 ("\t_fx_i = events.size()\n", "\t_fx_i = events.size()\n\t_fx_j = _fx_i\n"),
 ("var _fx_i := 0 # next", "var _fx_j := 0 # set 411zzb: the same for lightning form 3, which starts earlier (AFX.LEAD3)\nvar _fx_done := {} # events whose strike has started that way\nvar _fx_i := 0 # next"),
 ("\tvar back := {}\n\tvar plain := [] # 411za", "\t_fx_early()\n\tvar back := {}\n\tvar plain := [] # 411za"),
 ("\t\tif puts.has(int(e[\"target\"])): afx.hit(", "\t\tif puts.has(int(e[\"target\"])) and not _fx_done.has(_fx_i - 1): afx.hit("),
 ("if f[\"big\"] and f[\"to\"] == id: big = true", "if f[\"big\"] and f[\"to\"] == id and float(f[\"t\"]) >= 0.0: big = true # 411zzb: not while its balls still go round"),
 ("# set 411za (owner T2): several hits", '''# what the attack of event i does: [target -> how often it is hit, target -> what is put on it]
func _fx_beat(e: Dictionary, a: Dictionary, i: int) -> Array:
	# every event of one beat has the same time: look at the whole beat for the others an attack hits
	var also := {} # an attack that hits several: the others get the form 1 strike
	var puts := {} # set 411v (owner B1): target -> what this attack puts on it; nothing put on = no big strike, whatever the tribe
	var j := i
	while j > 0 and float(events[j - 1]["t"]) >= float(e["t"]) - 1.0: j -= 1
	while j < events.size() and float(events[j]["t"]) <= float(e["t"]) + 1.0:
		var x: Dictionary = events[j]
		if x["k"] == "dmg" and str(x.get("why")) == "hit" and x.get("from") != null and int(x["from"]) == int(e["who"]):
			also[int(x["to"])] = int(also.get(int(x["to"]), 0)) + 1
		if (x["k"] == "burn" or x["k"] == "shock") and x.get("from") != null and int(x["from"]) == int(e["who"]):
			var kk: String = "fire" if x["k"] == "burn" else "bolt"
			if not puts.has(int(x["to"])) or kk == AFX_KIND.get(str(_char_of(a).get("tribe"))): puts[int(x["to"])] = kk
		j += 1
	return [also, puts]

# set 411zzb (owner d): lightning form 3 starts LEAD3 s before its event, every other strike LEAD s
func _fx_early() -> void:
	while _fx_j < events.size() and float(events[_fx_j]["t"]) <= clock + AFX.LEAD3 * 1000.0:
		var i := _fx_j
		var e: Dictionary = events[i]
		_fx_j += 1
		if i < _fx_i or e["k"] != "set" or e.get("target") == null: continue
		var a: Variant = units.get(int(e["who"]))
		if a == null or int(a["level"]) < 3 or _fx_beat(e, a, i)[1].get(int(e["target"])) != "bolt": continue
		_fx_done[i] = true
		afx.hit("battle", int(e["who"]), int(e["target"]), 3, true, "bolt", maxf(0.0, (float(e["t"]) - clock) / 1000.0))

# set 411za (owner T2): several hits'''),
]:
    assert s.count(x) == 1, (s.count(x), x[:90])
    s = s.replace(x, y)
open(UI + "battle_view.gd", "w", encoding="utf-8", newline="").write(s.replace("\n", nl))
shutil.copy("afx_bolt.zzb.gd", UI + "afx_bolt.gd")
do("bak-411zza-demo.gd", "g/scripts/fx411_demo.gd", [
 ("\tawait get_tree().create_timer(AFX.LEAD).timeout\n\tif fx == null: return\n\tfx.jerk(\"battle\", to, 1.0) # 411x\n", "\tawait get_tree().create_timer(AFX.lead(lv, kind)).timeout\n\tif fx == null: return\n\tfx.jerk(\"battle\", to, 1.0) # 411x\n"),
 ("\tif kind == \"bolt\": # 411zza: the other yellow, form 1 2 3 in turn\n\t\tif step > 0: AFX.look = 3 - AFX.look\n\t\t_text()\n\t\tauto = 0.0\n\t\tstrike(n % 3 + 1)\n", "\tif kind == \"bolt\": # 411zzb: form 3 with one bolt from the sky / with four\n\t\tif step > 0: AFX.BOLT.lines = 5 - AFX.BOLT.lines\n\t\t_text()\n\t\tauto = 0.0\n\t\tstrike(3)\n"),
 ("\t\tKEY_N: # 411zza: the dark scene of the lightning, blue / violet\n\t\t\tAFX.violet_night = not AFX.violet_night\n\t\t\t_text()\n", ""),
 ("\"สายฟ้า %s (V สลับ)   ·   ฉากมืด %s (N สลับ)\\n\" % [[\"เดิม\", \"A1 เหลือง + ขอบม่วง\", \"A2 เหลืองล้วน\"][AFX.look], \"ม่วง\" if AFX.violet_night else \"น้ำเงินเดิม\"]", "\"สายฟ้าร่าง 3: %s   ·   V สลับแบบ (แล้วยิงให้ดู) · C ยิงแบบเดิมซ้ำ\\n\" % (\"ฟ้าผ่าเส้นหนาเส้นเดียว\" if AFX.BOLT.lines == 1 else \"ฟ้าผ่า 4 เส้น\")"),
])
# the still script: starts a strike as early as its kind needs, 4th argument = 1 or 4 bolts for form 3
do("g/out/chk411zza.gd", "g/out/chk411zzb.gd", [
 ("\tAFX.look = int(A[3])\n\tAFX.violet_night = A[4] == \"1\"\n", "\tAFX.BOLT.lines = int(A[3])\n"),
 ("\tvar was := -float(AFX.LEAD)\n", "\tvar was := -float(AFX.LEAD3)\n"),
 ("float(todo[0][6]) - AFX.LEAD <= h:", "float(todo[0][6]) - (AFX.LEAD if todo[0][5] in [\"tick\", \"plain\"] else AFX.lead(todo[0][4], todo[0][5])) <= h:"),
 ("var at: float = float(e[6]) - AFX.LEAD\n", "var at: float = float(e[6]) - (AFX.LEAD if e[5] in [\"tick\", \"plain\"] else AFX.lead(e[4], e[5]))\n"),
])
print("ok")
