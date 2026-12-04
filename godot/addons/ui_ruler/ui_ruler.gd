@tool
extends EditorPlugin
# Set 324 (owner H1 J2): a small "canvas" helper for arranging the shop screen in the Godot editor.
#  · เส้นกรอบ  = a thin outline + name on every box of the open 2D scene (Labels green, containers yellow, others blue)
#  · วัดระยะ  = the selected box shows its size (W × H) and red lines with the distance to the nearest box / screen edge
#               on each side (like Figma), in base-screen units (854 × 480)
#  · ตัวอย่าง = prep_layout.tscn only: 5 sample shop cards + 3 tribe rows so the empty code-filled rows can be arranged.
#               Sample nodes get no owner → Godot never saves them into the scene file.
#               Off while the EditorPreview node (set 339g) shows the real pieces (set 339h, owner A1).
# Editor only: export_presets.cfg excludes addons/ui_ruler/*. Nothing here runs in the game.

const PREP := "res://scenes/prep_layout.tscn"
const CARD := "res://scenes/shop_card.tscn"
const TROW := "res://scenes/tribe_row.tscn"
const TDIV := "res://scenes/tribe_divider.tscn"
const KEYS := ["steel", "fire", "bolt", "wind", "spirit"]
const RARS := ["mute", "r-unc", "r-rare", "r-epic", "r-legend"]

const C_BOX := Color(0.35, 0.75, 1.0, 0.55)
const C_LABEL := Color(0.45, 1.0, 0.5, 0.6)
const C_CONT := Color(1.0, 0.85, 0.3, 0.55)
const C_SEL := Color(1.0, 0.3, 0.9, 1.0)
const C_MEAS := Color(1.0, 0.25, 0.25, 1.0)

var _bar: HBoxContainer
var _b_lines: CheckBox
var _b_meas: CheckBox
var _b_sample: CheckBox
var _samples: Array = []

func _enter_tree() -> void:
	_bar = HBoxContainer.new()
	_b_lines = _check("เส้นกรอบ", "เส้นขอบ + ชื่อ ทุกกล่อง")
	_b_meas = _check("วัดระยะ", "คลิกกล่อง = ขนาด + ระยะห่างไปกล่องข้างๆ (หน่วยจอฐาน 854×480)")
	_b_sample = _check("ตัวอย่าง", "การ์ด 5 ใบ + แถวเผ่า ตัวอย่าง (เฉพาะใน editor ไม่บันทึกลงฉาก)")
	_b_sample.toggled.connect(func(_on: bool) -> void: _sync_samples())
	add_control_to_container(CONTAINER_CANVAS_EDITOR_MENU, _bar)
	set_force_draw_over_forwarding_enabled()
	EditorInterface.get_selection().selection_changed.connect(update_overlays)
	scene_changed.connect(func(_r: Node) -> void: _sync_samples())
	_sync_samples.call_deferred()

func _exit_tree() -> void:
	_clear_samples()
	if is_instance_valid(_bar):
		remove_control_from_container(CONTAINER_CANVAS_EDITOR_MENU, _bar)
		_bar.queue_free()

func _check(text: String, tip: String) -> CheckBox:
	var b := CheckBox.new()
	b.text = text
	b.tooltip_text = tip
	b.button_pressed = true
	b.toggled.connect(func(_on: bool) -> void: update_overlays())
	_bar.add_child(b)
	return b

