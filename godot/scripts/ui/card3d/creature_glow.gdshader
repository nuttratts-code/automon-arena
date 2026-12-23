// s342o b (owner A1, 6 Dec): glowing edge around the CREATURE of a duplicate / up-star shop card (was around the card frame).
// Claude's own code, no outside source. Drawn by a ColorRect behind the Pic (show_behind_parent), grown past the picture;
// standard glow recipe (339u e): the creature is not brightened; light is ADDED outside its silhouette = the picture's
// alpha blurred over a disc with Gaussian weights shifted to exactly 0 at the radius, 2 layers (wide faint halo + small core
// that grows 1.00-1.08 and whitens at the peak). Brightness (smooth noise 55-100 %) comes from card3d.gd in glow_amt.
shader_type canvas_item;
render_mode blend_premul_alpha; // rgb added, alpha 0 = the card viewport stays see-through where the window shows the far layer

uniform sampler2D pic_tex : filter_nearest, repeat_disable;
uniform vec2 pic_pos = vec2(0.0); // the picture's rect inside this ColorRect, local units
uniform vec2 pic_size = vec2(32.0);
uniform vec2 rect_size = vec2(40.0);
uniform bool flip = false;
uniform vec2 shift = vec2(0.0); // the Pic's parallax slide (local units, unflipped)
uniform float glow_amt = 0.0;
uniform float glow_r = 3.0; // halo radius, local units
uniform float glow_core = 1.0;
uniform float glow_white = 0.0;
uniform vec3 glow_col = vec3(1.0, 0.8, 0.3);

void vertex() {
	VERTEX += shift;
}

float sil(vec2 lp) {
	vec2 q = (lp - pic_pos) / pic_size;
	if (flip) { q.x = 1.0 - q.x; }
	return (q.x < 0.0 || q.x > 1.0 || q.y < 0.0 || q.y > 1.0) ? 0.0 : texture(pic_tex, q).a;
}
float gw(float x) {
	return max((exp(-4.6 * x * x) - 0.01005) / 0.98995, 0.0);
}
float blur_sil(vec2 lp, float rr) {
	float sum = sil(lp);
	float wsum = 1.0;
	for (int k = 1; k <= 3; k++) {
		float d = float(k) / 3.0;
		float w = gw(d);
		for (int i = 0; i < 12; i++) {
			float a = (float(i) + 0.5 * float(k)) * 0.5235988;
			sum += sil(lp + vec2(cos(a), sin(a)) * d * rr) * w;
			wsum += w;
		}
	}
	return sum / wsum;
}

void fragment() {
	vec2 lp = UV * rect_size;
	float own = sil(lp);
	float halo = clamp(blur_sil(lp, glow_r) * 2.0, 0.0, 1.0);
	float core = clamp(blur_sil(lp, glow_r * 0.5 * glow_core) * 2.0, 0.0, 1.0);
	vec3 cc = mix(glow_col, vec3(1.0), glow_white);
	vec3 add = (glow_col * halo * 0.38 + cc * core * 0.7) * glow_amt * (1.0 - own);
	COLOR = vec4(add, 0.0);
}
