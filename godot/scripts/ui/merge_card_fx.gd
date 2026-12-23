extends ColorRect
# s342s (owner B2 → A1, 6 Dec): SAMPLE — merge light on a BENCH card (the bench has no 3D creature), the card version of
# summon style 2 "orb burst" (merge = style 2 on the board): a tribe-colour light orb drops onto the card centre (0–0.3),
# bursts into an opening ring + sparks + a short glow edge, the card flashes white → back to its colours by 0.95.
# Additive, Gaussian falloff (standard glow recipe). ~1.0 s, frees itself. Claude's own code, no outside source.

const DUR := 1.0
const PAD := 14.0 # glow reaches this far outside the card (px)
const SH := """shader_type canvas_item;
render_mode blend_add, unshaded;
uniform vec4 col : source_color = vec4(1.0);
uniform vec2 box = vec2(100.0, 140.0); // card size in px
uniform float pad = 14.0;
uniform float t = 0.0; // 0..1
float env(float x, float a, float b, float c) { return x < a ? smoothstep(0.0, a, x) : (x < b ? 1.0 : 1.0 - smoothstep(b, c, x)); }
void fragment() {
	vec2 full = box + vec2(pad * 2.0);
	vec2 p = UV * full - full * 0.5; // px from the card centre
	vec2 hb = box * 0.5 - vec2(6.0);
	vec2 q = abs(p) - hb;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 6.0; // rounded-rect distance (<0 inside)
	float s = min(box.x, box.y); // card short side
	float tb = 0.3;
	vec3 c = vec3(0.0);
	// orb: drops from above the card to its centre (ease-in), then swells and fades in 0.25 s
	vec2 oc = vec2(0.0);
	float orr = s * 0.13;
	float oa = 0.0;
	if (t < tb) {
		float k = t / tb;
		oc = vec2(0.0, -box.y * 0.75 * (1.0 - k * k));
		orr *= 0.8 + 0.4 * k;
		oa = 1.5 * smoothstep(0.0, 0.08, t);
	} else {
		float k2 = (t - tb) / 0.25;
		orr *= 1.2 + 2.0 * k2;
		oa = 1.8 * max(0.0, 1.0 - k2);
	}
	float r = length(p - oc) / orr;
	c += mix(col.rgb, vec3(1.0), 0.8) * exp(-r * r * 4.0) * oa + col.rgb * exp(-r * r * 1.0) * 0.5 * oa;
	float y = max(0.0, t - tb);
	float on = step(tb, t);
	// burst ring from the centre (ease-out), fades by 0.5 s after the burst
	float rr = s * (0.1 + 0.75 * (1.0 - pow(1.0 - min(y / 0.4, 1.0), 2.0)));
	float ring = exp(-pow((length(p) - rr) / (s * 0.045), 2.0)) * (1.0 - smoothstep(0.0, 0.5, y)) * on;
	c += mix(col.rgb, vec3(1.0), 0.5) * ring * 1.3;
	// sparks: 10 dots fly out and fall a little
	float e = 1.0 - pow(1.0 - min(y / 0.55, 1.0), 2.0);
	float sa = 1.3 * (1.0 - smoothstep(0.1, 0.6, y)) * on;
	for (int i = 0; i < 10; i++) {
		float a = 6.2832 * float(i) / 10.0 + 0.3 * sin(float(i) * 2.1);
		vec2 dir = vec2(cos(a), sin(a) * 0.8 - 0.25);
		vec2 sp = dir * s * 0.7 * e * (0.8 + 0.3 * abs(sin(float(i) * 1.7))) + vec2(0.0, s * 0.4 * y * y);
		float dd = length(p - sp) / (s * 0.035);
		c += mix(col.rgb, vec3(1.0), 0.6) * exp(-dd * dd) * sa;
	}
	// glow edge: flares at the burst, gone by 0.6 s after it
	float edge = exp(-pow(d / 2.2, 2.0)) + exp(-pow(abs(d) / 7.0, 2.0)) * 0.45;
	c += col.rgb * edge * 1.3 * on * (1.0 - smoothstep(0.0, 0.6, y)) * smoothstep(0.0, 0.05, y);
	// white flash over the card body at the burst, back to its colours by 0.95
	c += vec3(1.0) * step(d, 0.0) * 0.28 * on * (1.0 - smoothstep(0.0, 0.65, y));
	COLOR = vec4(c, 1.0);
}"""
static var _sh: Shader

var _t := 0.0

static func play(cell: Control, c: Color) -> void:
	if cell == null or not is_instance_valid(cell):
		return
	for n in cell.get_children(): # a replay restarts
		if n.has_meta("merge_card_fx"):
			n.queue_free()
	var fx: ColorRect = load("res://scripts/ui/merge_card_fx.gd").new()
	fx.set_meta("merge_card_fx", true)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.z_index = 20
	fx.position = Vector2(-PAD, -PAD)
	fx.size = cell.size + Vector2(PAD * 2.0, PAD * 2.0)
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SH
	var m := ShaderMaterial.new()
	m.shader = _sh
	m.set_shader_parameter("col", c)
	m.set_shader_parameter("box", cell.size)
	m.set_shader_parameter("pad", PAD)
	fx.material = m
	cell.add_child(fx)

func _process(dt: float) -> void:
	_t += dt
	(material as ShaderMaterial).set_shader_parameter("t", minf(_t / DUR, 1.0))
	if _t >= DUR:
		queue_free()
