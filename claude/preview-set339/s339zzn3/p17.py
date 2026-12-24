# set 339zzn-3: rarer grains that never touch (B3 C1 D1) · the two-colour line sways with the water (A1) · round number on the icons' bottom line
# python p17.py <game folder>   (after p16.py)
# Works from *.bak-s339zzn3 copies (made on the first run) = can run again. Undo = put the copies back.
import os, shutil, sys

G = sys.argv[1]
SH = G + '/data/ui_shop/s339p/liquid_fill.gdshader'
RB = G + '/scripts/ui/round_box.gd'


def load(p):
    if not os.path.exists(p + '.bak-s339zzn3'): shutil.copyfile(p, p + '.bak-s339zzn3')
    return open(p + '.bak-s339zzn3', encoding='utf-8', newline='').read()


def tabs(t):  # 4 spaces at the start of a line -> tab
    out = []
    for l in t.split('\n'):
        k = len(l) - len(l.lstrip(' '))
        out.append('\t' * (k // 4) + ' ' * (k % 4) + l[k:])
    return '\n'.join(out)


def cut(s, a, b, new):  # replace from a up to (not with) b
    assert s.count(a) == 1, a
    i = s.index(a); j = s.index(b, i)
    return s[:i] + tabs(new) + s[j:]


def sub(s, a, b):
    a = tabs(a)
    assert s.count(a) == 1, a
    return s.replace(a, tabs(b))


def save(p, s, nl):
    open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))


# ---------------------------------------------------------------- shader
raw = load(SH); nl = '\r\n' if '\r\n' in raw else '\n'
s = raw.replace('\r\n', '\n')
s = cut(s, '// set 339zzn-2 (owner A1 B2 C1 D4)', 'float ink(', '''// set 339zzn-2 / 339zzn-3: soda bubbles = plain square grains on one pixel grid, moving cell by cell, in the coloured part.
// round_box.gd moves them (how often, how fast, never two in touching cells); this only paints the cells it names.
const int GRAINS = 8;
uniform vec2 grains[GRAINS];       // grid cells; (-99, -99) = none
uniform float cell = 3.0;          // one grain, whole screen px
uniform vec4 px_rect = vec4(0.0, 0.0, 79.4, 68.4); // this rect on the screen, px (round_box.gd): one answer for every pixel, so no grain is cut
uniform float grain_white = 0.74;  // flat, no soft edge

// set 339zzn-3 (owner A1): the light / dark line painted in the icon sways with the water, also when the icon is full
uniform float two_y = 0.0;         // where the picture has that line (icon heights; 0 = no such line)
uniform float two_side = 0.0;      // the trophy's handles: their line sits this much lower
uniform vec3 two_diff = vec3(0.0); // light colour - dark colour in the picture
uniform float slosh = 0.0;         // ripple from pointing only (0 = at rest, then the picture is untouched)

''')
s = sub(s, '''    vec3 full = c.rgb * tint.rgb;
''', '''    vec3 pic = c.rgb;
    if (two_y > 0.0 && abs(tilt) + slosh > 0.0) {
        float was = two_y + two_side * (1.0 - smoothstep(0.10, 0.21, min(uv.x, 1.0 - uv.x))); // the line in the picture (slopes only behind the handles' holes)
        float now = was - tilt * (uv.x - 0.5)
            + slosh * sin(uv.x * 6.2832 * wave_freq + TIME * wave_speed)
            + slosh * 0.5 * sin(uv.x * 6.2832 * wave_freq * 1.9 - TIME * wave_speed * 1.3);
        if (uv.y < was - 0.02) pic -= two_diff;          // all dark first ...
        else if (uv.y < was + 0.02) pic = textureLod(TEXTURE, vec2(uv.x, was + 0.02), 0.0).rgb; // the old line's soft rows
        pic += two_diff * (1.0 - smoothstep(now - 0.004, now + 0.004, uv.y)); // ... then light above the line of this moment
        pic = mix(c.rgb, pic, smoothstep(0.0, 0.008, abs(tilt) * 0.5 + slosh)); // eases back into the untouched picture
    }
    vec3 full = pic * tint.rgb;
''')
s = cut(s, '\tfloat cell = max(1.0', '\tvec2 here = ', '')
s = sub(s, '''    vec2 here = floor(floor(fract(px_rect.xy) + UV * px_rect.zw) / cell); // the grid cell this pixel sits in
''', '''    // + 0.5: the graphics card makes 3.0 / 3.0 a hair less than 1, which moved the whole grid 1 px (grains cut at the handle's hole)
    vec2 here = floor((floor(fract(px_rect.xy) + UV * px_rect.zw) + 0.5) / cell); // the grid cell this pixel sits in
''')
s = cut(s, '\tfor (int i = 0; i < BUBBLES; i++) {', '\t\tvec2 a = (c0 * cell', '''    for (int i = 0; i < GRAINS; i++) {
        vec2 c0 = grains[i];
        if (abs(c0.x - here.x) + abs(c0.y - here.y) > 0.5) continue;
''')
s = sub(s, '''        float sy = 1.0 - level - tilt * calm * (x - 0.5); // gone at the surface
''', '''        float sy = 1.0 - level - tilt * calm * ((a.x + b.x) * 0.5 - 0.5); // gone at the surface
''')
# the last line of the shader multiplies by COLOR.a = the picture's alpha a SECOND time, without the pad: the trophy's handles are cut
# ~2 px thinner at their holes than `c.a` says, and a grain there was cut with them. The grain test now reads both.
s = sub(s, '''        for (int j = 0; j < 9; j++) inside = min(inside, ink0(TEXTURE, mix(a, b, vec2(float(j % 3), float(j / 3)) * 0.5)));
''', '''        for (int j = 0; j < 9; j++) {
            vec2 q = mix(a, b, vec2(float(j % 3), float(j / 3)) * 0.5);
            inside = min(inside, min(ink0(TEXTURE, q), ink0(TEXTURE, q * (1.0 - 2.0 * pad) + vec2(pad)))); // 2nd = the icon is cut by its own unpadded picture too (COLOR.a below)
        }
''')
assert 'fizz' not in s and 'BUBBLES' not in s and 'rnd(' not in s
save(SH, s, nl)

