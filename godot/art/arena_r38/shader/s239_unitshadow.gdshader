// v44 (own code): HD-2D style unit shadow - the unit's sprite silhouette laid flat on the ground, cast away from the sun.
// Child of the unit blob node (follows the unit). Mix blend with a dark blue-grey (blend_mul drew nothing in Compatibility).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
stencil_mode read, compare_not_equal, 7;   // set 406: never on a creature (stage3d.gd STENCIL)
uniform sampler2D tex : source_color, filter_nearest;   // set 406: the whole idle sheet, one row
uniform float hframes = 1.0;
uniform float frame = 0.0;   // the picture the creature shows right now
uniform vec3 dir = vec3(-0.5, 0.0, -0.5);   // ground shadow vector, feet -> head tip (local = world axes)
uniform float width = 1.4;
uniform float flip = 0.0;
uniform float strength = 0.5;
uniform float feet_v = 1.0;   // s268 22c: hub feet row (fraction) - silhouette = rows above it
uniform float feet_u = 0.5;   // hub feet x (fraction of the file) = shadow anchor
uniform float blur_px = 0.0;  // hub cast blur in texture px
uniform vec2 tex_px = vec2(64.0);
uniform vec3 tint = vec3(0.05, 0.07, 0.13);  // A5: shadows lean blue
void vertex() {
	vec3 side = vec3(1.0, 0.0, 0.0);   // set 393: world x like the hub shadow tab (set 240 port note; was across the cast direction)
	float u = VERTEX.x;            // -0.5..0.5 across the sprite
	float v = VERTEX.y + 0.5;      // 0 = feet, 1 = head
	float uf = mix(u + 0.5 - feet_u, u + 0.5 - (1.0 - feet_u), flip);   // feet x at the origin
	VERTEX = side * uf * width + dir * v;
}
float body(vec2 p) {   // p = inside one frame; nothing outside it (the next frame starts there)
	if (p.x < 0.0 || p.x >= 1.0 || p.y < 0.0 || p.y >= 1.0) return 0.0;
	return step(0.5, texture(tex, vec2((p.x + frame) / hframes, p.y)).a);
}
void fragment() {
	vec2 uv = vec2(mix(UV.x, 1.0 - UV.x, flip), UV.y);
	uv.y = UV.y * feet_v;   // rows above the feet
	float a = 0.0;
	vec2 st = blur_px / max(tex_px, vec2(1.0));
	for (int i = -1; i <= 1; i++) { for (int j = -1; j <= 1; j++) { a += body(uv + vec2(float(i), float(j)) * st); } }
	a /= 9.0;
	float fade = mix(1.0, 0.35, 1.0 - UV.y);   // fainter toward the head tip
	ALBEDO = tint;
	ALPHA = a * strength * fade;
}
