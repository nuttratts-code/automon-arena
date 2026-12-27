# set 411zu: python patch_411zu.py  (bak-411zt -> g). Cooldown pink: lighter pink, white core, end = dark wine pink (NOT violet = multi-hit); ring "uses its skill" = pale neutral
import io
B = "D:/GitHub/automon-scratch/s411fx/bak-411zt/"
G = "D:/GitHub/automon-scratch/s411fx/g/scripts/ui/"
def do(name, edits):
    s = io.open(B + name, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in edits:
        assert s.count(a) == 1, (name, s.count(a), a[:90])
        s = s.replace(a, b)
    if crlf: s = s.replace("\n", "\r\n")
    io.open(G + name, "w", encoding="utf-8", newline="").write(s)
    print("ok", name)
do("afx_buf.gd", [
("static func color(kind: String) -> Color:\n",
 "const COOL := [Color(1.0, 0.32, 0.81), Color(0.42, 0.021, 0.237)] # 411zu: the pink was one flat neon tone; the end is a dark wine pink, not violet (= more hits)\nstatic func color(kind: String) -> Color:\n	if kind == \"cool\": return COOL[0]\n"),
("static func deep(kind: String) -> Color:\n", "static func deep(kind: String) -> Color:\n	if kind == \"cool\": return COOL[1]\n"),
])
do("battle_view.gd", [
("			stage.tint(int(kp[0]), int(kp[1]), int(kp[2]), line if lit else null)\n",
 "			if skilling and not is_picked: line = SKILL_RING\n			stage.tint(int(kp[0]), int(kp[1]), int(kp[2]), line if lit else null)\n"),
("func _cell_style(", "const SKILL_RING := Color(\"#8f97a3\") # 411zu: ring under a creature that uses its skill; was cyan = read as a shield\nfunc _cell_style("),
])