# ---------------------------------------------------------------- script
raw = load(RB); nl = '\r\n' if '\r\n' in raw else '\n'
s = raw.replace('\r\n', '\n')
s = cut(s, '@export_group("Fizz")', 'const TXT := ', '''@export_group("Fizz")              # 339zzn .. 339zzn-3: soda bubbles (square pixel grains) in the coloured part
@export var fizz_every := 12.0     # s between two grains of one icon at rest (owner B3), x 0.7-1.3 by chance
@export var fizz_every_point := 1.0 # s between two grains while pointed at (owner C1)
@export var fizz_fast := 1.3       # rise speed while pointed at (1 = rest)
@export var fizz_in := 0.18        # s
@export var fizz_out := 0.7        # s
@export var fizz_apart := 3.0      # at rest heart and trophy never start a grain within this many s of each other
@export var grain := 0.0467        # one grain, icon heights: 3 screen px at 1920, always whole px

''')
s = sub(s, '''# per icon: [node, level now, tilt, tilt speed, pointed at 0..1, bubble clock]
var _wins_s := {"node": "Wins", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "ft": 3.0}
var _lives_s := {"node": "Lives", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "ft": 8.0}
''', '''const GRAINS := 8 # = the shader's
const NO_CELL := Vector2(-99, -99)
# 339zzn-3: the light / dark line painted in each icon: height, how much lower on the trophy's handles, light - dark (measured in the PNG)
const TWO := {"Wins": [0.218, 0.056, Vector3(31, 32, 32) / 255.0], "Lives": [0.2406, 0.0, Vector3(36, 50, 48) / 255.0]}

# per icon: node, level now, tilt, tilt speed, pointed at 0..1, pointed at now, s to the next grain, s since the last one, the grains
var _wins_s := {"node": "Wins", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "on": false, "next": 8.0, "ago": 99.0, "gr": []}
var _lives_s := {"node": "Lives", "lv": -1.0, "t": 0.0, "v": 0.0, "f": 0.0, "on": false, "next": 2.0, "ago": 99.0, "gr": []}
var _ink := {} # icon -> its picture on the CPU (where a grain can rise)
var _rng := RandomNumberGenerator.new() # its own dice: never touches the game's
''')
s = sub(s, '''    rn.size = Vector2(cw, sn.y); rn.position = Vector2(left_pad, top + sl.y + text_gap)
''', '''    rn.size = Vector2(cw, sn.y) # 339zzn-3 (owner): the number stands on the bottom line of the trophy and the heart
    rn.position = Vector2(left_pad, yc + icon_h / 2.0 - rn.get_theme_font("font").get_ascent(rn.get_theme_font_size("font_size")) + num_nudge_y)
''')
s = sub(s, '''@export var text_ink_trim := 2.0 ''', '''@export var num_nudge_y := 0.35    # 339zzn-3: font rounding, measured (1920, 1600, 1366)
@export var text_ink_trim := 2.0 ''')
s = cut(s, '\t\t\ts.ft += dt * lerpf(', '\t_tip(hover)', '''            var pr := _drawn(n)
            mat.set_shader_parameter("px_rect", Vector4(pr.position.x, pr.position.y, pr.size.x, pr.size.y)) # 339zzn-2: the grains sit on whole screen px
            _fizz(s, n, mat, over, pr, dt)
            var two: Array = TWO[s.node]
            mat.set_shader_parameter("two_y", two[0])
            mat.set_shader_parameter("two_side", two[1])
            mat.set_shader_parameter("two_diff", two[2])
            mat.set_shader_parameter("slosh", absf(s.v) * wave_per_speed)
''')
s = sub(s, '''func _tip(which: String) -> void:
''', '''# where Godot really paints a node, screen px: with "snap controls to pixels" every parent's place is rounded to whole units first,
# which get_global_transform() does not tell (the icons sit 1-2 px off it at 1920)
func _drawn(n: Control) -> Rect2:
    var t := Transform2D.IDENTITY
    var c: Node = n
    while c is CanvasItem:
        var l: Transform2D = c.get_transform()
        if c is Control and get_viewport().gui_snap_controls_to_pixels:
            l.origin = (l.origin + Vector2(0.5, 0.5)).floor()
        t = l * t
        if c.top_level:
            break
        c = c.get_parent()
    return get_viewport().get_final_transform() * n.get_canvas_transform() * t * Rect2(Vector2.ZERO, n.size)

# 339zzn-3: now and then one grain rises from the bottom of the icon to the water line. A grain only enters a cell when no other
# grain is in it or next to it (sides and corners); until then it waits, so it never blinks.
func _fizz(s: Dictionary, n: TextureRect, mat: ShaderMaterial, over: bool, pr: Rect2, dt: float) -> void:
    var ink := pr.size * (1.0 - 2.0 * icon_pad)
    var org := (pr.position - pr.position.floor()) + pr.size * icon_pad
    var cell := maxf(1.0, floorf(grain * ink.y + 0.5))
    s.ago += dt
    s.next -= dt
    if over != s.on:
        s.on = over
        s.next = 0.1 if over else fizz_every * _rng.randf_range(0.7, 1.3)
    if s.next <= 0.0:
        var other: Dictionary = _lives_s if s.node == "Wins" else _wins_s
        if not over and other.ago < fizz_apart:
            s.next = fizz_apart - other.ago
        else:
            var g := _new_grain(s, n, org, ink, cell)
            if g.is_empty():
                s.next = 0.2
            else:
                s.gr.append(g)
                s.ago = 0.0
                s.next = (fizz_every_point if over else fizz_every) * _rng.randf_range(0.7, 1.3)
    var speed := lerpf(1.0, fizz_fast, s.f)
    for g: Dictionary in s.gr.duplicate(): # oldest first
        var k: float = g.k + g.v * speed * dt / g.len
        var y: float = g.y0 - g.len * pow(k, 1.2)
        var x: float = g.x + 0.012 * sin(k * 16.0 * g.len + g.ph) - s.t * 0.6 * (g.y0 - y)
        if k >= 1.0 or y < _surface(s, x):
            s.gr.erase(g)
            continue
        var c := ((org + Vector2(x, y) * ink) / cell).floor()
        for to: Vector2 in [c, Vector2(g.c.x, c.y), Vector2(c.x, g.c.y)]:
            if _alone(s, g, to):
                if to.y == c.y: g.k = k
                g.c = to
                break
    var out := PackedVector2Array()
    for i in GRAINS:
        out.append(s.gr[i].c if i < s.gr.size() else NO_CELL)
    mat.set_shader_parameter("grains", out)
    mat.set_shader_parameter("cell", cell)

func _surface(s: Dictionary, x: float) -> float: # the water line at x, as in the shader without the ripple
    return 1.0 - s.lv + s.t * clampf(minf(s.lv, 1.0 - s.lv) * 6.0, 0.0, 1.0) * (x - 0.5)

func _alone(s: Dictionary, me: Dictionary, c: Vector2) -> bool:
    for o: Dictionary in s.gr:
        if not is_same(o, me) and maxf(absf(o.c.x - c.x), absf(o.c.y - c.y)) < 2.0:
            return false
    return true

func _new_grain(s: Dictionary, n: TextureRect, org: Vector2, ink: Vector2, cell: float) -> Dictionary:
    if s.gr.size() >= GRAINS or s.lv <= 0.0:
        return {}
    var runs: Array[Vector3] = [] # x, top, bottom of the coloured part in that column
    var longest := 0.0
    for i in 24:
        var x := _rng.randf_range(0.06, 0.94)
        var r := _column(s, n, x)
        runs.append(Vector3(x, r.x, r.y))
        longest = maxf(longest, r.y - r.x)
    for r in runs:
        var l := r.z - r.y
        if l < maxf(longest * 0.35, 3.0 * cell / ink.y):
            continue # too short a way up
        var g := {"x": r.x, "y0": r.z, "len": l, "k": 0.0, "v": _rng.randf_range(0.17, 0.27), "ph": _rng.randf() * TAU}
        g.c = ((org + Vector2(r.x, r.z) * ink) / cell).floor()
        if _alone(s, g, g.c):
            return g
    return {}

# the first unbroken piece of icon below the water line in column x: (top, bottom), icon heights
func _column(s: Dictionary, n: TextureRect, x: float) -> Vector2:
    if not _ink.has(s.node):
        var im := n.texture.get_image()
        if im != null and im.is_compressed():
            im.decompress()
        _ink[s.node] = im
    var pic: Image = _ink[s.node]
    var top := _surface(s, x)
    if pic == null or pic.is_empty(): # no picture (headless)
        return Vector2(top, 0.9)
    var h := pic.get_height()
    var px := clampi(int(x * pic.get_width()), 0, pic.get_width() - 1)
    var y := clampi(int(top * h), 0, h)
    while y < h and pic.get_pixel(px, y).a < 0.9: y += 1
    var a := y
    while y < h and pic.get_pixel(px, y).a >= 0.9: y += 1
    return Vector2(float(a) / h, float(y) / h)

func _tip(which: String) -> void:
''')
assert 'fizz_t"' not in s and 's.ft' not in s and 'fizz_rest' not in s
save(RB, s, nl)
print('p17 ok')
