// set 323: a tribe coin that has not reached a tier yet = grey (sample set 321 _rows321)
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(vec3(g * 0.75), c.a);
}
