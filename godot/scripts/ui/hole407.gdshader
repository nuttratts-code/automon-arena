// set 407 T1: bars, tags and marks of the fight are not drawn where the open detail panel stands (battle_team.gd set_hole)
shader_type canvas_item;
uniform vec4 hole = vec4(-1.0);   // left, top, right, bottom in SCREEN_UV
void fragment() {
	if (SCREEN_UV.x >= hole.x && SCREEN_UV.y >= hole.y && SCREEN_UV.x < hole.z && SCREEN_UV.y < hole.w) discard;
}
