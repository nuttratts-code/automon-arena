shader_type spatial;
render_mode blend_mul, unshaded, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D shade : filter_linear_mipmap;
void fragment() { ALBEDO = texture(shade, UV).rgb; }
