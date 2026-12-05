// Set 339u fiend (owner F1: dark smoke flows up slowly inside its own shape — the fire method, slow + dark).
// Claude's own code, no outside source (from flame_piece.gdshader). On fiend_rig.gd (3 cut smoke pieces; UV = one piece).
//  · colour flows up inside the shape (two phases cross-faded, never jumps) · noise rising slowly bends the outline,
//    more toward the top, none at the base · t = the rig's hover clock (stops when not hovered)
// amount 0 = the untouched piece (rest = the painted card).
shader_type canvas_item;

uniform float amount = 0.0;
uniform float t = 0.0;
uniform float flow = 0.12; // how far the colour travels up per cycle (piece UV)
uniform float speed = 0.22; // cycles per clock second (fire 0.9)
uniform float curl = 0.09; // sideways bend at the top (piece UV)
uniform float curl_scale = 2.2; // noise size (bigger = smaller curls)
uniform float swirl = 0.06; // fiend e: S-waves travelling up the streak (piece UV)
uniform float swirl_waves = 2.5; // fiend e: waves along the piece height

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
		COLOR = texture(TEXTURE, UV) * vcol;
	} else {
		float a = min(amount, 1.5);
		float up = 1.0 - UV.y;
		float tt = t * speed;
		vec2 q = vec2(UV.x * curl_scale, UV.y * curl_scale * 1.4 + tt * 1.1);
		vec2 bend = vec2(noise(q) - 0.5, (noise(q + vec2(7.3, 2.1)) - 0.5) * 0.5) * 2.0 * curl * a * up;
		bend.x += sin(UV.y * swirl_waves * 6.2832 + tt * 6.2832) * swirl * a * (0.3 + 0.7 * up); // fiend e: swirl
		vec2 uv = UV + bend;
		float alpha = texture(TEXTURE, uv).a;
		float p1 = fract(tt);
		float p2 = fract(tt + 0.5);
		float d = flow * a;
		vec4 c1 = texture(TEXTURE, uv + vec2(0.0, p1 * d));
		vec4 c2 = texture(TEXTURE, uv + vec2(0.0, p2 * d));
		float w = abs(p1 * 2.0 - 1.0);
		vec4 c = mix(c1, c2, w);
		vec3 rgb = mix(texture(TEXTURE, uv).rgb, c.rgb, smoothstep(0.0, 0.3, c.a));
		COLOR = vec4(rgb, alpha) * vcol;
	}
}
