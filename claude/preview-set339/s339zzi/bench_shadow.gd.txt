extends ColorRect
# set 339zzi (owner, 23 Dec: A1 B3 C2 D1): while a card that the bench can take is held, one soft dark shadow lies over the whole
# bench, behind the cards; it gets darker while letting go would put the card there. Empty bench = "put a card here" in its middle.
# No line, no slots (they were the light-blue outlines of 339zzg). Edge = a box blurred by a Gaussian, exactly 0 at the node's edge.
const SIG := Vector2(14.0, 8.0) # blur in layout units, sideways / up and down
const REACH := 2.5 # the node ends this many sigmas outside the box
const GROW := Vector2(0.0, 7.0) # box = slot row + this, so the row itself is evenly dark
const INK := Color("#06080a") # the outline ink of the bench count
const DARK := 0.58 # held
const DARK_HOT := 0.75 # held over the bench: letting go adds it
const FADE := 0.12 # s
const BODY := 40.0 # half a held creature: the words step aside while it stands on them
const CODE := """shader_type canvas_item;
render_mode unshaded;
uniform vec2 px = vec2(100.0);
uniform vec2 sig = vec2(10.0);
uniform float reach = 2.5;
uniform vec3 ink : source_color = vec3(0.0);
uniform float dark = 0.0;
float cdf(float t) { // area under a Gaussian left of t (logistic fit, error < 0.0002)
	return 1.0 / (1.0 + exp(-0.07056 * t * t * t - 1.5976 * t));
}
float side(float x, float len, float s) {
	float a = s * reach;
	float v = cdf((x - a) / s) - cdf((x - len + a) / s);
	float z = cdf(-reach); // left over at the node's edge
	return clamp((v - z) / (1.0 - 2.0 * z), 0.0, 1.0);
}
void fragment() {
	vec2 p = UV * px;
	COLOR = vec4(ink, side(p.x, px.x, sig.x) * side(p.y, px.y, sig.y) * dark);
}"""
var hint: Label
var _k := 0.0
var _hot := 0.0
var _say := 0.0

func _init() -> void:
	name = "BenchShadow"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var sh := Shader.new()
	sh.code = CODE
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("sig", SIG)
	m.set_shader_parameter("reach", REACH)
	m.set_shader_parameter("ink", INK)
	material = m
	hint = Label.new()
	hint.name = "BenchHint"
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 16) # count under it = 12
	add_child(hint)

# the bench count's own text look (colour, ink outline)
func dress(cnt: Label, text: String) -> void:
	hint.text = text
	if cnt == null:
		return
	for c in ["font_color", "font_shadow_color", "font_outline_color"]:
		hint.add_theme_color_override(c, cnt.get_theme_color(c))
	hint.add_theme_constant_override("outline_size", cnt.get_theme_constant("outline_size"))
	if cnt.has_theme_font_override("font"):
		hint.add_theme_font_override("font", cnt.get_theme_font("font"))

# r = the slot row in bench_hand's units · held = the bench can take the held card · hot = letting go now adds it · empty = no card there · at_x = pointer
func aim(r: Rect2, held: bool, hot: bool, empty: bool, at_x: float, dt: float) -> void:
	_k = move_toward(_k, 1.0 if held else 0.0, dt / FADE)
	_hot = move_toward(_hot, 1.0 if hot else 0.0, dt / FADE)
	var under := hot and absf(at_x - r.get_center().x) < hint.get_minimum_size().x / 2.0 + BODY
	_say = move_toward(_say, 1.0 if held and empty and not under else 0.0, dt / FADE)
	visible = _k > 0.0
	if not visible:
		return
	var pad := SIG * REACH
	var g := Rect2(r.position - GROW - pad, r.size + (GROW + pad) * 2.0)
	position = g.position
	size = g.size
	var m := material as ShaderMaterial
	m.set_shader_parameter("px", g.size)
	m.set_shader_parameter("dark", lerpf(DARK, DARK_HOT, _hot) * _k)
	hint.visible = _say > 0.0
	hint.modulate.a = _say
	hint.position = r.position - g.position
	hint.size = r.size
