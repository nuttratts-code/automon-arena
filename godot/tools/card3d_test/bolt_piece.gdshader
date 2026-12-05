// Set 339t r14 (owner C1: bolt card = light runs along each bolt now and then + the small bits flicker). Claude's own code,
// no outside source. On bolt_rig.gd (draws the 2 cut bolts + 2 bits; UV = one piece's texture 0…1).
// Per-piece data arrives in the modulate colour: r = phase (0..1), g/b = pivot (piece UV, = where the bolt starts),
// a = line strength 0..1 (set 339u F2: faint lines flash softer; every piece is a line now, no bits). The colour is NOT multiplied by it. amount 0 = the untouched piece (rest = the painted card).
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

// set 339u b (owner: "too in order, more random" → G1 random gap every time · G2 sometimes a double flash ·
// G3 random brightness each flash · G4 sometimes several lines at once). Time is cut into slots (one average gap long);
// per line + slot a hash decides: flash or not, where in the slot, double or not, how bright. A shared "storm" hash per
// slot makes ~half of the lines flash together now and then. The slot and the one before are both checked, since a
// flash that starts late in a slot runs into the next.
float h1(float n) { return fract(sin(n * 127.1 + 311.7) * 43758.5453); }

float strike(float c, float d, float rn) {
	if (c < 0.0) { return 0.0; }
	float p = mix(-width, 1.0 + width, clamp(c / rn, 0.0, 1.0));
	float band = (1.0 - smoothstep(0.0, width, abs(d - p))) * step(c, rn);
	float after = step(rn, c) * exp(-(c - rn) * 9.0) * 0.55; // the lit line fades after the band
	return band + after;
}

float slot_glow(float k, float tt, float slot, float id, float d, float rn) {
	float s = id * 91.3 + k * 17.17;
	float storm = step(h1(k * 3.7 + 5.1), 0.15) * step(h1(id * 13.1 + k), 0.55); // G4: rare shared slot, ~half the lines
	float on = max(step(h1(s), 0.68), storm); // G1: about 1 slot in 3 stays dark → uneven gaps
	float start = k * slot + (storm > 0.5 ? h1(k * 9.3) * slot * 0.5 : h1(s + 1.0) * slot); // storm lines start together
	float bright = mix(0.45, 1.25, h1(s + 2.0)); // G3
	float c = tt - start;
	float g = strike(c, d, rn);
	if (h1(s + 3.0) < 0.25) { g = max(g, strike(c - rn * 0.9, d, rn) * 0.8); } // G2: a quick second flash
	return g * bright * on;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	if (amount <= 0.001) {
		COLOR = base;
	} else {
		float a = min(amount, 1.5);
		float per = 1.0 / max(freq, 0.05); // gap between strikes, strike-clock units
		float tt = t * speed;
		float rn = min(run, per * 0.6);
		// distance from the pivot along the piece, 0 at the start .. 1 at the farthest corner (texture px, so not squashed)
		vec2 ts = vec2(textureSize(TEXTURE, 0));
		vec2 piv = vcol.gb;
		vec2 far = max(piv, vec2(1.0) - piv) * ts;
		float d = length((UV - piv) * ts) / length(far);
		float slot = per * 0.68; // ~2 of 3 slots flash → average gap ≈ per (frequency slider unchanged in meaning)
		float id = vcol.r * 1000.0 + 1.0; // phase from bolt_rig.json = unique seed per line
		float k = floor(tt / slot);
		float sg = max(slot_glow(k, tt, slot, id, d, rn), slot_glow(k - 1.0, tt, slot, id, d, rn));
		float glow = sg * (0.3 + 0.7 * vcol.a);
		glow *= gain * min(a, 1.0) * (0.6 + 0.4 * a / 1.5);
		vec3 rgb = mix(base.rgb, hot, clamp(glow * 0.6, 0.0, 0.85)) * (1.0 + glow * 0.5);
		float al = clamp(base.a * (1.0 + glow * 1.8), 0.0, 1.0);
		COLOR = vec4(rgb, al);
	}
}
