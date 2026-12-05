shader_type canvas_item;
// set 339p (owner): wins / lives icon filled like water. Below the surface = icon colour (x tint), above = grey.
// level 0..1 = share of the icon's height (3/10 wins = 0.3). tilt + wave come from round_box.gd (slosh spring).
// The rect is padded by `pad` on every side so the 1 px dark outline fits outside the tight-cropped icon.
uniform float level : hint_range(0.0, 1.0) = 0.3;
uniform float tilt = 0.0;          // surface slope (icon heights per icon width); + = right side higher
uniform float wave = 0.0;          // ripple height (icon heights)
uniform float wave_freq = 2.2;     // ripples across the icon
uniform float wave_speed = 7.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 empty_col : source_color = vec4(0.30, 0.31, 0.32, 1.0); // r7b owner B1: empty part = ONE flat dark grey, no shading
uniform float surface_glow = 0.22; // light band just under the water line (0 = off)
uniform float glow_h = 0.035;
uniform float pad = 0.03;          // share of the rect kept free around the icon
uniform vec4 outline_col : source_color = vec4(0.024, 0.031, 0.039, 1.0);
uniform float outline_w = 0.012;   // in icon UV (about 1 screen px at 1920x1061)

float ink(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return 0.0;
	return texture(tex, uv).a;
}

void fragment() {
	vec2 uv = (UV - vec2(pad)) / (1.0 - 2.0 * pad);
	vec4 c = (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) ? vec4(0.0) : texture(TEXTURE, uv);
	// calm water when empty or full (no grey corner at 10/10, no colour lip at 0/10)
	float calm = clamp(min(level, 1.0 - level) * 6.0, 0.0, 1.0);
	float surf = 1.0 - level
		- tilt * calm * (uv.x - 0.5)
		+ wave * calm * sin(uv.x * 6.2832 * wave_freq + TIME * wave_speed)
		+ wave * calm * 0.5 * sin(uv.x * 6.2832 * wave_freq * 1.9 - TIME * wave_speed * 1.3);
	vec3 full = c.rgb * tint.rgb;
	vec3 grey = empty_col.rgb;
	float wet = smoothstep(surf - 0.004, surf + 0.004, uv.y);
	vec3 col = mix(grey, full, wet);
	float band = wet * (1.0 - smoothstep(surf, surf + glow_h, uv.y));
	col = mix(col, vec3(1.0), band * surface_glow * calm); // no light band when full
	// 1 px dark outline outside the icon ink
	float o = 0.0;
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7854;
		o = max(o, ink(TEXTURE, uv + vec2(cos(a), sin(a)) * outline_w));
	}
	vec4 res = vec4(col, c.a);
	res = mix(vec4(outline_col.rgb, o * outline_col.a), res, c.a);
	COLOR = res * vec4(1.0, 1.0, 1.0, COLOR.a);
}
