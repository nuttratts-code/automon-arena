// set 339zzm: the same line round the creature in the hand (drag_card.gd): a node MG px bigger than the picture box on every side
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tex : filter_nearest, repeat_disable;
uniform vec2 box = vec2(96.0); // the picture box, px (picture whole + centred in it)
uniform float mg = 4.0;
uniform vec4 body = vec4(0.0, 0.0, 1.0, 1.0);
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

float a_at(vec2 t, vec2 ts) {
	if (t.x < 0.0 || t.y < 0.0 || t.x >= ts.x || t.y >= ts.y) return 0.0;
	return texelFetch(tex, ivec2(t), 0).a;
}

void fragment() {
	vec2 ts = vec2(textureSize(tex, 0));
	float s = min(box.x / ts.x, box.y / ts.y);
	vec2 t = (UV * (box + 2.0 * mg) - mg - (box - ts * s) * 0.5) / s; // picture pixels
	vec2 d = (t / ts - body.xy - body.zw * 0.5) / (body.zw * 0.5);
	if (flip) {
		d.x = (1.0 - t.x / ts.x - body.x - body.z * 0.5) / (body.z * 0.5);
		t.x = ts.x - t.x;
	}
	float n = max(max(a_at(t + vec2(1.0, 0.0), ts), a_at(t - vec2(1.0, 0.0), ts)), max(a_at(t + vec2(0.0, 1.0), ts), a_at(t - vec2(0.0, 1.0), ts)));
	if (k <= 0.0 || a_at(t, ts) >= 0.5 || n < 0.5) discard;
	COLOR = vec4(run(flip ? vec2(-d.x, d.y) : d), 1.0);
}
