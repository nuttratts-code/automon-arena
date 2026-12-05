// Set 339u b (owner: the blinking "not pretty" → K1 slow breathing glow + a halo; spirit_rig.gd draws the halo).
// Claude's own code, no outside source. On spirit_rig.gd's "Orbs" child (8 cut orbs; UV = one orb 0…1).
// Modulate g = period mix, b = phase per orb (set by spirit_rig.gd, which uses the same numbers for the halo; not multiplied). Each orb breathes on its own slow period (2–3 s at frequency 1).
// amount 0 = the untouched orb (rest = the painted card).
shader_type canvas_item;

uniform float amount = 0.0;
uniform float t = 0.0; // hover clock
uniform float freq = 1.0; // frequency slider: breaths per clock second (× 1/period)
uniform vec3 hot = vec3(0.93, 0.85, 1.0);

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
		float period = mix(2.0, 3.0, vcol.g);
		float g = 0.5 - 0.5 * cos(6.2831853 * (t * freq / period + vcol.b));
		g = g * g * (3.0 - 2.0 * g) * 1.1 * min(a, 1.0) * (0.6 + 0.4 * a / 1.5);
		// 339u c (owner: "not smooth"): seen = alpha boost turned each orb into a hard-edged solid disc → alpha stays
		// the painted soft edge; only the colour brightens, the soft glow comes from the halo
		vec3 rgb = mix(base.rgb, hot, clamp(g * 0.35, 0.0, 0.5)) * (1.0 + g * 0.45);
		COLOR = vec4(rgb, base.a);
	}
}
