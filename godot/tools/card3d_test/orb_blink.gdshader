// Set 339u (owner: spirit orbs do NOT float — they blink in place, each on its own random time like the bolt b flashes).
// Claude's own code, no outside source. On spirit_rig.gd's "Orbs" child (draws the 8 cut orbs; UV = one orb 0…1).
// Modulate r = seed per orb (not multiplied). Time cut into slots; per orb + slot a hash picks blink or not, when,
// how bright, and sometimes a quick second blink. amount 0 = the untouched orb (rest = the painted card).
shader_type canvas_item;

uniform float amount = 0.0;
uniform float t = 0.0; // hover clock
uniform float freq = 1.0; // frequency slider: blinks per clock unit (average)
uniform float speed = 0.8;
uniform vec3 hot = vec3(0.93, 0.85, 1.0);

varying vec4 vcol;

void vertex() {
	vcol = COLOR;
}

float h1(float n) { return fract(sin(n * 127.1 + 311.7) * 43758.5453); }

float blink(float c) { // fast rise, softer fall
	if (c < 0.0) { return 0.0; }
	return smoothstep(0.0, 0.05, c) * exp(-c * 6.0);
}

float slot_glow(float k, float tt, float slot, float id) {
	float s = id * 91.3 + k * 17.17;
	float on = step(h1(s), 0.68);
	float c = tt - (k * slot + h1(s + 1.0) * slot);
	float g = blink(c);
	if (h1(s + 3.0) < 0.3) { g = max(g, blink(c - 0.22) * 0.8); }
	return g * mix(0.5, 1.3, h1(s + 2.0)) * on;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	if (amount <= 0.001) {
		COLOR = base;
	} else {
		float a = min(amount, 1.5);
		float slot = 0.68 / max(freq, 0.05);
		float tt = t * speed;
		float id = vcol.r * 1000.0 + 1.0;
		float k = floor(tt / slot);
		float g = max(slot_glow(k, tt, slot, id), slot_glow(k - 1.0, tt, slot, id));
		g *= 1.5 * min(a, 1.0) * (0.6 + 0.4 * a / 1.5);
		vec3 rgb = mix(base.rgb, hot, clamp(g * 0.5, 0.0, 0.8)) * (1.0 + g * 0.6);
		COLOR = vec4(rgb, clamp(base.a * (1.0 + g * 1.5), 0.0, 1.0));
	}
}
