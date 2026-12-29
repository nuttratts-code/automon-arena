# set 339zzn-2: soda bubbles -> square pixel grains (owner A1 B2 C1 D4). python p16.py <game folder>
# Works from *.bak-s339zzn2 copies (made on the first run) = can run again. Undo = put the copies back.
import os, shutil, sys

G = sys.argv[1]
SH = G + '/data/ui_shop/s339p/liquid_fill.gdshader'
RB = G + '/scripts/ui/round_box.gd'


def load(p):
    if not os.path.exists(p + '.bak-s339zzn2'): shutil.copyfile(p, p + '.bak-s339zzn2')
    return open(p + '.bak-s339zzn2', encoding='utf-8', newline='').read()


def cut(s, a, b, new):  # replace from a up to (not with) b
    assert s.count(a) == 1, a
    i = s.index(a); j = s.index(b, i)
    return s[:i] + new + s[j:]


def sub(s, a, b):
    assert s.count(a) == 1, a
    return s.replace(a, b)


raw = load(SH); nl = '\r\n' if '\r\n' in raw else '\n'
s = raw.replace('\r\n', '\n')
s = cut(s, '// set 339zzn (owner C1 D1)', 'float rnd(', '''// set 339zzn-2 (owner A1 B2 C1 D4): soda bubbles = plain square grains on one pixel grid, moving cell by cell, in the coloured part;
// pointed at = more of them, faster, leaning with the water (no light in the water)
uniform float fizz_t = 0.0;        // bubble clock (round_box.gd)
uniform float fizz : hint_range(0.0, 1.0) = 0.4; // share of the grains alive
uniform float grain = 0.0467;      // one grain, in icon heights: 3 screen px at 1920x1061, always whole px
uniform vec4 px_rect = vec4(0.0, 0.0, 79.4, 68.4); // this rect on the screen, px (round_box.gd): one answer for every pixel, so no grain is cut
uniform float grain_white = 0.74;  // flat, no soft edge
const int BUBBLES = 16;

''')
s = cut(s, '\t// light in the water', '\t// 1 px dark outline', '''\tvec2 ink_px = px_rect.zw * (1.0 - 2.0 * pad);       // the icon's size, screen px
	vec2 org = fract(px_rect.xy) + px_rect.zw * pad;    // the icon's corner, counted from the rect's first whole px
	float cell = max(1.0, floor(grain * ink_px.y + 0.5)); // whole px: every grain has the same size at every window size
	vec2 here = floor(floor(fract(px_rect.xy) + UV * px_rect.zw) / cell); // the grid cell this pixel sits in
	float bub = 0.0;
	for (int i = 0; i < BUBBLES; i++) {
		float n = float(i);
		if ((n + 0.5) / float(BUBBLES) > fizz) break;
		float t = fizz_t * mix(0.15, 0.25, rnd(n + 1.0)) + rnd(n + 40.0);
		float k = fract(t);                              // 0 = bottom, 1 = top
		float s = n * 7.0 + mod(floor(t), 64.0) * 3.7;   // a new place on every trip
		float y = 1.04 - 1.08 * pow(k, 1.2);
		float x = 0.06 + 0.88 * rnd(s) + 0.012 * sin(k * 16.0 + n) + tilt * 0.6 * k;
		vec2 c0 = floor((org + vec2(x, y) * ink_px) / cell);
		if (c0 != here) continue;
		vec2 a = (c0 * cell - 1.0 - org) / ink_px;       // the grain + 1 px around it must be icon, never on the outline
		vec2 b = ((c0 + 1.0) * cell + 1.0 - org) / ink_px;
		float inside = 1.0;
		for (int j = 0; j < 9; j++) inside = min(inside, ink0(TEXTURE, mix(a, b, vec2(float(j % 3), float(j / 3)) * 0.5)));
		float sy = 1.0 - level - tilt * calm * (x - 0.5); // gone at the surface
		if (inside > 0.9 && a.y > sy) bub = 1.0;
	}
	col = mix(col, vec3(1.0), bub * wet * grain_white);
''')
s = sub(s, 'void fragment() {', '''float ink0(sampler2D tex, vec2 uv) { // same, safe inside a loop (no automatic mipmap)
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return 0.0;
	return textureLod(tex, uv, 0.0).a;
}

void fragment() {''')
assert 'stir' not in s and 'TEXTURE_PIXEL_SIZE' not in s
open(SH, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))

raw = load(RB); nl = '\r\n' if '\r\n' in raw else '\n'
s = raw.replace('\r\n', '\n')
s = sub(s, '\t\t\tmat.set_shader_parameter("stir", s.f)\n',
        '\t\t\tvar pr := get_viewport().get_final_transform() * n.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, n.size)\n'
        '\t\t\tmat.set_shader_parameter("px_rect", Vector4(pr.position.x, pr.position.y, pr.size.x, pr.size.y)) # 339zzn-2: the grains sit on whole screen px\n')
s = sub(s, '# 339zzn (owner C1 D1): soda bubbles in the coloured part, always; more and faster while pointed at',
        '# 339zzn / 339zzn-2: soda bubbles (square pixel grains) in the coloured part, always; more and faster while pointed at')
open(RB, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))
print('ok')
