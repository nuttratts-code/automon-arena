
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec3 blue_k = vec3(0.8, 0.9, 1.1);
uniform vec3 cloud_k = vec3(1.15, 1.0, 0.85);
uniform float bsharp = 4.0;
void fragment() {
	vec4 c = texture(tex, UV);
	if (c.a < 0.5) discard;
	float b = clamp((c.b - max(c.r, c.g * 0.9)) * bsharp, 0.0, 1.0);
	ALBEDO = mix(c.rgb * cloud_k, c.rgb * blue_k, b);
}
