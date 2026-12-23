extends ColorRect
# s342za (owner, 7 Dec): SAMPLE — light on the card ↔ creature switch of the drag preview (drag_card.gd), both ways,
# 0.2 s (= drag_card SWITCH_S, owner B1 + D1: the light ends with the switch). Merge-light look, colour by star level
# (drag_card FX_COL). s342zb (owner A1, 7 Dec): only style 5 "edge glow + twinkles" kept (styles 1–4 + key J removed,
# old file switch_fx.gd.bak-s342zb): the card edge / a soft halo round the creature flares + 6 twinkles, no white flash.
# The 3D card cannot be scaled (blank frames, card3d.gd ~382) → card side = its fade + this overlay only.
# Additive, Gaussian falloff (standard glow recipe). Claude's own code, no outside source.

const SH := """shader_type canvas_item;
render_mode blend_add, unshaded;
uniform vec4 col : source_color = vec4(1.0);
uniform vec2 sz = vec2(300.0);   // this rect in px
uniform vec2 cen = vec2(150.0);  // burst centre (arriving form) in px
uniform vec4 card = vec4(0.0);   // card rect x, y, w, h in px
uniform float card_a = 0.0;      // card alpha now
uniform vec4 mon = vec4(0.0);    // creature picture rect in px
uniform float mon_a = 0.0;
uniform float s = 96.0;          // size unit (creature picture side)
uniform float t = 1.0;           // 0..1 over the switch
float dotg(vec2 p, vec2 c, float r) { vec2 d = (p - c) / r; return exp(-dot(d, d)); }
float rrect(vec2 p, vec4 b) { // rounded-rect distance, < 0 inside
	vec2 hc = b.xy + b.zw * 0.5;
	vec2 q = abs(p - hc) - (b.zw * 0.5 - vec2(6.0));
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 6.0;
}
void fragment() {
	vec2 p = UV * sz;
	vec3 c = vec3(0.0);
	float env = sin(3.14159 * clamp(t, 0.0, 1.0));
	if (card.z > 0.0) {
		float d = rrect(p, card);
		float edge = exp(-pow(d / 2.2, 2.0)) + exp(-pow(abs(d) / 8.0, 2.0)) * 0.45;
		c += col.rgb * edge * 1.4 * env * max(card_a, 0.25);
	}
	vec2 mc = mon.xy + mon.zw * vec2(0.5, 0.55);
	vec2 q = (p - mc) / (mon.zw * vec2(0.42, 0.5));
	c += col.rgb * exp(-dot(q, q) * 1.6) * 0.45 * env * max(mon_a, 0.25);
	for (int i = 0; i < 6; i++) { // 4-point twinkles round the arriving form, each blinks once
		float a = 6.2832 * float(i) / 6.0 + 0.5;
		vec2 tp = cen + vec2(cos(a), sin(a) * 0.9) * s * (0.55 + 0.12 * sin(float(i) * 3.1));
		float u = clamp((t - 0.08 * float(i) * 0.9) / 0.5, 0.0, 1.0);
		float b = sin(3.14159 * u);
		vec2 d = abs(p - tp);
		float star = exp(-pow(d.x / 1.6, 2.0)) * exp(-pow(d.y / (s * 0.09 * b + 0.01), 2.0))
			+ exp(-pow(d.y / 1.6, 2.0)) * exp(-pow(d.x / (s * 0.09 * b + 0.01), 2.0));
		c += mix(col.rgb, vec3(1.0), 0.6) * (star + dotg(p, tp, s * 0.03) * 0.8) * 1.3 * b;
	}
	COLOR = vec4(c, 1.0);
}"""
static var _sh: Shader

static func make() -> ColorRect:
	var fx: ColorRect = load("res://scripts/ui/switch_fx.gd").new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SH
	var m := ShaderMaterial.new()
	m.shader = _sh
	fx.material = m
	fx.visible = false
	return fx
