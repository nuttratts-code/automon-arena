// set 415n: a creature that falls = its own shape in plain white, laid over the dark body (afx_fall.gd). w = how much of it
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D tex : source_color, filter_nearest;
uniform float w = 0.0;
uniform float near = 1.0; // as near as the creature's own material (stage3d.gd near_set)
void vertex() { Z_CLIP_SCALE = near; }
void fragment() {
	if (texture(tex, UV).a < 0.5) discard;
	ALBEDO = vec3(1.0);
	ALPHA = w;
}
