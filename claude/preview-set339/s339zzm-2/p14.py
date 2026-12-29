# set 339zzm-2 patch: python p14.py <game root>
# Reads the *.bak-s339zzm2 copies (the game as 339zzm + 403b left it) and writes the patched files, so it can run again.
# Undo = put the copies back.
import sys, pathlib

root = pathlib.Path(sys.argv[1])


def patch(rel, pairs):
    p = root / rel
    raw = (root / (rel + ".bak-s339zzm2")).read_bytes().decode("utf-8")
    crlf = "\r\n" in raw
    s = raw.replace("\r\n", "\n")
    for old, new in pairs:
        n = s.count(old)
        if n != 1:
            sys.exit("%s: %d hits for: %s" % (rel, n, old[:90]))
        s = s.replace(old, new)
    p.write_bytes((s.replace("\n", "\r\n") if crlf else s).encode("utf-8"))
    print("ok", rel, len(pairs))


# ---------- A1: the merge line runs behind the stars ----------
LINE = """		if (ml_k > 0.0) {
			float near_card = 0.0;
			for (int i = 0; i < 16; i++) {
				float a = float(i) * 0.39269908;
				vec2 q = cuv + vec2(cos(a), sin(a)) * ML_W / card_size;
				near_card = max(near_card, max(texture(mask_tex, q).a, texture(frame_tex, q).a));
			}
			vec2 d = (cuv - 0.5) * 2.0 * card_size / (card_size - vec2(20.0)); // 1 = the card's edge (PAD 10)
			float tt = fract(TIME / ML_LAP - atan(d.y, d.x) / 6.2831853);
			float b = clamp(exp(-pow(tt / 0.30, 2.0)) + exp(-pow((1.0 - tt) / 0.045, 2.0)), 0.0, 1.0);
			c = mix(c, vec4(mix(ml_lo.rgb, ml_hi.rgb, b * ml_k), 1.0), smoothstep(0.3, 0.7, near_card) * (1.0 - max(m, f)));
		}
"""
UNDER = """		if (use_bg) {
			// r13 (owner L1)"""
patch("scripts/ui/card3d/card_tilt.gdshader", [
    (LINE, ""),
    (UNDER, LINE.replace("		if (ml_k > 0.0) {\n", "		if (ml_k > 0.0) { // 339zzm-2 (owner A1): under the card picture → the stars and the word on the top edge cover it\n", 1)
     .replace("c = mix(c, vec4(mix(ml_lo.rgb, ml_hi.rgb, b * ml_k), 1.0), smoothstep(0.3, 0.7, near_card) * (1.0 - max(m, f)));",
              "c += vec4(mix(ml_lo.rgb, ml_hi.rgb, b * ml_k), 1.0) * smoothstep(0.3, 0.7, near_card) * (1.0 - smoothstep(0.5, 1.0, max(m, f))) * (1.0 - c.a);") + UNDER),
])

# ---------- B1 C1: the old form stands until the light bursts ----------
patch("scripts/ui/summon_fx.gd", [
    ("""var sparks: Array = [] # [node, dir]
""", """var sparks: Array = [] # [node, dir]
var swap := Callable() # 339zzm-2 (owner B1): style 2 onto a unit that stands there: called once at the burst, gives the new form's sprite (null = the unit is gone)
"""),
    ("at_feet: Vector3, c: Color, use_style := -1) -> void: # s342s", "at_feet: Vector3, c: Color, use_style := -1, at_burst := Callable()) -> void: # s342s"),
    ("""	fx.st = use_style if use_style > 0 else style
""", """	fx.st = use_style if use_style > 0 else style
	if at_burst.is_valid(): # the old form is not touched: it stands until the burst
		fx.swap = at_burst
		fx.spr = null
"""),
    ("""	set_process(false)
	if is_instance_valid(spr):
		spr.visible = true
""", """	set_process(false)
	if is_instance_valid(spr):
		_see(true)
"""),
    ("""func _ready() -> void:
	_live.append(self)
	tall = spr.pixel_size * float(spr.texture.get_height()) if spr.texture != null else 2.0
	flash = Sprite3D.new()""", """func _see(on: bool) -> void: # 339zzm-2: a light that still runs when the fight begins must not show the prep unit there
	var g: Variant = get_parent().get("shown") if get_parent() != null else null
	spr.visible = on and (g == null or str(g) == "prep")

func _burst() -> void: # 339zzm-2: the old form goes, the new one stands there in the light
	var s: Variant = swap.call()
	swap = Callable()
	if s is Sprite3D and is_instance_valid(s):
		spr = s
		home = spr.position
		_flash_on()

func _ready() -> void:
	_live.append(self)
	if spr != null:
		tall = spr.pixel_size * float(spr.texture.get_height()) if spr.texture != null else 2.0
		_flash_on()
	_lights()

func _flash_on() -> void:
	flash = Sprite3D.new()"""),
    ("""	spr.add_child(flash)
	var fq := 0.0
""", """	spr.add_child(flash)

func _lights() -> void:
	var fq := 0.0
"""),
    ("""				sparks.append([sp, Vector3(cos(a), 0.55 + 0.35 * absf(sin(float(i) * 1.7)), sin(a) * 0.6)])
			spr.visible = false
""", """				sparks.append([sp, Vector3(cos(a), 0.55 + 0.35 * absf(sin(float(i) * 1.7)), sin(a) * 0.6)])
			if spr != null:
				spr.visible = false
"""),
    ("""	t += dt
	if not is_instance_valid(spr):
""", """	t += dt
	if swap.is_valid() and t >= TB:
		_burst()
	if not swap.is_valid() and not is_instance_valid(spr):
"""),
    ("""			var tb := 0.3
""", """			var tb := TB
"""),
    ("""const DUR := [0.0, 0.9, 1.0, 1.0]
""", """const DUR := [0.0, 0.9, 1.0, 1.0]
const TB := 0.3 # style 2: the orb bursts (board_star_fx.BURST_T)
"""),
    ("""			spr.visible = x >= tb
""", """			if is_instance_valid(spr):
				_see(x >= tb)
"""),
])