# ---------------------------------------------------------------- drawing
func _forward_canvas_force_draw_over_viewport(ov: Control) -> void:
	var root := EditorInterface.get_edited_scene_root()
	if not (root is Control) or not (_b_lines.button_pressed or _b_meas.button_pressed):
		return
	var vp := EditorInterface.get_editor_viewport_2d()
	var xf: Transform2D = vp.global_canvas_transform
	var font := ov.get_theme_font("font", "Label")
	var boxes := []
	_collect(root, root, boxes)
	if _b_lines.button_pressed:
		for n in boxes:
			var c: Control = n
			var col := C_LABEL if c is Label else (C_CONT if c is Container else C_BOX)
			var pts := _corners(xf, c)
			ov.draw_polyline(pts, col, 1.0)
			var w := pts[1].x - pts[0].x
			if (c.owner == root or c == root or _samples.has(c)) and w > 26.0:
				ov.draw_string(font, pts[0] + Vector2(2, 9), str(c.name), HORIZONTAL_ALIGNMENT_LEFT, w - 4.0, 9, col)
	if not _b_meas.button_pressed:
		return
	var sel: Control = null
	for s in EditorInterface.get_selection().get_selected_nodes():
		if s is Control and s.is_visible_in_tree():
			sel = s
			break
	if sel == null:
		return
	var sp := _corners(xf, sel)
	ov.draw_polyline(sp, C_SEL, 2.0)
	var r := _grect(sel)
	_tag(ov, font, (sp[2] + sp[3]) / 2.0 + Vector2(0, 12), "%s × %s" % [_n(r.size.x), _n(r.size.y)], C_SEL)
	var screen := _grect(root)
	var others := []
	for n in boxes:
		if n != sel and not sel.is_ancestor_of(n) and not n.is_ancestor_of(sel):
			others.append(_grect(n))
	for side in 4:
		_measure(ov, font, xf, r, screen, others, side)

# nearest box edge on one side (0 left · 1 right · 2 up · 3 down) among boxes that overlap on the other axis; else the screen edge
func _measure(ov: Control, font: Font, xf: Transform2D, r: Rect2, screen: Rect2, others: Array, side: int) -> void:
	var horiz := side < 2
	var best: float = [screen.position.x, screen.end.x, screen.position.y, screen.end.y][side]
	var lo := r.position.y if horiz else r.position.x
	var hi := r.end.y if horiz else r.end.x
	var mid := (lo + hi) / 2.0
	for o in others:
		var q: Rect2 = o
		var olo := q.position.y if horiz else q.position.x
		var ohi := q.end.y if horiz else q.end.x
		if ohi <= lo or olo >= hi:
			continue
		match side:
			0: if q.end.x <= r.position.x and q.end.x > best: best = q.end.x
			1: if q.position.x >= r.end.x and q.position.x < best: best = q.position.x
			2: if q.end.y <= r.position.y and q.end.y > best: best = q.end.y
			3: if q.position.y >= r.end.y and q.position.y < best: best = q.position.y
	var a: Vector2
	var b: Vector2
	match side:
		0: a = Vector2(best, mid); b = Vector2(r.position.x, mid)
		1: a = Vector2(r.end.x, mid); b = Vector2(best, mid)
		2: a = Vector2(mid, best); b = Vector2(mid, r.position.y)
		_: a = Vector2(mid, r.end.y); b = Vector2(mid, best)
	var d := absf((b - a).x if horiz else (b - a).y)
	if d < 0.05:
		return
	var sa := xf * a
	var sb := xf * b
	ov.draw_dashed_line(sa, sb, C_MEAS, 1.0, 4.0)
	var tick := Vector2(0, 4) if horiz else Vector2(4, 0)
	ov.draw_line(sa - tick, sa + tick, C_MEAS, 1.0)
	ov.draw_line(sb - tick, sb + tick, C_MEAS, 1.0)
	_tag(ov, font, (sa + sb) / 2.0, _n(d), C_MEAS)

func _tag(ov: Control, font: Font, at: Vector2, text: String, col: Color) -> void:
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
	var box := Rect2(at - Vector2(sz.x / 2.0 + 3.0, 7.0), Vector2(sz.x + 6.0, 14.0))
	ov.draw_rect(box, col)
	ov.draw_string(font, box.position + Vector2(3, 11), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)

func _collect(n: Node, root: Node, out: Array) -> void:
	if n is Control:
		var c: Control = n
		if not c.is_visible_in_tree():
			return
		if c.size.x >= 1.0 and c.size.y >= 1.0:
			out.append(c)
	elif n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	for ch in n.get_children():
		_collect(ch, root, out)

func _corners(xf: Transform2D, c: Control) -> PackedVector2Array:
	var g := xf * c.get_global_transform()
	var s := c.size
	return PackedVector2Array([g * Vector2.ZERO, g * Vector2(s.x, 0), g * s, g * Vector2(0, s.y), g * Vector2.ZERO])

func _grect(c: Control) -> Rect2:
	return c.get_global_transform() * Rect2(Vector2.ZERO, c.size)

static func _n(x: float) -> String:
	var v := snappedf(x, 0.1)
	return str(int(v)) if v == floorf(v) else str(v)

