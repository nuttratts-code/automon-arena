extends ColorRect
# set 339zze (owner C1, 23 Dec): the whole bench lights up while letting go would ADD the held card (free slot, no merge under
# the pointer). bench_hand.gd calls aim() every frame. Standard glow recipe (claude/workflow/ui.md): behind the cards, nothing
# painted is touched, core (inside, a little whiter) + halo, Gaussian that is exactly 0 at the node's edge, brightness = 3 slow
# sines, 55–100 %. Premultiplied: it adds light AND covers a little ground, pure add turned white on the pale stones.
const PAD := 15.0 # halo width in layout units (0 at the node's edge)
const FADE := 0.12 # s, in and out
const CODE := """shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;
uniform vec2 px = vec2(100.0);
uniform float pad = 15.0;
uniform float rad = 8.0;
uniform float lum = 0.0;
uniform vec3 col = vec3(0.3, 1.0, 0.7);
float bell(float t) { // Gaussian, 1 at 0, exactly 0 at 1
	t = clamp(t, 0.0, 1.0);
	return (exp(-4.5 * t * t) - 0.011109) / 0.988891;
}
void fragment() {
	vec2 q = abs(UV * px - px * 0.5) - (px * 0.5 - vec2(pad)) + rad;
	float d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - rad; // < 0 = inside the bench area
	float halo = d < 0.0 ? 1.0 : bell(d / pad);
	float core = 1.0 - smoothstep(-pad * 0.8, 0.0, d); // soft, no edge line
	float a = (halo * 0.92 + core * 0.08) * lum;
	COLOR = vec4(mix(col, vec3(1.0), 0.10 + core * 0.15) * a, a * 0.70);
}"""
var on := false
var _k := 0.0
var _t := 0.0

func _init() -> void:
	name = "BenchLight"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var sh := Shader.new()
	sh.code = CODE
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("pad", PAD)
	material = m
	_t = randf() * 100.0

func tint(c: Color) -> void:
	(material as ShaderMaterial).set_shader_parameter("col", Vector3(c.r, c.g, c.b))

# r = the bench drop area in bench_hand's own units
func aim(r: Rect2, want: bool, dt: float) -> void:
	on = want
	_k = move_toward(_k, 1.0 if want else 0.0, dt / FADE)
	visible = _k > 0.0
	if not visible:
		return
	_t += dt
	var g := r.grow(PAD)
	position = g.position
	size = g.size
	var n := (sin(_t * 1.7) + sin(_t * 2.9 + 1.3) + sin(_t * 4.3 + 4.1)) / 3.0 # −1 … 1
	var m := material as ShaderMaterial
	m.set_shader_parameter("px", g.size)
	m.set_shader_parameter("lum", _k * (0.775 + 0.225 * n))
