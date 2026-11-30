
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color = vec4(0.95, 0.94, 0.88, 1.0);
uniform float amt = 0.35;
uniform float seed = 0.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn2(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y); }
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float oval = 1.0 - smoothstep(0.35, 1.0, length(q * vec2(1.0, 1.0)));
	oval *= smoothstep(1.0, 0.2, q.y); // soft top, fuller bottom
	vec2 n = UV * vec2(3.0, 1.5) + seed + vec2(TIME * 0.01, 0.0);
	float k = vn2(n) * 0.6 + vn2(n * 2.7 + 3.1) * 0.4;
	ALBEDO = col.rgb;
	ALPHA = clamp(oval * smoothstep(0.25, 0.75, k) * amt, 0.0, 1.0);
}
