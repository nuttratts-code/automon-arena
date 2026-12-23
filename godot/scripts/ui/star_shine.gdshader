shader_type canvas_item;
// s342q (owner A2 B1 C1): the up-star stars' own shine — a soft slanted band runs left → right over the star fill,
// non-stop (one pass = period s, the next starts as it leaves). Standard glow recipe: additive white, Gaussian core +
// wider halo falling to 0. Only the bright star fill is lit (dark outline + shadow stay as they are).
uniform float period = 1.5;
uniform float width_px = 49.0; // UpStar label width (shop_card.tscn offsets -56 … -7)
uniform float core = 0.7;
uniform float halo = 0.3;
varying vec2 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float ph = fract(TIME / period);
	float x = mix(-0.35, 1.35, ph) * width_px;         // band centre: fully off the left edge → fully off the right
	float d = (lp.x + lp.y * 0.45 - x) / width_px;     // slanted band
	float b = core * exp(-d * d / 0.004) + halo * exp(-d * d / 0.025);
	float fill = smoothstep(0.35, 0.6, max(c.r, max(c.g, c.b)));
	c.rgb += vec3(b * fill);
	COLOR = c;
}
