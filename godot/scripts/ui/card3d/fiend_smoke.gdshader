// Set 339u fiend (owner F1: dark smoke flows up slowly inside its own shape — the fire method, slow + dark).
// Claude's own code, no outside source (from flame_piece.gdshader). On fiend_rig.gd (3 cut smoke pieces; UV = one piece).
//  · colour flows up inside the shape (two phases cross-faded, never jumps) · noise rising slowly bends the outline,
//    more toward the top, none at the base · t = the rig's hover clock (stops when not hovered)
// amount 0 = the untouched piece (rest = the painted card).
// fiend n: texture(…, lod) = mip BIAS on top of the automatic level (was textureLod = absolute level: at amount > 0
// the streak suddenly drew from the full-size mip → sharper/grainier than at rest = a visible pop on hover start).
shader_type canvas_item;

uniform float amount = 0.0;
uniform float t = 0.0;
uniform float flow = 0.12; // how far the colour travels up per cycle (piece UV)
uniform float speed = 0.22; // cycles per clock second (fire 0.9)
uniform float curl = 0.09; // sideways bend at the top (piece UV)
uniform float curl_scale = 2.2; // noise size (bigger = smaller curls)
uniform float swirl = 0.06; // fiend e: S-waves travelling up the streak (piece UV)
uniform float swirl_waves = 2.5; // fiend e: waves along the piece height
uniform float spread_lod = 2.5; // fiend f (J1): extra blur (mip level) at the top of a copy's rise
// fiend j (owner: colours of samples 4/8): streak brightness → shadow violet … lit pink
// fiend k (owner: "cuts against the scene"): both ends moved toward the card's magenta background (was 0.50,0.20,0.58 / 1.0,0.60,0.88)
uniform vec3 col_dark = vec3(0.56, 0.20, 0.50);
uniform vec3 col_lit = vec3(0.92, 0.48, 0.74);
uniform float gain = 1.0; // fiend j: alpha boost (soft streaks of f were near-invisible on the violet base)
vec3 recol(vec3 c) { return mix(col_dark, col_lit, smoothstep(0.08, 0.55, dot(c, vec3(0.3, 0.59, 0.11)))); }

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
		vec4 c0 = texture(TEXTURE, UV);
		COLOR = vec4(recol(c0.rgb), min(c0.a * gain, 1.0)) * vcol;
	} else {
		// fiend f: the rig passes how far a copy has risen as 1 - COLOR.r (white = the still streak, no extra spread)
		float spread = 1.0 - vcol.r;
		float lod = spread * spread_lod;
		vec4 tint = vec4(1.0, vcol.g, vcol.b, vcol.a * (1.0 - 0.3 * spread));
		float a = min(amount, 1.5);
		float up = 1.0 - UV.y;
		float tt = t * speed;
		vec2 q = vec2(UV.x * curl_scale, UV.y * curl_scale * 1.4 + tt * 1.1);
		vec2 bend = vec2(noise(q) - 0.5, (noise(q + vec2(7.3, 2.1)) - 0.5) * 0.5) * 2.0 * curl * a * up;
		bend.x += sin(UV.y * swirl_waves * 6.2832 + tt * 6.2832) * swirl * a * (0.3 + 0.7 * up); // fiend e: swirl
		vec2 uv = UV + bend;
		float alpha = texture(TEXTURE, uv, lod).a;
		float p1 = fract(tt);
		float p2 = fract(tt + 0.5);
		float d = flow * a;
		vec4 c1 = texture(TEXTURE, uv + vec2(0.0, p1 * d), lod);
		vec4 c2 = texture(TEXTURE, uv + vec2(0.0, p2 * d), lod);
		float w = abs(p1 * 2.0 - 1.0);
		vec4 c = mix(c1, c2, w);
		vec3 rgb = mix(texture(TEXTURE, uv, lod).rgb, c.rgb, smoothstep(0.0, 0.3, c.a));
		COLOR = vec4(recol(rgb), min(alpha * gain, 1.0)) * tint;
	}
}
