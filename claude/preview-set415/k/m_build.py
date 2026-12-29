# set 415m: (1) the floor ring of a boss lies where the boss stands, not on its first cell (2) B5 shows its head in the fight log.
# usage: python -I m_build.py <game root>   (backup: automon-scratch/s339zzf/bak-415m-scripts)
import os
import sys

ROOT = sys.argv[1]


def edit(name, pairs):
    p = os.path.join(ROOT, "scripts", "ui", name)
    t = open(p, encoding="utf-8", newline="").read()
    for a, b in pairs:
        assert t.count(a) == 1, (name, t.count(a), a[:70])
        t = t.replace(a, b)
    open(p, "w", encoding="utf-8", newline="").write(t)


edit("stage3d.gd", [
    ("func tint(side: int, row: int, lane: int, col: Variant) -> void:\n",
     "func tint(side: int, row: int, lane: int, col: Variant, at: Variant = null) -> void: # at (415m) = where the ring lies when not on its own slot (a boss on several cells)\n"),
    ("\t\tlit.erase(rk)\n\t_rim_show(rk)\n",
     "\t\tlit.erase(rk)\n"
     "\tvar rim: Variant = rims.get(rk)\n"
     "\tif rim != null and is_instance_valid(rim):\n"
     "\t\tvar p: Vector3 = at if at is Vector3 else slot_pos(side, row, lane)\n"
     "\t\t(rim as Node3D).position = Vector3(p.x, (rim as Node3D).position.y, p.z)\n"
     "\t_rim_show(rk)\n"),
    ("\"home\": home, \"side\": side, \"cid\": cid,\n", "\"home\": home, \"feet\": feet, \"side\": side, \"cid\": cid,\n"),
])

edit("battle_view.gd", [
    ("\t\t\tstage.tint(int(kp[0]), int(kp[1]), int(kp[2]), line if lit else null)\n",
     "\t\t\tstage.tint(int(kp[0]), int(kp[1]), int(kp[2]), line if lit else null, _boss_feet(cell) if lit else null)\n"
     "\n"
     "func _boss_feet(cell: PanelContainer) -> Variant: # 415m: a boss stands in the middle of its cells, its ring lies there too (null = the cell's own slot)\n"
     "\tfor v in units.values():\n"
     "\t\tif v.get(\"cells\") is Array and v.get(\"cell\") == cell:\n"
     "\t\t\tvar on: Variant = stage.unit(\"battle\", v[\"uid\"])\n"
     "\t\t\treturn on[\"feet\"] if on != null else null\n"
     "\treturn null\n"),
])

edit("fight_log.gd", [
    ("func _pic_image(id: int, left: bool, kind: String) -> Image:\n",
     "const LOOK := {\"B5\": Vector2i(7, 11)} # 415m: its wings are above its head: the row looks this many dots further towards its face and down\n"
     "func _pic_image(id: int, left: bool, kind: String) -> Image:\n"),
    ("\tbox.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((box.get_width() - im.get_width()) / 2, maxi(0, box.get_height() - im.get_height())))\n"
     "\tif im.get_height() > box.get_height():",
     "\tvar look: Vector2i = LOOK.get(str(u[\"id\"]), Vector2i.ZERO) * s\n"
     "\tif left: look.x = -look.x # the face is towards the middle\n"
     "\tbox.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((box.get_width() - im.get_width()) / 2 + look.x, maxi(0, box.get_height() - im.get_height()) - look.y))\n"
     "\tif look.x != 0 and (im.get_width() - box.get_width()) / 2 + absi(look.x) > 0: # its back goes on past the room: the last dots melt away there too\n"
     "\t\tvar soft := 10 * s\n"
     "\t\tfor i in mini(soft, box.get_width()):\n"
     "\t\t\tvar a := _sm((float(i / s) + 0.5) * s / soft)\n"
     "\t\t\tfor y in box.get_height():\n"
     "\t\t\t\tvar x := i if left else box.get_width() - 1 - i\n"
     "\t\t\t\tvar c := box.get_pixel(x, y)\n"
     "\t\t\t\tc.a *= a\n"
     "\t\t\t\tbox.set_pixel(x, y, c)\n"
     "\tif im.get_height() - look.y > box.get_height():"),
])
print("ok")
