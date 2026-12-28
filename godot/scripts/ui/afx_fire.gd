extends RefCounted
# set 411: the fire of attack_fx.gd: its colours and the light it throws on the ground. The fire itself = afx_swirl.gd (all three forms).
const V8 := preload("res://scripts/ui/afx_look8.gd")
const SWIRL := preload("res://scripts/ui/afx_swirl.gd")
const NIGHT := Color(0.50, 0.135, 0.15)      # the scene is multiplied by this at full dark: deep red (owner G1)
const NIGHT_UNIT := Color(0.98, 0.74, 0.68)  # creatures that are not part of the strike, at full dark
const FLASH := Color(1.0, 0.66, 0.30)
const NEAR := Color(1.55, 1.02, 0.62)        # neighbours lit by the fire
const HIT := Color(4.4, 3.5, 2.3)            # the body at the hit

# a round light on the ground, under the creatures
const SH := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, shadows_disabled;
%s
varying flat vec4 tint; // colour · strength
void vertex() { tint = COLOR; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float al = tint.a;
	vec3 c; float a;
	float d = length(p);
	float core = (1.0 - smoothstep(0.08, 0.62, d)) * al;
	float halo = exp(-d * d * 4.0) * (1.0 - smoothstep(0.6, 1.0, d)) * al;
	c = tint.rgb * halo * (1.0 - core) + vec3(1.0, 0.95, 0.76) * core * 1.1;
	a = clamp(core + halo * 0.30, 0.0, 1.0); al = 1.0;
	ALBEDO = c * al;
	ALPHA = clamp(a * al, 0.0, 1.0);
}
"""

static func mats(fx: Node3D) -> void:
	V8.mats(fx)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SH % V8.BELOW
	m.render_priority = 112
	fx._mats["u1"] = m
