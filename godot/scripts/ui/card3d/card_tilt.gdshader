// Set 339t (owner A1 B1 C1, 5 Dec): shows the flat shop card (rendered into a SubViewport) as a card tilted in 3D.
// Claude's own code, no outside source. For every pixel of this rect: cast a ray from a camera in front of the card, hit the
// rotated card plane, read the card picture there (perspective-correct). Outside the card = transparent.
shader_type canvas_item;
render_mode blend_premul_alpha;

uniform sampler2D card_tex : filter_linear, repeat_disable;
uniform sampler2D card_lo_tex : filter_linear, repeat_disable; // set 342e (owner J1): the same card at the screen scale (flat = the still card's pixels)
uniform vec2 lo_uv = vec2(1.0); // s342zn: card_lo_tex is drawn at exactly the screen scale with spare texels → its UV = card UV × lo_uv
uniform float ss_spread = 0.5; // set 342f: tap spread as a share of the pixel footprint (1 = whole pixel = softer; card_tex is vp_mult × so 0.5 ≈ one texel apart)
uniform float hi_mix = 1.0; // 0 = card_lo_tex (flat), 1 = card_tex (drawn at vp_mult ×, sharper when tilted); 342f: full by mix_full_tilt (narrow — the two pictures' edges differ, a wide blend doubled them)
// round 7 (window): the card body is drawn flat behind the card (bg_tex, this rect's UV) and seen only through the window
// shape (mask_tex, card UV). Viewport pictures are premultiplied (drawn onto a clear target).
uniform sampler2D bg_tex : filter_linear, repeat_disable;
uniform sampler2D mask_tex : filter_linear, repeat_disable;
uniform sampler2D frame_tex : filter_linear, repeat_disable; // round 9b: the Frame art alone = where light/shade falls
uniform sampler2D chip_tex : filter_linear, repeat_disable; // round 9d: the stat chip plates alone
uniform bool all_lo = true; // s342l M2 (owner, 6 Dec): the whole card reads the 1x picture (lifted = placed, every pixel)
uniform bool chip_lo = true; // s342l J1 (owner, 6 Dec): over the stat chips the 2x picture uses the 1x one (same pixel grid → no flicker on leave)
uniform sampler2D win_tex : filter_linear, repeat_disable; // r13 (owner L1): the painted body alone = the real window
uniform sampler2D back_tex : filter_linear, repeat_disable; // the card's shadow, under the far fire
uniform bool use_bg = false;
uniform float fade = 1.0; // set 342 (owner D1): cross-fade with the still card (premultiplied, so all 4 channels); COLOR is written here, so CanvasItem.modulate never reaches it
uniform vec2 rect_size = vec2(160.0, 150.0); // this rect, UI units
uniform vec2 card_size = vec2(120.0, 112.0); // the card plane (= the SubViewport area), UI units
uniform vec2 snap_shift = vec2(0.0); // set 342b: how far gui pixel snapping moved this rect (UI units); sampled back, so the flat 3D card lands where the still card is
uniform float rot_x = 0.0; // radians, + = bottom edge goes away
uniform float rot_y = 0.0; // radians, + = right edge goes away
uniform float dist = 420.0; // camera distance in UI units (smaller = stronger perspective)
// round 9 (owner E1 F3 G1): light/shade on the FRAME only — the edge tilting toward the viewer gets lighter, the edge
// tilting away darker. shade = brightness change at an edge at full tilt (0.35 = 35 %). Only where the Frame art is
// (frame_tex), so the far fire, creature, mark and stats keep their colours.
uniform float shade = 0.35;
// round 9b (owner I1): plus a light rim on the frame's outer edge on the side tilting toward the viewer.
uniform float rim_px = 1.5; // rim width, UI units (9c: half of 9b)
uniform float max_rot = 0.1745; // radians of full tilt (max_tilt_deg)

// set 339zzm (owner): a line with a light that runs round it, just outside the painted frame = this card will merge
uniform float ml_k = 0.0; // 0 = off · strength: the head gets darker, the line stays sharp
uniform vec4 ml_hi = vec4(1.0);
uniform vec4 ml_lo = vec4(0.3, 0.3, 0.3, 1.0);
const float ML_W = 1.7; // width, UI units
const float ML_LAP = 4.0; // s per round

