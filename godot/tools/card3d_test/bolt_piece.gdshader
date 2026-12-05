// Set 339t r14 (owner C1: bolt card = light runs along each bolt now and then + the small bits flicker). Claude's own code,
// no outside source. On bolt_rig.gd (draws the 2 cut bolts + 2 bits; UV = one piece's texture 0…1).
// Per-piece data arrives in the modulate colour: r = phase (0..1), g/b = pivot (piece UV, = where the bolt starts),
// a = 1 bolt / 0.25 bit. The colour is NOT multiplied by it. amount 0 = the untouched piece (rest = the painted card).
//  · bolt: once per cycle a bright band runs from the pivot to the far tips, then the whole bolt glows and fades
//  · bit: a soft glow swell (fast up, slower down) a moment after its cycle starts — no hard strobe
shader_type canvas_item;

uniform float amount = 0.0; // hover fade × strength (0..1.5)
uniform float t = 0.0; // hover clock from bolt_rig.gd (runs faster with strength, stops when not hovered)
uniform float speed = 0.55; // how fast one strike plays (strike clock units per clock second)
uniform float freq = 1.0; // r14b (owner: own frequency slider): strikes per strike-clock unit (1 = r14), independent of speed
uniform float run = 0.28; // part of the cycle the band takes to run the whole bolt
uniform float width = 0.14; // band half-width (along-the-bolt distance 0..1)
uniform float gain = 1.6; // extra brightness at the band
uniform vec3 hot = vec3(1.0, 0.97, 0.80); // colour the light pushes toward

varying vec4 vcol;

void vertex() {
	vcol = COLOR;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	if (amount <= 0.001) {
		COLOR = base;
	} else {
		float a = min(amount, 1.5);
		float per = 1.0 / max(freq, 0.05); // gap between strikes, strike-clock units
		float tt = t * speed;
		float c = mod(tt + vcol.r * per, per); // time since this piece's strike started
		float rn = min(run, per * 0.6);
		float glow = 0.0;
		if (vcol.a > 0.5) {
			// distance from the pivot along the piece, 0 at the start .. 1 at the farthest corner (texture px, so not squashed)
			vec2 ts = vec2(textureSize(TEXTURE, 0));
			vec2 piv = vcol.gb;
			vec2 far = max(piv, vec2(1.0) - piv) * ts;
			float d = length((UV - piv) * ts) / length(far);
			float p = mix(-width, 1.0 + width, clamp(c / rn, 0.0, 1.0));
			float band = (1.0 - smoothstep(0.0, width, abs(d - p))) * step(c, rn);
			float after = step(rn, c) * exp(-(c - rn) * 9.0) * 0.55; // the lit bolt fades after the band
			glow = band + after;
		} else {
			float k = mod(c + per * 0.5, per); // bits light up half a gap away from their bolt
			glow = smoothstep(0.0, 0.06, k) * exp(-k * 7.0) * 1.3;
		}
		glow *= gain * min(a, 1.0) * (0.6 + 0.4 * a / 1.5);
		vec3 rgb = mix(base.rgb, hot, clamp(glow * 0.6, 0.0, 0.85)) * (1.0 + glow * 0.5);
		float al = clamp(base.a * (1.0 + glow * 1.8), 0.0, 1.0);
		COLOR = vec4(rgb, al);
	}
}
