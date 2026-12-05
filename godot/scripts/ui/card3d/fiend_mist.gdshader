// Set 339u fiend g (owner: "lines, not smoke" → M1 standard smoke recipe, mode 2): soft mist = domain-warped fbm noise
// flowing up, masked to the two sides (the creature covers the middle) and fading toward the top. Claude's own code.
// fiend h (owner: "too sooty" → N1 light magic pink-violet, O1 smoother): 3 octaves, wider ramp, light tint.
// Drawn over the card window with a 1x1 white texture → UV 0..1 = the window. amount 0 = invisible.
shader_type canvas_item;

uniform float amount = 0.0;
uniform float t = 0.0;
uniform float opacity = 0.42;
uniform vec3 tint = vec3(0.86, 0.48, 0.84);
uniform vec3 rim = vec3(1.0, 0.75, 0.95);

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 s = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), s.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), s.x), s.y);
}
float fbm(vec2 p) { float v = 0.0; float a = 0.5; for (int k = 0; k < 3; k++) { v += a * noise(p); p = p * 2.03 + 11.7; a *= 0.5; } return v; }

void fragment() {
	if (amount <= 0.001) { discard; }
	vec2 p = vec2(UV.x * 3.0, UV.y * 2.4);
	vec2 flow = vec2(0.0, t * 0.12);
	vec2 q = vec2(fbm(p + flow), fbm(p + flow + vec2(5.2, 1.3)));
	float n = fbm(p + 1.6 * q + vec2(t * 0.03, t * 0.18));
	float side = smoothstep(0.16, 0.40, abs(UV.x - 0.5));
	float vert = smoothstep(0.02, 0.35, UV.y) * (1.0 - smoothstep(0.80, 0.97, UV.y));
	float a = smoothstep(0.30, 0.80, n) * side * vert * opacity * min(amount, 1.0);
	vec3 c = mix(tint, rim, smoothstep(0.62, 0.9, n) * 0.35 * UV.y);
	COLOR = vec4(c, a);
}
