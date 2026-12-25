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

// set 339zzn-2 / 339zzn-3: soda bubbles = plain square grains on one pixel grid, moving cell by cell, in the coloured part.
// round_box.gd moves them (how often, how fast, never two in touching cells); this only paints the cells it names.
const int GRAINS = 8;
uniform vec2 grains[GRAINS];       // grid cells; (-99, -99) = none
uniform float cell = 3.0;          // one grain, whole screen px
uniform vec4 px_rect = vec4(0.0, 0.0, 79.4, 68.4); // this rect on the screen, px (round_box.gd): one answer for every pixel, so no grain is cut
uniform float grain_white = 0.74;  // flat, no soft edge

// set 339zzn-3 (owner A1): the light / dark line painted in the icon sways with the water, also when the icon is full
uniform float two_y = 0.0;         // where the picture has that line (icon heights; 0 = no such line)
uniform float two_side = 0.0;      // the trophy's handles: their line sits this much lower
uniform vec3 two_diff = vec3(0.0); // light colour - dark colour in the picture
uniform float slosh = 0.0;         // ripple from pointing only (0 = at rest, then the picture is untouched)

float ink(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return 0.0;
	return texture(tex, uv).a;
}

float ink0(sampler2D tex, vec2 uv) { // same, safe inside a loop (no automatic mipmap)
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return 0.0;
	return textureLod(tex, uv, 0.0).a;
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
	vec3 pic = c.rgb;
	if (two_y > 0.0 && abs(tilt) + slosh > 0.0) {
		float was = two_y + two_side * (1.0 - smoothstep(0.10, 0.21, min(uv.x, 1.0 - uv.x))); // the line in the picture (slopes only behind the handles' holes)
		float now = was - tilt * (uv.x - 0.5)
			+ slosh * sin(uv.x * 6.2832 * wave_freq + TIME * wave_speed)
			+ slosh * 0.5 * sin(uv.x * 6.2832 * wave_freq * 1.9 - TIME * wave_speed * 1.3);
		if (uv.y < was - 0.02) pic -= two_diff;          // all dark first ...
		else if (uv.y < was + 0.02) pic = textureLod(TEXTURE, vec2(uv.x, was + 0.02), 0.0).rgb; // the old line's soft rows
		pic += two_diff * (1.0 - smoothstep(now - 0.004, now + 0.004, uv.y)); // ... then light above the line of this moment
		pic = mix(c.rgb, pic, smoothstep(0.0, 0.008, abs(tilt) * 0.5 + slosh)); // eases back into the untouched picture
	}
	vec3 full = pic * tint.rgb;
	vec3 grey = empty_col.rgb;
	float wet = smoothstep(surf - 0.004, surf + 0.004, uv.y);
	vec3 col = mix(grey, full, wet);
	float band = wet * (1.0 - smoothstep(surf, surf + glow_h, uv.y));
	col = mix(col, vec3(1.0), band * surface_glow * calm); // no light band when full
	vec2 ink_px = px_rect.zw * (1.0 - 2.0 * pad);       // the icon's size, screen px
	vec2 org = fract(px_rect.xy) + px_rect.zw * pad;    // the icon's corner, counted from the rect's first whole px
	// + 0.5: the graphics card makes 3.0 / 3.0 a hair less than 1, which moved the whole grid 1 px (grains cut at the handle's hole)
	vec2 here = floor((floor(fract(px_rect.xy) + UV * px_rect.zw) + 0.5) / cell); // the grid cell this pixel sits in
	float bub = 0.0;
	for (int i = 0; i < GRAINS; i++) {
		vec2 c0 = grains[i];
		if (abs(c0.x - here.x) + abs(c0.y - here.y) > 0.5) continue;
		vec2 a = (c0 * cell - 1.0 - org) / ink_px;       // the grain + 1 px around it must be icon, never on the outline
		vec2 b = ((c0 + 1.0) * cell + 1.0 - org) / ink_px;
		float inside = 1.0;
		for (int j = 0; j < 9; j++) {
			vec2 q = mix(a, b, vec2(float(j % 3), float(j / 3)) * 0.5);
			inside = min(inside, min(ink0(TEXTURE, q), ink0(TEXTURE, q * (1.0 - 2.0 * pad) + vec2(pad)))); // 2nd = the icon is cut by its own unpadded picture too (COLOR.a below)
		}
		float sy = 1.0 - level - tilt * calm * ((a.x + b.x) * 0.5 - 0.5); // gone at the surface
		if (inside > 0.9 && a.y > sy) bub = 1.0;
	}
	col = mix(col, vec3(1.0), bub * wet * grain_white);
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
