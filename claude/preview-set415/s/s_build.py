# set 415s = 415r part 1: debuff pictures + a fight opens in beats (tribe, food, skills at the start, fight). On top of 415p.
# usage: python -I s_build.py <game root>   (then --import once: new px12s_hpcut.png). Backup: s339zzf/bak-415s-scripts
import sys, colorsys
from PIL import Image
root = sys.argv[1]
assert "s339zzf" in root or "s415s" in root, "only the sample"
def sub(name, pairs):
    p = root + "/scripts/ui/" + name
    s = open(p, encoding="utf-8", newline="").read()
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:70])
        s = s.replace(a, b)
    open(p, "w", encoding="utf-8", newline="").write(s)
def sub_all(name, a, b, n):
    p = root + "/scripts/ui/" + name
    s = open(p, encoding="utf-8", newline="").read()
    assert s.count(a) == n, (name, s.count(a), a[:70])
    open(p, "w", encoding="utf-8", newline="").write(s.replace(a, b))

# ---- pictures (picked 415q B2 C2 E1, 415r C3) ----
sub("afx_buf.gd", [
    ('"cdPct": "cool", "cleanse": "clean"}', '"cdPct": "cool", "cleanse": "clean", "hpCut": "hpcut", "cdSlowPct": "slow", "freeze": "slow", "stun": "slow", "silence": "slow"}'),
    ('static func color(kind: String) -> Color:\n', '''# 415s (owner): a debuff that is the opposite of a buff = the buff's own picture backwards, opposite colour: max HP cut = the heal in dark red,
# slower / stun / cooldown stop / no skills = the cooldown bands in dull grey. [colour, deep, brightest tone instead of white]
const BACK := {"hpcut": [Color(0.86, 0.07, 0.13), Color(0.24, 0.0, 0.03), 1.0], "slow": [Color(0.44, 0.48, 0.58), Color(0.07, 0.08, 0.14), 0.74]}
static func top(kind: String) -> float: return BACK[kind][2] if BACK.has(kind) else 1.0
static func color(kind: String) -> Color:
	if BACK.has(kind): return BACK[kind][0]
'''),
    ('static func deep(kind: String) -> Color:\n', 'static func deep(kind: String) -> Color:\n\tif BACK.has(kind): return BACK[kind][1]\n'),
    ('"way": 1.0 if int(v["side"]) == 0 else -1.0})', '"way": (1.0 if int(v["side"]) == 0 else -1.0) * (-1.0 if BACK.has(kind) else 1.0)})'),
    # the heal backwards: the ring goes from the head to the feet, the light flows out of the body
    ('\t\tif f["kind"] in ["heal", "clean"]:', '\t\tif f["kind"] == "hpcut":\n\t\t\th = LAST - h\n\t\t\to["h"] = h\n\t\tif f["kind"] in ["heal", "clean", "hpcut"]:'),
    ('\tvar h: float = f["t"]\n\tvar px := minf(float(f["px"]), 0.05)\n\tvar end_', '\tvar h: float = LAST - float(f["t"]) if f["kind"] == "hpcut" else float(f["t"])\n\tvar px := minf(float(f["px"]), 0.05)\n\tvar end_'),
    # the squares of a buff climb, those of a debuff sink
    ('"h": o["h"], "seed": float(int(o["seed"]) % 97), "body": b, "px": px,', '"top": o.get("top", 1.0), "h": RISE_END - float(o["h"]) if o.get("back", false) else o["h"], "seed": float(int(o["seed"]) % 97), "body": b, "px": px,'),
    ('"body": Vector2(rx, tall), "fade": left(f)}', '"body": Vector2(rx, tall), "fade": left(f), "back": f["kind"] == "slow", "top": top(f["kind"])}'),
    ('\t\tvar c := Color.WHITE.lerp(o["col"], smoothstep(0.1, 0.5, q)).lerp(o["deep"], smoothstep(0.75, 1.0, q) * (0.0 if heal else 1.0))', '\t\tvar c := (Color.WHITE * float(o["top"])).lerp(o["col"], smoothstep(0.1, 0.5, q)).lerp(o["deep"], smoothstep(0.75, 1.0, q) * (0.0 if heal else 1.0))'),
    ('var set_ := {"kind": kind, ', 'var set_ := {"kind": kind, "top": o.get("top", 1.0), '),
    ('uniform float flip = 1.0;   // scratches: -1 = go upwards\n', 'uniform float flip = 1.0;   // scratches: -1 = go upwards\nuniform float top = 1.0;    // 415s: the brightest tone, 1 = white\n'),
    ('uniform float tilt = 0.24;\nvarying', 'uniform float tilt = 0.24;\nuniform float top = 1.0;\nvarying'),
])
sub_all("afx_buf.gd", "return mix(c, vec3(1.0), smoothstep(0.50, 0.92, x)); }", "return mix(c, vec3(top), smoothstep(0.50, 0.92, x)); }", 2)
sub("dmg_num.gd", [('"+hpUp": "hp"}', '"+hpUp": "hp", "hpCut": "hpcut"}')])
r = root + "/data/ui_icons/"
im = Image.open(r + "px12s_hp.png").convert("RGBA")   # the heart of "max HP" in red, same dots, only the hue
for y in range(im.height):
    for x in range(im.width):
        R, G, B, A = im.getpixel((x, y))
        h, s, v = colorsys.rgb_to_hsv(R / 255, G / 255, B / 255)
        if A and s > 0.15: im.putpixel((x, y), tuple(round(c * 255) for c in colorsys.hsv_to_rgb(0.985, s, v)) + (A,))
