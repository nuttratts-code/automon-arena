
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0);
uniform float con = 1.0;
void fragment() { vec4 c = texture(tex, UV); ALBEDO = clamp((c.rgb - 0.5) * con + 0.5, 0.0, 1.0) * tint; ALPHA = c.a; }
