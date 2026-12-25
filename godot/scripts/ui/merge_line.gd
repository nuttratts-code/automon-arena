extends RefCounted
# set 339zzm (owner, 24 Dec): the two metals of the "these will merge" line. Level of the copies → [head, tail].
const METAL := {1: [Color8(232, 238, 246), Color8(118, 124, 136)], 2: [Color8(255, 214, 70), Color8(168, 104, 14)]} # 2 stars grey · 3 stars gold

static func dress(m: ShaderMaterial, k: float, lv: int, pre := "") -> void:
	var c: Array = METAL[clampi(lv, 1, 2)]
	m.set_shader_parameter(pre + "k", k)
	m.set_shader_parameter(pre + "hi", c[0])
	m.set_shader_parameter(pre + "lo", c[1])