im.save(r + "px12s_hpcut.png")

# ---- the opening in beats (415r E2 F1 D2) ----
sub("battle_view.gd", [
    ('\tvar bare: bool = e["k"] in ["cdPct", "cleanse"]\n', '\tvar bare: bool = e["k"] in ["cdPct", "cleanse"] or (e["k"] == "buff" and str(e.get("what")) in ["cdSlowPct", "freeze", "stun", "silence"]) # 415s\n'),
    ('if e["k"] == "buff" else str(e["k"])\n\tif not AFX', 'if e["k"] == "buff" else ("hpCut" if e["k"] == "maxhp" else str(e["k"]))\n\tif not AFX'),
    ('\t_num(int(e["to"]), float(e["amount"]), "+" + what)\n', '\t_num(int(e["to"]), float(e["amount"]), "hpCut" if what == "hpCut" else "+" + what) # 415s: something lost = white number\n'),
    ('"cdPct", "cleanse"]: _good(e)', '"cdPct", "cleanse", "maxhp"]: _good(e)'),
    ('\tevents = res["events"]\n\tidx = 0\n', '\tevents = _opening(res["events"])\n\tidx = 0\n\t_beat_on = false\n\t_beat_end = -1\n'),
    ('\tclock += ms\n\t_fx_ahead()\n', '\tif _open_step(ms / 1000.0 / maxf(speed, 0.01)): # 415s: the clock stands at 0.0 until the beats are over\n\t\ttime_changed.emit(clock)\n\t\treturn\n\tclock += ms\n\t_fx_ahead()\n'),
    ('# set 411b sample: the number of a hit, x8', '''# 415s (owner E2 F1 D2): a fight opens in beats, one after the other, both sides together: tribes, foods, skills at the start; then the clock runs.
# Each beat waits until its pictures are over; without a picture it does not wait. x8 x16 have no pictures = no beats.
const BEAT_MAX := 3.0  # real s: a beat never lasts longer, whatever happens to its pictures
var _beats: Array = [] # where in events the beats still to come end
var _beat_end := -1    # the running beat ends here, -1 = no opening
var _beat_on := false
var _beat_t := 0.0
func _open_step(dt: float) -> bool: # true = the opening is still going on
	if _beats.is_empty() and not _beat_on: return false
	if stage == null or not is_inside_tree() or speed >= 8.0: # all at once, by the usual way
		_beats = []
		_beat_on = false
		_beat_end = -1
		return false
	_fx_make()
	afx.rate = speed
	if _beat_on:
		_beat_t += minf(dt, 0.1)
		if _beat_t < BEAT_MAX and (_pictures() or _beat_t < AFX.BUF.LAST / (speed * AFX.BUF.speed(speed))): return true # at least as long as a buff's picture: the total of burn / shock jumps after its light
		_beat_on = false
	while not _beats.is_empty():
		_beat_end = _beats.pop_front()
		_fx_ahead()
		while idx < _beat_end:
			apply(events[idx])
			idx += 1
		if flog != null: flog.flush()
		if _pictures():
			_beat_on = true
			_beat_t = 0.0
			return true
	_beat_end = -1
	return false

func _pictures() -> bool:
	return not (afx.bufs.is_empty() and afx.live.is_empty() and afx.hits.is_empty() and afx.revs.is_empty() and afx.falls.is_empty())

func _fx_due(i: int, lead: float) -> bool: # during a beat only what belongs to it (or came before)
	return i < events.size() and (i < _beat_end if _beat_end >= 0 else float(events[i]["t"]) <= clock + lead * 1000.0)

# the events of time 0 in the order of the beats (a copy, the result stays as it is). In a list that has this order already nothing moves
const HURTS := ["cdSlowPct", "freeze", "stun", "silence"]
func _opening(list: Array) -> Array:
	_beats = []
	var n := 0
	while n < list.size() and float(list[n]["t"]) <= 0.0: n += 1
	var fed := {} # creatures that get a shield from a food: their food debuffs wait for it (owner D2)
	for i in n:
		if list[i]["k"] == "armor" and _src(list[i]) == "rune": fed[int(list[i]["to"])] = true
	var g := [[], [], [], [], []] # at once · tribes · foods · food debuffs that wait · skills
	var on := {} # creature -> the beats something happens to it in
	var stats := []
	for i in n:
		var e: Dictionary = list[i]
		if e["k"] == "stat":
			stats.append(e)
			continue
		var b := 4
		if e["k"] in ["start", "phase", "cdl"] or e.has("r"): b = 0
		elif e["k"] == "revive": b = 4 # by a tribe too: it answers a fall
		elif _src(e) == "tribe" or str(e.get("why")) == "tribe": b = 1
		elif _src(e) == "rune" or (e["k"] == "proc" and e.get("si") == null):
			b = 3 if e.get("to") != null and fed.has(int(e["to"])) and (e["k"] == "maxhp" or str(e.get("what")) in HURTS) else 2
		g[b].append(e)
		if e.get("to") != null: on.get_or_add(int(e["to"]), {})[b] = true
	for e in stats: # the values under a creature change with the beat that changed them
		var at: Array = on.get(int(e["to"]), {}).keys().filter(func(x: int) -> bool: return x >= 2)
		at.sort()
		if at.is_empty(): at = [0]
		for b in at:
			var c: Dictionary = e
			if b != at[-1]:
				c = e.duplicate()
				c["s"] = (e["s"] as Dictionary).duplicate()
				for k in ["maxHp", "cdMs", "cdMult"]: (c["s"] as Dictionary).erase(k)
			g[b].append(c)
	var out := []
	for b in g.size():
		if g[b].is_empty(): continue
		out.append_array(g[b])
		_beats.append(out.size())
	if _beats.size() < 2: _beats = []
	_set_hp(list, out, n)
	out.append_array(list.slice(n))
	return out

static func _src(e: Dictionary) -> String:
	return str((e["d"] as Dictionary).get("src", "")) if e.get("d") is Dictionary else ""

# a max HP cut carries the life after it: in another order that is counted again
func _set_hp(was: Array, now: Array, n: int) -> void:
	var a := []
	var b := []
	for i in n:
		if was[i]["k"] == "maxhp" or str(was[i].get("what")) == "hpUp": a.append(was[i])
	for i in now.size():
		if now[i]["k"] == "maxhp" or str(now[i].get("what")) == "hpUp": b.append(i)
	var moved := false
	for i in b.size(): moved = moved or not is_same(now[b[i]], a[i])
	if not moved: return
	var full := {} # every change is a plain plus or minus, so the last one ends where the fight ends
	for e in was[0].get("units", []): full[int(e["uid"])] = float(e["maxHp"])
	for i in now.size():
		var e: Dictionary = now[i]
		if e["k"] == "buff" and str(e.get("what")) == "hpUp": full[int(e["to"])] += float(e["amount"])
		if e["k"] != "maxhp": continue
		var to := int(e["to"])
		full[to] -= float(e["amount"])
		var c := e.duplicate()
		c["maxHp"] = full[to]
		c["hp"] = full[to]
		now[i] = c

# set 411b sample: the number of a hit, x8'''),
    ('\twhile _fx_i < events.size() and float(events[_fx_i]["t"]) <= clock + AFX.LEAD * 1000.0:\n', '\twhile _fx_due(_fx_i, AFX.LEAD):\n'),
    ('\twhile _fx_j < events.size() and float(events[_fx_j]["t"]) <= clock + AFX.LEAD3 * 1000.0:\n', '\twhile _fx_due(_fx_j, AFX.LEAD3):\n'),
    ('\t_fx_i = events.size()\n\t_fx_j = _fx_i\n', '\t_fx_i = events.size()\n\t_fx_j = _fx_i\n\t_beats = []\n\t_beat_on = false\n\t_beat_end = -1\n'),
])
print("built")
