// set 339zzm (owner B1): the white 1-picture-pixel line of unit_outline.gdshader with a light that runs round it (board unit that will
// merge). No halo. Replaces the Sprite3D's own material meanwhile, same look.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
stencil_mode write, compare_always, 7; // set 406: no shadow is drawn on a creature (stage3d.gd STENCIL)
uniform sampler2D tex : source_color, filter_nearest;
uniform int hframes = 1;
uniform float near = 1.0; // set 407r: as near as the creature's own material (stage3d.gd near_set)
void vertex() { Z_CLIP_SCALE = near; }
uniform vec4 body = vec4(0.0, 0.0, 1.0, 1.0); // the creature inside its frame (x, y, w, h), 0..1
uniform bool flip = false;
uniform float k = 1.0; // 0..1 strength: the light's head gets darker, the line stays sharp
uniform vec4 hi : source_color = vec4(1.0);
uniform vec4 lo : source_color = vec4(0.3, 0.3, 0.3, 1.0);
const float LAP = 4.0; // s per round
vec3 run(vec2 d) { // d = from the middle, 1 = the edge, y down · bright head, soft front, long tail, clockwise
	float t = fract(TIME / LAP - atan(d.y, d.x) / 6.2831853);
	float b = clamp(exp(-pow(t / 0.30, 2.0)) + exp(-pow((1.0 - t) / 0.045, 2.0)), 0.0, 1.0);
	return mix(lo.rgb, hi.rgb, b * k);
}

float a_at(vec2 uv, float f0, float f1) {
	if (uv.x < f0 || uv.x >= f1 || uv.y < 0.0 || uv.y >= 1.0) return 0.0;
	return texture(tex, uv).a;
}

void fragment() {
	vec2 px = 1.0 / vec2(textureSize(tex, 0));
	float fw = 1.0 / float(hframes);
	float f0 = floor(UV.x / fw) * fw;
	float f1 = f0 + fw;
	vec4 c = texture(tex, UV);
	if (c.a >= 0.5) {
		ALBEDO = c.rgb * COLOR.rgb;
	} else {
		float n = max(max(a_at(UV + vec2(px.x, 0.0), f0, f1), a_at(UV - vec2(px.x, 0.0), f0, f1)),
			max(a_at(UV + vec2(0.0, px.y), f0, f1), a_at(UV - vec2(0.0, px.y), f0, f1)));
		if (n < 0.5) discard;
		vec2 d = (vec2((UV.x - f0) / fw, UV.y) - body.xy - body.zw * 0.5) / (body.zw * 0.5);
		ALBEDO = run(flip ? vec2(-d.x, d.y) : d);
	}
}
