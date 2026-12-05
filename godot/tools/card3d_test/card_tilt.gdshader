// Set 339t (owner A1 B1 C1, 5 Dec): shows the flat shop card (rendered into a SubViewport) as a card tilted in 3D.
// Claude's own code, no outside source. For every pixel of this rect: cast a ray from a camera in front of the card, hit the
// rotated card plane, read the card picture there (perspective-correct). Outside the card = transparent.
shader_type canvas_item;
render_mode blend_premul_alpha;

uniform sampler2D card_tex : filter_linear, repeat_disable;
// round 7 (window): the card body is drawn flat behind the card (bg_tex, this rect's UV) and seen only through the window
// shape (mask_tex, card UV). Viewport pictures are premultiplied (drawn onto a clear target).
uniform sampler2D bg_tex : filter_linear, repeat_disable;
uniform sampler2D mask_tex : filter_linear, repeat_disable;
uniform sampler2D frame_tex : filter_linear, repeat_disable; // round 9b: the Frame art alone = where light/shade falls
uniform sampler2D back_tex : filter_linear, repeat_disable; // the card's shadow, under the far fire
uniform bool use_bg = false;
uniform vec2 rect_size = vec2(160.0, 150.0); // this rect, UI units
uniform vec2 card_size = vec2(120.0, 112.0); // the card plane (= the SubViewport area), UI units
uniform float rot_x = 0.0; // radians, + = bottom edge goes away
uniform float rot_y = 0.0; // radians, + = right edge goes away
uniform float dist = 420.0; // camera distance in UI units (smaller = stronger perspective)
// round 9 (owner E1 F3 G1): light/shade on the FRAME only — the edge tilting toward the viewer gets lighter, the edge
// tilting away darker. shade = brightness change at an edge at full tilt (0.35 = 35 %). Only where the Frame art is
// (frame_tex), so the far fire, creature, mark and stats keep their colours.
uniform float shade = 0.35;
// round 9b (owner I1): plus a light rim on the frame's outer edge on the side tilting toward the viewer.
uniform float rim_px = 3.0; // rim width, UI units
uniform float max_rot = 0.1745; // radians of full tilt (max_tilt_deg)

void fragment() {
	vec2 p = (UV - 0.5) * rect_size;
	vec3 r = vec3(p, dist);
	float cx = cos(rot_x);
	float sx = sin(rot_x);
	float cy = cos(rot_y);
	float sy = sin(rot_y);
	vec3 u = vec3(cy, 0.0, sy); // card x axis after the turn
	vec3 v = vec3(-sx * sy, cx, sx * cy); // card y axis (down)
	vec3 n = vec3(-cx * sy, -sx, cx * cy); // card normal
	vec3 c = vec3(0.0, 0.0, dist);
	float t = dot(c, n) / dot(r, n);
	vec3 hit = r * t - c;
	vec2 cuv = vec2(dot(hit, u), dot(hit, v)) / card_size + 0.5;
	if (cuv.x < 0.0 || cuv.x > 1.0 || cuv.y < 0.0 || cuv.y > 1.0 || t <= 0.0) {
		COLOR = vec4(0.0);
	} else {
		vec4 c = texture(card_tex, cuv);
		float m = texture(mask_tex, cuv).a;
		float f = texture(frame_tex, cuv).a;
		float lean = -((cuv.x - 0.5) * 2.0 * rot_y + (cuv.y - 0.5) * 2.0 * rot_x) / max(max_rot, 0.001);
		c.rgb = clamp(c.rgb * (1.0 + shade * lean * f), vec3(0.0), vec3(c.a));
		vec2 tl = vec2(rot_y, rot_x);
		float tlen = length(tl) / max(max_rot, 0.001);
		if (tlen > 0.001) {
			vec2 o = -normalize(tl) * rim_px / card_size;
			float rim = f * (1.0 - texture(mask_tex, cuv + o).a) * min(tlen, 1.0);
			c.rgb = min(c.rgb + vec3(rim * shade * 1.2), vec3(c.a));
		}
		if (use_bg) {
			vec4 under = texture(bg_tex, UV) * m;
			under += texture(back_tex, cuv) * (1.0 - under.a);
			c += under * (1.0 - c.a);
		}
		COLOR = c;
	}
}