void fragment() {
	vec2 p = (UV - 0.5) * rect_size + snap_shift;
	vec3 r = vec3(p, dist);
	float cx = cos(rot_x);
	float sx = sin(rot_x);
	float cy = cos(rot_y);
	float sy = sin(rot_y);
	vec3 u = vec3(cy, 0.0, sy); // card x axis after the turn
	vec3 v = vec3(-sx * sy, cx, sx * cy); // card y axis (down)
	vec3 n = vec3(-cx * sy, -sx, cx * cy); // card normal
	vec3 c = vec3(0.0, 0.0, dist);
	float t = dot(c, n) / dot(r, n);
	vec3 hit = r * t - c;
	vec2 cuv = vec2(dot(hit, u), dot(hit, v)) / card_size + 0.5;
	// set 342f (owner B1+): viewport textures have no mipmaps, so card_tex is read with a 4-tap rotated-grid supersample
	// spread over this pixel's footprint (screen derivatives, taken before any branch) = a manual mip/anisotropic filter
	vec2 ddx = dFdx(cuv) * ss_spread;
	vec2 ddy = dFdy(cuv) * ss_spread;
	if (cuv.x < 0.0 || cuv.x > 1.0 || cuv.y < 0.0 || cuv.y > 1.0 || t <= 0.0) {
		COLOR = vec4(0.0);
	} else {
		vec4 hi = 0.25 * (texture(card_tex, cuv + ddx * 0.125 + ddy * 0.375) + texture(card_tex, cuv - ddx * 0.125 - ddy * 0.375)
			+ texture(card_tex, cuv + ddx * 0.375 - ddy * 0.125) + texture(card_tex, cuv - ddx * 0.375 + ddy * 0.125));
		vec4 c = mix(texture(card_lo_tex, cuv * lo_uv), hi, hi_mix);
		if (all_lo) {
			c = texture(card_lo_tex, cuv * lo_uv);
		} else if (chip_lo) {
			// s342l J1: chips are pixel art; vp (3.75x) and vp_lo (1.87x) put their pixels on different grids, so the hand-over
			// changed their pattern. Where a chip plate is (dilated 1 lo pixel, hard edge) both pictures read vp_lo.
			vec2 lp = 1.0 / (vec2(textureSize(card_lo_tex, 0)) * lo_uv); // one lo texel in card UV
			float cm = max(max(texture(chip_tex, cuv).a, texture(chip_tex, cuv + vec2(lp.x, 0.0)).a),
				max(max(texture(chip_tex, cuv - vec2(lp.x, 0.0)).a, texture(chip_tex, cuv + vec2(0.0, lp.y)).a), texture(chip_tex, cuv - vec2(0.0, lp.y)).a));
			if (cm > 0.01) {
				c = texture(card_lo_tex, cuv * lo_uv);
			}
		}
		float m = texture(mask_tex, cuv).a;
		float f = texture(frame_tex, cuv).a;
		// round 9c (owner J1 K1): one light spot at the frame corner nearest the viewer; frame + rim fade from it, the far
		// corner goes darker. Brightness is multiplied (not white added), so the frame's dark outline stays dark.
		// s342o b: the creature glow (creature_glow.gdshader) is pure added light = rgb above alpha; the light/shade clamp
		// below (rgb <= alpha) would erase it on any tilt, so it is taken out first and added back after
		vec3 glow_add = max(c.rgb - vec3(c.a), vec3(0.0));
		c.rgb -= glow_add;
		vec2 tl = vec2(rot_y, rot_x);
		float tlen = min(length(tl) / max(max_rot, 0.001), 1.0);
		if (tlen > 0.001) {
			vec2 d = -normalize(tl); // toward the near side, card UV
			float k = dot(cuv - 0.5, d) / (0.5 * (abs(d.x) + abs(d.y))); // -1 far corner .. 1 near corner
			float near = clamp(k * 0.5 + 0.5, 0.0, 1.0);
			float lit = pow(near, 2.2) - 0.6 * pow(1.0 - near, 2.0);
			vec2 o = d * rim_px / card_size;
			float rim = (1.0 - texture(mask_tex, cuv + o).a) * pow(near, 2.0);
			c.rgb = clamp(c.rgb * (1.0 + (shade * lit + shade * 1.4 * rim) * f * tlen), vec3(0.0), vec3(c.a));
			// round 9d (owner L1 M1): chip plates get the same light spot + a rim on their own edge facing the light;
			// icons and digits are not in chip_tex, so they keep their colours.
			float ch = texture(chip_tex, cuv).a;
			float crim = ch * (1.0 - texture(chip_tex, cuv + o).a) * pow(near, 2.0);
			c.rgb = clamp(c.rgb * (1.0 + (shade * lit * ch + shade * 1.4 * crim) * tlen), vec3(0.0), vec3(c.a));
		}
		c.rgb += glow_add;
		if (ml_k > 0.0) { // 339zzm-2 (owner A1): under the card picture → the stars and the word on the top edge cover it
			float near_card = 0.0;
			for (int i = 0; i < 16; i++) {
				float a = float(i) * 0.39269908;
				vec2 q = cuv + vec2(cos(a), sin(a)) * ML_W / card_size;
				near_card = max(near_card, max(texture(mask_tex, q).a, texture(frame_tex, q).a));
			}
			vec2 d = (cuv - 0.5) * 2.0 * card_size / (card_size - vec2(20.0)); // 1 = the card's edge (PAD 10)
			float tt = fract(TIME / ML_LAP - atan(d.y, d.x) / 6.2831853);
			float b = clamp(exp(-pow(tt / 0.30, 2.0)) + exp(-pow((1.0 - tt) / 0.045, 2.0)), 0.0, 1.0);
			c += vec4(mix(ml_lo.rgb, ml_hi.rgb, b * ml_k), 1.0) * smoothstep(0.3, 0.7, near_card) * (1.0 - smoothstep(0.5, 1.0, max(m, f))) * (1.0 - c.a);
		}
		if (use_bg) {
			// r13 (owner L1): cut by the real window too, so the bigger far layer never shows past the frame
			vec4 under = texture(bg_tex, UV + snap_shift / rect_size) * m * texture(win_tex, cuv).a;
			under += texture(back_tex, cuv) * (1.0 - under.a);
			c += under * (1.0 - c.a);
		}
		COLOR = c * fade;
	}
}