# ---------------------------------------------------------------- samples (prep_layout only, never saved)
func _sync_samples() -> void:
	_clear_samples()
	var root := EditorInterface.get_edited_scene_root()
	if root == null or root.scene_file_path != PREP or not _b_sample.button_pressed:
		update_overlays()
		return
	# set 339h (owner A1): no samples while EditorPreview (set 339g) shows the real cards / tribe emblems
	var pv := root.get_node_or_null("EditorPreview")
	if pv != null and pv.has_signal("preview_toggled"):
		if not pv.is_connected("preview_toggled", _on_preview_toggled):
			pv.connect("preview_toggled", _on_preview_toggled)
		if pv.get("show_preview") == true:
			update_overlays()
			return
	var shop := root.get_node_or_null("Top/Dock/Shop")
	if shop != null and shop.get_child_count() == 0:
		for i in 5:
			var cell := Control.new()
			cell.name = "ตัวอย่างการ์ด%d" % (i + 1)
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var card: Control = (load(CARD) as PackedScene).instantiate()
			cell.add_child(card)
			_dress_card(card, i)
			shop.add_child(cell)
			_samples.append(cell)
	var chips := root.get_node_or_null("Field/TribeRow/TribeChips")
	if chips != null and chips.get_child_count() == 0:
		for i in 3:
			if i == 2:
				var dv: Node = (load(TDIV) as PackedScene).instantiate()
				chips.add_child(dv)
				_samples.append(dv)
			var row: Control = (load(TROW) as PackedScene).instantiate()
			row.name = "ตัวอย่างเผ่า%d" % (i + 1)
			var k: String = KEYS[i]
			# set 339f: the open-column row (emblem tier 2/1/0 · count box only for reached tribes)
			_set_tex(row.get_node_or_null("Emblem"), "res://data/ui_shop/tribe_emb_%s_%d.png" % [k, 2 - i])
			if i == 2:
				_set_tex(row.get_node_or_null("Plate"), "res://data/ui_shop/tribe_row_off.png")
				(row.get_node("Box") as CanvasItem).visible = false
			var cnt := row.get_node_or_null("Box/Count") as Label
			if cnt != null:
				cnt.text = str(4 - i)
			chips.add_child(row)
			_samples.append(row)
	update_overlays()

func _on_preview_toggled() -> void:
	_sync_samples.call_deferred()

func _dress_card(card: Control, i: int) -> void:
	# set 339e: the gui327 card (shop_card.tscn) — body in the clip mask, s332 frame, outlined glyphs; chips are code-built (game only)
	var k: String = KEYS[i % KEYS.size()]
	var rk: String = RARS[i % RARS.size()]
	_set_tex(card.get_node_or_null("Card/ClipMask/Body"), "res://data/ui_shop/card_body_%s.png" % k)
	_set_tex(card.get_node_or_null("Card/Frame"), "res://data/ui_shop/card_frame_%s.png" % rk)
	_set_tex(card.get_node_or_null("Card/Glyph"), "res://data/ui_shop/glyphol_%s.png" % k)
	var g2 := card.get_node_or_null("Card/Glyph2")
	if g2 != null:
		g2.visible = i == 1
	var pic := card.get_node_or_null("Card/ClipMask/Pic")
	var ids := _unit_ids()
	if pic != null and not ids.is_empty():
		_set_tex(pic, "res://data/units/%s.png" % ids[i * 7 % ids.size()])
	var nm := card.get_node_or_null("Card/Name") as Label
	if nm != null:
		nm.text = ["ชื่อสั้น", "ชื่อตัวละครยาว", "Bhameleon", "ชื่อกลาง", "ตัวอย่าง"][i]
	var pr := card.get_node_or_null("Card/Price") as Label
	if pr != null:
		pr.text = str(i + 1)

var _ids_cache: Array = []
func _unit_ids() -> Array:
	if _ids_cache.is_empty():
		for f in DirAccess.get_files_at("res://data/units"):
			if f.ends_with(".png"):
				_ids_cache.append(f.get_basename())
	return _ids_cache

static func _set_tex(n: Node, path: String) -> void:
	if n == null or not ResourceLoader.exists(path) or not ("texture" in n):
		return
	n.set("texture", load(path))

func _clear_samples() -> void:
	for s in _samples:
		if is_instance_valid(s):
			s.get_parent().remove_child(s)
			s.queue_free()
	_samples.clear()