patch("scripts/ui/board_star_fx.gd", [
    ("head_at: Vector2, on_done: Callable) -> void:", "head_at: Vector2, on_done: Callable, t0 := 0.0) -> void: # t0: 339zzm-2 starts it at the burst"),
    ("""	fx.done = on_done
""", """	fx.done = on_done
	fx.t = t0
"""),
])

patch("scripts/ui/prep.gd", [
    ("""var _star_hold := {} # s342zh""", """var _old_lv := {} # 339zzm-2 (owner B1 C1): uid of a board unit whose level went up where it stands → what it still shows until the light bursts: {lv: shown, to: real, k: cell, st: stage, until: ms, tex: the new form's picture, kept loaded}
const OLD_LV_MS := 4000 # the light never came (its nodes were freed): the next render shows the real form
var _star_hold := {} # s342zh"""),
    # the stage: old form + old chips while the light is on its way
    ("""	var keep := _e2_same("stage", sig) and _stage_intact(st, list)
	if not keep:
		st.set_units("prep", list)
""", """	var stale := _old_lv_step(st, list)
	var keep := _e2_same("stage", sig) and _stage_intact(st, list) and not stale
	var look := list # as shown: a unit that waits for its light keeps its old level (the key above holds the real one → no rebuild meanwhile)
	if not keep:
		st.set_units("prep", list)
		if not _old_lv.is_empty():
			look = list.map(func(x: Dictionary) -> Dictionary: return _as_shown(x))
			for i in list.size():
				if int(look[i]["level"]) != int(list[i]["level"]): # the new form was built just now = its picture + shadow are ready for the burst
					var nv: Dictionary = st.unit("prep", list[i]["id"])
					_old_lv[float(list[i]["uid"])]["tex"] = nv["spr"].texture
					_drawn_rect(nv["spr"])
					st.add_unit("prep", look[i])
"""),
    ("""			if old == null and _merge_wait.has(float(it["uid"])):
""", """			var came: bool = old != null and int(it["level"]) > int(old[0]) and not _old_lv.has(float(it["uid"])) # 339zzm-2: the result left the rest slot for a tile = it comes in with the light too
			if (old == null or came) and _merge_wait.has(float(it["uid"])):
"""),
    ("""			elif int(it["level"]) > int(old[0]):
				_star_hold[float(it["uid"])] = true # s342zh: its new stars wait for the merge light
				_later(float(it["uid"]), _level_up.bind(it))
""", """			elif int(it["level"]) > int(old[0]):
				_later(float(it["uid"]), _level_up.bind(it))
"""),
    ("""	if not keep:
		_unit_chips(list)
	for id in hid:""", """	if not keep:
		_unit_chips(look)
	for id in hid:"""),
    ("""# r4r E2: the stage still holds exactly these prep units with live sprites (else rebuild)
""", """# 339zzm-2: which board units still show their old level. true = one stopped waiting without its light (moved, sold, another run, too late) → rebuild
func _old_lv_step(st: Node3D, list: Array) -> bool:
	var now := Time.get_ticks_msec()
	var here := {}
	for it in list:
		var uid := float(it["uid"])
		here[uid] = it
		var old: Variant = (_board_uids as Dictionary).get(it["uid"]) if _board_uids is Dictionary else null
		if old != null and int(it["level"]) > int(old[0]) and int(it["row"]) == int(old[1]) and int(it["lane"]) == int(old[2]):
			var lv := int(_old_lv[uid]["lv"]) if _old_lv.has(uid) else int(old[0]) # a second merge before the first light: still the oldest form
			_old_lv[uid] = {"lv": lv, "to": int(it["level"]), "k": str(it["id"]), "st": st.get_instance_id(), "until": now + OLD_LV_MS}
	var stale := false
	for uid in _old_lv.keys():
		var e: Dictionary = _old_lv[uid]
		var it: Variant = here.get(uid)
		if it == null or str(it["id"]) != str(e["k"]) or int(it["level"]) != int(e["to"]) or int(e["st"]) != st.get_instance_id() or now > int(e["until"]):
			_old_lv.erase(uid)
			stale = true
	return stale

func _as_shown(it: Dictionary) -> Dictionary:
	var e: Variant = _old_lv.get(float(it["uid"]))
	if e == null:
		return it
	var o := it.duplicate()
	o["level"] = int(e["lv"])
	return o

# the unit turns into its new form now: sprite, shadow, ring, chips, tap box
func _form_set(it: Dictionary) -> void:
	var uid := float(it["uid"])
	var st: Node3D = app.stage
	if int(_old_lv[uid]["to"]) > int(it["level"]): # a second merge is on its way: this level until then
		_old_lv[uid]["lv"] = int(it["level"])
	else:
		_old_lv.erase(uid)
	st.add_unit("prep", it)
	st.outline("prep", it["id"], sel != null and sel.has("uid") and float(sel["uid"]) == uid)
	st.shade("prep", it["id"], cells[it["id"]].hi < 0)
	for nm in ["Chips_", "Stars_"]:
		var ch := unit_chips.get_node_or_null(nm + str(it["id"])) if unit_chips != null else null
		if ch != null:
			unit_chips.remove_child(ch)
			ch.queue_free()
	_unit_chip_row(it)
	_chips_place()
	_snap_unit(_ref_of(it))
	_place_cells_later.call_deferred()

func _ref_of(it: Dictionary) -> Dictionary:
	return {"at": "xslot"} if str(it["id"]) == "x" else {"at": "board", "row": float(it["row"]), "lane": float(it["lane"])}

func _form_burst(it: Dictionary) -> Variant: # summon_fx at the burst → the new sprite, null when the unit is not there any more
	var uid := float(it["uid"])
	if not _old_lv.has(uid) or app.stage == null:
		return null
	_star_hold[uid] = true # s342zh: its new stars wait for the star effect
	_form_set(it)
	_star_fx(it, STAR_FX.BURST_T)
	return app.stage.unit("prep", it["id"])["spr"]

func _show_stars(uid: float) -> void: # the star row of this unit, wherever it stands by now
	_star_hold.erase(uid)
	var at: Variant = (_board_uids as Dictionary).get(uid) if _board_uids is Dictionary else null
	if at == null or unit_chips == null:
		return
	var row := unit_chips.get_node_or_null("Stars_" + ("x" if int(at[1]) < 0 else "b_%d_%d" % [int(at[1]), int(at[2])])) as Control
	if row != null:
		row.visible = true

# r4r E2: the stage still holds exactly these prep units with live sprites (else rebuild)
"""),
    # the result of a bench merge: nothing of it may show in the fight
    ("""	var v: Variant = app.stage.unit("prep", it["id"])
	if v is Dictionary:
		for n in ["shadow", "ring"]:
			if v.get(n) != null and is_instance_valid(v[n]):
				v[n].visible = true
""", """	var v: Variant = app.stage.unit("prep", it["id"])
	var here: bool = app.stage.shown == "prep"
	if v is Dictionary:
		for n in ["shadow", "ring"]:
			if v.get(n) != null and is_instance_valid(v[n]):
				v[n].visible = here
"""),
    ("""		ch.visible = true
	_star_fx(it) # s342zh""", """		ch.visible = true
	if not here: # 339zzm-2: the fight began while the copies flew → no light, show_group brings the unit back
		_show_stars(float(it["uid"]))
		return
	_star_fx(it) # s342zh"""),
    ("""func _level_up(it: Dictionary) -> void:
	_star_fx(it)
	_summon(it, 2)
""", """# 339zzm-2 (owner B1 C1): the old form stands on; at the burst _form_burst puts the new one there
func _level_up(it: Dictionary) -> void:
	if app.stage == null or not _old_lv.has(float(it["uid"])): # moved, sold, another run: it shows its real form already
		return
	if app.stage.shown != "prep": # the fight began while the copies flew
		_form_set(it)
		return
	_summon(it, 2, _form_burst.bind(it))
"""),
    ("func _star_fx(it: Dictionary) -> void:", "func _star_fx(it: Dictionary, t0 := 0.0) -> void:"),
    ("""st.on_screen(top) - o, func() -> void:
		_star_hold.erase(uid)
		var row := unit_chips.get_node_or_null("Stars_" + id) as Control if unit_chips != null else null
		if row != null:
			row.visible = true)
""", """st.on_screen(top) - o, _show_stars.bind(uid), t0)
"""),
    ("""	_star_hold[float(it["uid"])] = true
	var row_n := unit_chips.get_node_or_null("Stars_" + str(it["id"])) as Control
	if row_n != null:
		row_n.visible = false
	_level_up(it)
""", """	_old_lv[float(it["uid"])] = {"lv": int(it["level"]) - 1, "to": int(it["level"]), "k": str(it["id"]), "st": app.stage.get_instance_id(), "until": Time.get_ticks_msec() + OLD_LV_MS}
	_level_up(it)
"""),
    ("""func _summon(it: Dictionary, use_style := -1) -> void:""", """func _summon(it: Dictionary, use_style := -1, at_burst := Callable()) -> void:"""),
    ("""TH.c(sp[1]), use_style)

func _summon_test""", """TH.c(sp[1]), use_style, at_burst)

func _summon_test"""),
    # one unit's entry of the "where was it, how did it look" list → also after the burst
    ("""		var u: Variant = unit_at(ref)
		if u != null:
			_pos_uid[float(u["uid"])] = {"id": str(u["id"]), "lv": int(u["level"]), "r": _pic_rect(ref), "k": _key(ref)} # k: s342zg
			if ref["at"] == "board" or ref["at"] == "xslot": # its sprite frame now, so the flying copy starts exactly as it looked
				var v: Variant = app.stage.unit("prep", _key(ref))
				if v is Dictionary and v.get("spr") is Sprite3D:
					var spr: Sprite3D = v["spr"]
					var fw := spr.texture.get_width() / maxi(1, spr.hframes)
					var at := AtlasTexture.new()
					at.atlas = spr.texture
					at.region = Rect2(fw * (spr.frame % maxi(1, spr.hframes)), 0, fw, spr.texture.get_height() / maxi(1, spr.vframes))
					_pos_uid[float(u["uid"])]["tex"] = at
					_pos_uid[float(u["uid"])]["flip"] = spr.flip_h
					_pos_uid[float(u["uid"])]["d"] = _board_pic(ref) # 339zzl
""", """		_snap_unit(ref)
"""),
    ("""func _snap_pos() -> void:
""", """func _snap_unit(ref: Dictionary) -> void:
	var u: Variant = unit_at(ref)
	if u != null:
		_pos_uid[float(u["uid"])] = {"id": str(u["id"]), "lv": int(u["level"]), "r": _pic_rect(ref), "k": _key(ref)} # k: s342zg
		if ref["at"] == "board" or ref["at"] == "xslot": # its sprite frame now, so the flying copy starts exactly as it looked
			var v: Variant = app.stage.unit("prep", _key(ref))
			if v is Dictionary and v.get("spr") is Sprite3D:
				var spr: Sprite3D = v["spr"]
				var fw := spr.texture.get_width() / maxi(1, spr.hframes)
				var at := AtlasTexture.new()
				at.atlas = spr.texture
				at.region = Rect2(fw * (spr.frame % maxi(1, spr.hframes)), 0, fw, spr.texture.get_height() / maxi(1, spr.vframes))
				_pos_uid[float(u["uid"])]["tex"] = at
				_pos_uid[float(u["uid"])]["flip"] = spr.flip_h
				_pos_uid[float(u["uid"])]["d"] = _board_pic(ref) # 339zzl

func _snap_pos() -> void:
"""),
    # chips of one unit
    ("""		unit_chips.remove_child(ch)
		ch.queue_free()
	var SC: GDScript = SHOP_CARD_GD
	for it in list:
		var row := Control.new()
""", """		unit_chips.remove_child(ch)
		ch.queue_free()
	for it in list:
		_unit_chip_row(it)
	_chips_place()

func _chips_place() -> void:
	if app != null and app.stage != null and board_grid != null:
		_place_unit_chips(app.stage, board_grid.get_global_rect().position)

func _unit_chip_row(it: Dictionary) -> void: # 339zzm-2: one unit (its form changes alone at the burst)
	var SC: GDScript = SHOP_CARD_GD
	if unit_chips != null:
		var row := Control.new()
"""),
    ("""			unit_chips.add_child(sr)
	if app != null and app.stage != null and board_grid != null:
		_place_unit_chips(app.stage, board_grid.get_global_rect().position)
""", """			unit_chips.add_child(sr)
"""),
])
