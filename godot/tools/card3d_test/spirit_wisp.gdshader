// Set 339u b (owner: spirit wisps "too faint, make them float up" → J1 each wisp rises, fades, comes back; two copies
// half a life apart so there is no gap). Claude's own code, no outside source. From wind_piece.gdshader, on spirit_rig.gd.
// Modulate (not multiplied as colour): r/g = flow direction (0.5 + 0.5 × dir, piece UV), b = pivot u (pivot v = 1, the
// wisp's lowest point), a = this copy's fade (spirit_rig.gd draws the rest copy with a = 1 − hover).
shader_type canvas_item;

uniform float amount = 0.0; // hover fade × strength (0..1.5)
uniform float t = 0.0; // hover clock from wind_rig.gd
uniform float flow = 0.32; // how far the colour travels per cycle (piece UV)
uniform float speed = 0.55; // cycles per clock second
uniform float bend = 0.08; // sideways bend at the tip (piece UV)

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

varying vec4 vcol;

void vertex() {
	vcol = COLOR;
}

void fragment() {
	if (amount <= 0.001) {
		COLOR = texture(TEXTURE, UV) * vec4(1.0, 1.0, 1.0, vcol.a);
	} else {
		float a = min(amount, 1.5);
		vec2 dir = normalize(vcol.rg * 2.0 - 1.0);
		vec2 nrm = vec2(-dir.y, dir.x);
		vec2 piv = vec2(vcol.b, 0.97);
		float along = dot(UV - piv, dir); // 0 at the pivot, grows toward the far end
		float tip = clamp(along / 0.9, 0.0, 1.0);
		float tt = t * speed;
		// wave moving along the wisp bends it across
		float w = noise(vec2(along * 3.0 - tt * 1.4, dot(UV, nrm) * 2.0 + vcol.b * 7.0 + vcol.a * 3.0)) - 0.5;
		vec2 uv = UV + nrm * w * 2.0 * bend * a * tip;
		float alpha = texture(TEXTURE, uv).a;
		// colour flowing along dir: sample texels behind (toward the pivot), two phases cross-faded
		float p1 = fract(tt);
		float p2 = fract(tt + 0.5);
		float d = flow * a;
		vec4 c1 = texture(TEXTURE, uv - dir * p1 * d);
		vec4 c2 = texture(TEXTURE, uv - dir * p2 * d);
		vec4 c = mix(c1, c2, abs(p1 * 2.0 - 1.0));
		vec3 rgb = mix(texture(TEXTURE, uv).rgb, c.rgb, smoothstep(0.0, 0.3, c.a));
		COLOR = vec4(rgb, alpha * vcol.a);
	}
}
