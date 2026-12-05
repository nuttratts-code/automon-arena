// Set 339t (owner: "live wallpaper" — fire tribe card = flames burning behind the creature while hovered; smooth flames,
// still when not hovered). Claude's own code, no outside source: value noise + fbm, flames rise from the bottom, a few embers.
// Sits inside Card/ClipMask between Body and Pic, so the cut-corner mask clips it and the creature stays in front.
shader_type canvas_item;

uniform float amount = 0.0; // 0 = off … 1 = full (hover fade × strength)
uniform vec2 box = vec2(100.0, 90.0); // rect size in UI units (keeps flames round on any card shape)
uniform float height = 0.75; // how high the flames reach (share of the card)
uniform float speed = 1.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 s = f * f * (3.0 - 2.0 * f);
	float a = mix(hash(i), hash(i + vec2(1.0, 0.0)), s.x);
	float b = mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), s.x);
	return mix(a, b, s.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 5; k++) {
		v += a * noise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	if (amount <= 0.001) {
		discard;
	}
	float tm = TIME * speed;
	vec2 q = vec2(UV.x * box.x / box.y, UV.y);
	float h = (1.0 - UV.y) / max(height, 0.05); // 0 at the bottom, 1 at the flame top
	vec2 w = vec2(fbm(q * 3.0 + vec2(0.0, tm * 0.9)), fbm(q * 3.0 + vec2(5.2, tm * 0.7)));
	float n = fbm(q * vec2(4.0, 2.4) + vec2(0.0, tm * 1.7) + (w - 0.5) * 1.3);
	float f = clamp((n * 1.45 - h * 0.95 + 0.05) * 2.3, 0.0, 1.0);
	vec3 c1 = vec3(0.50, 0.05, 0.02);
	vec3 c2 = vec3(0.98, 0.34, 0.06);
	vec3 c3 = vec3(1.00, 0.74, 0.24);
	vec3 c4 = vec3(1.00, 0.96, 0.78);
	vec3 col = mix(c1, c2, smoothstep(0.0, 0.35, f));
	col = mix(col, c3, smoothstep(0.35, 0.72, f));
	col = mix(col, c4, smoothstep(0.78, 1.0, f));
	float a = smoothstep(0.02, 0.45, f);
	// warm glow at the bottom edge
	float glow = clamp(1.0 - h * 1.2, 0.0, 1.0) * 0.35;
	col = mix(c2, col, max(a, 0.001) / max(a + glow * (1.0 - a), 0.001));
	a = a + glow * (1.0 - a);
	// embers drifting up
	vec2 eg = q * vec2(12.0, 9.0) + vec2(0.0, tm * 2.0);
	vec2 id = floor(eg);
	vec2 fp = fract(eg) - 0.5;
	float rr = hash(id);
	vec2 off = vec2(hash(id + 3.1) - 0.5, hash(id + 7.7) - 0.5) * 0.6 + vec2(sin(tm * 2.0 + rr * 6.28) * 0.15, 0.0);
	float e = step(0.84, rr) * smoothstep(0.13, 0.02, length(fp - off)) * clamp(1.2 - h * 0.7, 0.0, 1.0);
	col = mix(col, vec3(1.0, 0.82, 0.45), e);
	a = max(a, e);
	COLOR = vec4(col, a * amount);
}
