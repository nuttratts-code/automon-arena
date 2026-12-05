// Set 339t round 5 (owner A1: "it blinks rather than burns" → the fire inside each cut piece flows upward, no blinking).
// Claude's own code, no outside source. On fire_rig.gd (draws the 7 flame pieces; UV = one piece's texture 0…1, base = UV.y 1).
//  · colour flows up inside the piece's own shape (two-phase flow, cross-faded so it never jumps)
//  · the outline licks: noise scrolling upward bends the picture sideways, more toward the tip, none at the base
// amount 0 = the untouched piece (rest = the painted card).
shader_type canvas_item;

uniform float amount = 0.0; // hover fade × strength
uniform float flow = 0.16; // how far the colour travels up per cycle (piece UV)
uniform float speed = 0.9; // cycles per second
uniform float lick = 0.06; // sideways bend at the tip (piece UV)
uniform float lick_scale = 3.0; // noise size (bigger = smaller tongues)

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 s = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), s.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), s.x), s.y);
}

varying vec4 vcol; // modulate only — in fragment() COLOR already holds texture × modulate

void vertex() {
	vcol = COLOR;
}

void fragment() {
	if (amount <= 0.001) {
		COLOR = texture(TEXTURE, UV) * vcol;
	} else {
		float a = min(amount, 1.5);
		float up = 1.0 - UV.y; // 0 at the base, 1 at the tip
		float t = TIME * speed;
		// tongues: noise moving upward bends the shape sideways (and a little up/down)
		vec2 q = vec2(UV.x * lick_scale, UV.y * lick_scale * 1.6 + t * 1.3);
		vec2 bend = vec2(noise(q) - 0.5, (noise(q + vec2(7.3, 2.1)) - 0.5) * 0.5) * 2.0 * lick * a * up;
		vec2 uv = UV + bend;
		float alpha = texture(TEXTURE, uv).a;
		// colour flowing upward inside the shape: sample lower texels, two phases cross-faded
		float p1 = fract(t);
		float p2 = fract(t + 0.5);
		float d = flow * a;
		vec4 c1 = texture(TEXTURE, uv + vec2(0.0, p1 * d));
		vec4 c2 = texture(TEXTURE, uv + vec2(0.0, p2 * d));
		float w = abs(p1 * 2.0 - 1.0); // 1 when phase 1 restarts → show phase 2 then
		vec4 c = mix(c1, c2, w);
		// straight-alpha colour: keep the piece's own colour where the flowed sample ran out of the shape
		vec3 rgb = mix(texture(TEXTURE, uv).rgb, c.rgb, smoothstep(0.0, 0.3, c.a));
		COLOR = vec4(rgb, alpha) * vcol;
	}
}
