// Set 339t round 2 (owner A1: "the flames don't belong to the background" → make the card's OWN painted background move).
// Claude's own code, no outside source. Put on Card/ClipMask/Body (NineFrame, UV = texture UV, mipmaps on).
//  · the picture is split into a soft base (a blurred mip) and its detail (painted flame wisps, embers)
//  · the detail flows slowly upward and sways (two-phase flow, cross-faded so it never jumps)
//  · the warm glow at the bottom breathes · a few embers in the picture's own orange drift up
// amount 0 = the untouched picture.
shader_type canvas_item;

uniform float amount = 0.0; // hover fade × strength
uniform float flow = 0.035; // how far the wisps travel per cycle (texture UV)
uniform float sway = 0.012; // sideways wobble (texture UV)
uniform float speed = 0.35; // cycles per second
uniform float blur_lod = 3.5; // mip level used as the soft base
uniform float glow = 0.18; // bottom glow breathing strength
uniform float embers = 1.0;
uniform vec3 ember_col = vec3(1.0, 0.62, 0.3);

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

vec3 detail(sampler2D tex, vec2 uv, float lod) {
	return texture(tex, uv).rgb - textureLod(tex, uv, lod).rgb;
}

void fragment() {
	vec4 src = texture(TEXTURE, UV);
	if (amount <= 0.001) {
		COLOR = src * COLOR;
	} else {
		float tm = TIME;
		// keep the painted rim still: no movement near the texture edges
		vec2 e = min(UV, 1.0 - UV);
		float inner = smoothstep(0.02, 0.12, min(e.x, e.y));
		vec3 base = textureLod(TEXTURE, UV, blur_lod).rgb;
		vec2 wob = vec2(noise(UV * 3.0 + vec2(0.0, tm * 0.4)) - 0.5, 0.0) * sway * 2.0;
		float p1 = fract(tm * speed);
		float p2 = fract(tm * speed + 0.5);
		float w = abs(p1 * 2.0 - 1.0); // phase 1 weight is 0 at its jump, phase 2 then carries it
		vec2 up = vec2(0.0, flow);
		vec2 o1 = (up * p1 + wob) * inner;
		vec2 o2 = (up * p2 + wob) * inner;
		vec3 d = mix(detail(TEXTURE, UV + o1, blur_lod), detail(TEXTURE, UV + o2, blur_lod), w);
		// bottom glow breathing (bright + low parts of the soft base)
		float lum = dot(base, vec3(0.3, 0.55, 0.15));
		float gm = smoothstep(0.35, 0.8, lum) * smoothstep(0.45, 0.9, UV.y);
		float br = 1.0 + glow * (0.6 * sin(tm * 2.1) + 0.4 * (noise(vec2(tm * 1.3, 0.0)) * 2.0 - 1.0)) * gm;
		vec3 col = base * br + d;
		// embers rising
		vec2 eg = UV * vec2(1.0, TEXTURE_PIXEL_SIZE.x / TEXTURE_PIXEL_SIZE.y) * 10.0 + vec2(0.0, tm * 0.9); // square cells
		vec2 id = floor(eg);
		vec2 fp = fract(eg) - 0.5;
		float rr = hash(id);
		vec2 off = vec2(hash(id + 3.1) - 0.5, hash(id + 7.7) - 0.5) * 0.6 + vec2(sin(tm * 1.5 + rr * 6.28) * 0.12, 0.0);
		float twinkle = 0.6 + 0.4 * sin(tm * 3.0 + rr * 20.0);
		float em = step(0.88, rr) * smoothstep(0.09, 0.0, length(fp - off)) * twinkle * inner * embers;
		col = mix(col, ember_col, em * 0.85);
		vec3 outc = mix(src.rgb, col, amount);
		COLOR = vec4(outc, src.a) * COLOR;
	}
}
