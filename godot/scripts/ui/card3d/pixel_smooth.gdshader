// Set 339t round 6 (owner B1: the creature "shakes" while it slides). Claude's own code, no outside source.
// Pixel art moved by fractions of a pixel with nearest sampling jumps a whole column at a time (edges pop, pixel widths
// alternate). This keeps every art pixel a sharp square but blends only the last ~1 screen pixel of each edge, so the
// picture can slide smoothly. Needs the node's texture filter = linear. tint/modulate kept.
shader_type canvas_item;

// r13c (owner: the sliding creature must stay inside the frame): window mode cuts the creature by the real body
// window (card3d.gd win_vp, same size + transform as the card viewport → SCREEN_UV lines up)
uniform sampler2D win_tex : filter_linear, repeat_disable;
uniform bool use_win = false;
uniform float soft = 1.0; // set 342d (owner B1): share of the ~1 px edge blend — card3d.gd: 0 when the card lies flat (sharp as the still card), 1 once it tilts
uniform vec2 shift = vec2(0.0); // set 342b: parallax slide in local units (card3d.gd), so the node itself never moves (its viewport snaps)
varying vec4 vcol; // modulate only — in fragment() COLOR already holds texture × modulate

void vertex() {
	vcol = COLOR;
	VERTEX += shift;
}

void fragment() {
	vec2 ts = vec2(textureSize(TEXTURE, 0));
	vec2 px = UV * ts - 0.5;
	vec2 fw = max(fwidth(px) * soft, vec2(1e-4));
	vec2 f = fract(px);
	vec2 st = clamp((f - 0.5) / fw + 0.5, 0.0, 1.0);
	vec2 uv = (floor(px) + 0.5 + st) / ts;
	COLOR = texture(TEXTURE, uv) * vcol;
	if (use_win) {
		COLOR.a *= texture(win_tex, SCREEN_UV).a;
	}
}
