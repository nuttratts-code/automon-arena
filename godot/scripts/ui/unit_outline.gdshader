// s339u-detail r4m (owner B1, 9 Dec): white 1-picture-pixel outline around the picked board unit (prep board only).
// Replaces the Sprite3D's own material while picked: same look (unshaded, nearest, alpha cut, modulate) + the outline
// ring = see-through texels that touch the body (4 sides). Neighbours never read across into the next sheet frame.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
stencil_mode write, compare_always, 7; // set 406: no shadow is drawn on a creature (stage3d.gd STENCIL)
uniform sampler2D tex : source_color, filter_nearest;
uniform int hframes = 1;
uniform float near = 1.0; // set 407r: as near as the creature's own material (stage3d.gd near_set)
void vertex() { Z_CLIP_SCALE = near; }
uniform vec4 line_col : source_color = vec4(1.0);

float a_at(vec2 uv, float f0, float f1) {
	if (uv.x < f0 || uv.x >= f1 || uv.y < 0.0 || uv.y >= 1.0) return 0.0;
	return texture(tex, uv).a;
}

void fragment() {
	vec2 ts = vec2(textureSize(tex, 0));
	vec2 px = 1.0 / ts;
	float fw = 1.0 / float(hframes);
	float fi = floor(UV.x / fw);
	float f0 = fi * fw;
	float f1 = f0 + fw;
	vec4 c = texture(tex, UV);
	if (c.a >= 0.5) {
		ALBEDO = c.rgb * COLOR.rgb;
	} else {
		float n = max(max(a_at(UV + vec2(px.x, 0.0), f0, f1), a_at(UV - vec2(px.x, 0.0), f0, f1)),
			max(a_at(UV + vec2(0.0, px.y), f0, f1), a_at(UV - vec2(0.0, px.y), f0, f1)));
		if (n < 0.5) discard;
		ALBEDO = line_col.rgb;
	}
}
