// Set 339t r13 (owner: steel card = rock cliffs + iron-ore crystals · J1 crystals glint + dust floats). Claude's own code,
// no outside source. On ore_rig.gd: each crystal piece = white with alpha = how bright that facet is in the painting.
// A soft light band sweeps diagonally across the piece and is ADDED only where the facets are, so the painted card
// underneath is untouched. Per-piece phase arrives in the modulate red channel (ore_rig.gd), amount 0 = nothing drawn.
shader_type canvas_item;
render_mode blend_add;

uniform float amount = 0.0; // hover fade × strength (0..1.5)
uniform float t = 0.0; // hover clock from ore_rig.gd (runs faster with strength, stops when not hovered)
uniform float speed = 0.45; // sweep cycles per clock second
uniform float freq = 1.0; // r14b (owner: own frequency slider): sweeps per cycle (1 = r13), independent of speed
uniform float width = 0.16; // band half-width (piece UV, diagonal)
uniform float gain = 0.75; // brightness added at the band centre
uniform vec3 tint = vec3(0.80, 0.90, 1.0);

varying vec4 vcol;

void vertex() {
	vcol = COLOR;
}

void fragment() {
	float a = clamp(amount, 0.0, 1.5);
	float m = texture(TEXTURE, UV).a;
	float d = (UV.x + 1.0 - UV.y) * 0.5; // 0 bottom-left .. 1 top-right
	// one sweep per cycle, then a pause (the band travels -0.4..1.4 during the first 60 % of the cycle)
	float per = 1.0 / max(freq, 0.05);
	float c = mod(t * speed + vcol.r * per, per);
	float sw = min(0.6, per * 0.9); // the sweep keeps its speed; only the pause between sweeps changes
	float p = mix(-0.4, 1.4, clamp(c / sw, 0.0, 1.0));
	float band = 1.0 - smoothstep(0.0, width, abs(d - p));
	band *= step(c, sw);
	COLOR = vec4(tint, m * band * gain * min(a, 1.0));
}
