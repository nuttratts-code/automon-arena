# set 415n: (A1) burn / shock put on = the total jumps big after the strike's light is gone and stays big a moment, the old total stands until then
# (B1) the part of the HP bar just lost stays cream, then runs out (B2 = D1) a creature that falls flashes white, shakes, turns dark.
# usage: python -I n_build.py <game root>   (backup: automon-scratch/s339zzf/bak-415n-scripts)
import os
import shutil
import sys

ROOT = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))


def edit(name, pairs):
    p = os.path.join(ROOT, "scripts", "ui", name)
    t = open(p, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in t else "\n"
    for a, b in pairs:
        a, b = a.replace("\n", nl), b.replace("\n", nl)
        assert t.count(a) == 1, (name, t.count(a), a[:80])
        t = t.replace(a, b)
    open(p, "w", encoding="utf-8", newline="").write(t)


def cut(name, start, end, new):
    p = os.path.join(ROOT, "scripts", "ui", name)
    t = open(p, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in t else "\n"
    assert t.count(start) == 1 and t.count(end) == 1, (name, start[:60], t.count(start), t.count(end))
    i, j = t.index(start), t.index(end)
    assert i < j
    open(p, "w", encoding="utf-8", newline="").write(t[:i] + new.replace("\n", nl) + t[j:])


for f in ["afx_fall.gd", "fall_white.gdshader"]: shutil.copyfile(os.path.join(HERE, f), os.path.join(ROOT, "scripts", "ui", f))

edit("attack_fx.gd", [
    ("const REV := preload(\"res://scripts/ui/afx_rev.gd\") # 411zi\n",
     "const REV := preload(\"res://scripts/ui/afx_rev.gd\") # 411zi\n"
     "const FALL := preload(\"res://scripts/ui/afx_fall.gd\") # 415n\n"
     "var falls: Array = [] # 415n: creatures falling right now\n"),
    ("# 411x: hurt = a fast shake left and right",
     "func fall(group: String, id: Variant, away: float) -> void: # 415n\n"
     "\tFALL.add(self, group, id, away)\n\n"
     "# 411x: hurt = a fast shake left and right"),
    ("\tREV.clear(self)\n", "\tREV.clear(self)\n\tFALL.clear(self)\n"),
    ("\tm.set_instance_shader_parameter(\"fade\", 0.0)\n", "\tm.set_instance_shader_parameter(\"fade\", 0.0)\n\tm.material_overlay = FALL.white(null)\n"),
    ("not bufs.is_empty() or not revs.is_empty()):", "not bufs.is_empty() or not revs.is_empty() or not falls.is_empty()):"),
    ("\tREV.step(self, dt)\n\t_draw()\n\t_jerk_draw()\n", "\tREV.step(self, dt)\n\tFALL.step(self, dt)\n\t_draw()\n\t_jerk_draw()\n\tFALL.draw(self)\n"),
])

edit("battle_view.gd", [
    # B2
    ("\t\t\t\t_say(TH.ui_text(\"t_down\", {\"who\": _nm(e[\"who\"])}), e)\n",
     "\t\t\t\tif not fast and afx != null and is_instance_valid(afx): afx.fall(\"battle\", int(e[\"who\"]), -1.0 if int(v[\"side\"]) == 0 else 1.0) # 415n\n"
     "\t\t\t\t_say(TH.ui_text(\"t_down\", {\"who\": _nm(e[\"who\"])}), e)\n"),
    # B1: after "skip to the end" nothing runs out
    ("\t\tapply(events[idx])\n\t\tidx += 1\n\tfast = false\n",
     "\t\tapply(events[idx])\n\t\tidx += 1\n"
     "\tfor v in units.values(): # 415n: after a skip the bars and marks just show the end\n"
     "\t\tfor k in [\"trail\", \"mk_burn\", \"mk_shock\"]: v.erase(k)\n"
     "\tfast = false\n"),
])
cut("battle_view.gd", "# 411zzp (owner A1 B1 C1 D2): burn / shock put on", "# 411zzo (owner A1 B1 C1 D1): px per dot",
    "# 415n (owner A1 + B1, replaces the 0.12 s jump of 411zzp): burn / shock put on = the total at the creature's marks waits until the strike's light is gone,\n"
    "# then jumps big and stays so for a moment. The old total stands until then; several puts during the wait = one jump. At x8 x16 there is no strike = no wait.\n"
    "# Drawn and counted by battle_team.gd (_run_jumps, _marks_of). Going down (burnLeft, steal, hits) = no jump.\n"
    "const MARK_WAIT := 0.35\n"
    "func _mark_jump(v: Dictionary, kind: String, before: float) -> void:\n"
    "\tif fast: return   # skip to the end\n"
    "\tvar q: Dictionary = v.get_or_add(\"mk_\" + kind, {\"shown\": before, \"wait\": -1.0, \"hold\": -1.0})   # wait = time left, hold = time since the jump, -1 = none\n"
    "\tif float(q[\"wait\"]) >= 0.0: return\n"
    "\tif speed < 8.0: q[\"wait\"] = MARK_WAIT\n"
    "\telif float(q[\"hold\"]) < 0.0: q[\"wait\"] = 0.0\n\n")
edit("battle_view.gd", [
    ("\t\t\t\tv[k] = float(e[\"total\"])\n\t\t\t\t_mark_jump(v, k)\n",
     "\t\t\t\tvar before: float = v[k]\n\t\t\t\tv[k] = float(e[\"total\"])\n\t\t\t\t_mark_jump(v, k, before)\n"),
])

cut("battle_team.gd", "# 411zzp (owner E2): a mark that was put on starts at 30 px", "func _mark411(",
    "# 415n (owner A1): a mark that was put on is twice its own size for JUMP_HOLD, then goes back in two steps. From x2 on everything takes half the time.\n"
    "# Baked symbols and real font sizes, no scaling.\n"
    "const JUMP_HOLD := 0.40\n"
    "const JUMP_STEP := 0.05\n"
    "const JUMP_PX := [40.0, 30.0, 25.0]\n"
    "const JUMP_FS := [18, 14, 11]\n\n"
    "func _run_jumps(d: float) -> void:\n"
    "\tvar dt := d * clampf(float(view.speed), 0.0, 2.0)\n"
    "\tfor v in view.units.values():\n"
    "\t\tfor kd in MK_COL:\n"
    "\t\t\tvar q: Variant = v.get(\"mk_\" + String(kd))\n"
    "\t\t\tif q == null: continue\n"
    "\t\t\tvar now := float(v.get(kd, 0.0))\n"
    "\t\t\tif v.get(\"down\") == true:   # it fell during the wait: no jump\n"
    "\t\t\t\tv.erase(\"mk_\" + String(kd))\n"
    "\t\t\t\tcontinue\n"
    "\t\t\tif float(q[\"hold\"]) >= 0.0:\n"
    "\t\t\t\tq[\"hold\"] = float(q[\"hold\"]) + dt\n"
    "\t\t\t\tif float(q[\"hold\"]) >= JUMP_HOLD + 2.0 * JUMP_STEP - 0.001: q[\"hold\"] = -1.0\n"
    "\t\t\tif float(q[\"wait\"]) >= 0.0:\n"
    "\t\t\t\tq[\"wait\"] = float(q[\"wait\"]) - dt\n"
    "\t\t\t\tif float(q[\"wait\"]) <= 0.001:\n"
    "\t\t\t\t\tq[\"wait\"] = -1.0\n"
    "\t\t\t\t\tif now > 0.0: q[\"hold\"] = 0.0\n"
    "\t\t\tq[\"shown\"] = minf(float(q[\"shown\"]), now) if float(q[\"wait\"]) >= 0.0 else now\n"
    "\t\t\tif float(q[\"wait\"]) < 0.0 and float(q[\"hold\"]) < 0.0: v.erase(\"mk_\" + String(kd))\n\n"
    "func _shown(v: Dictionary) -> Array:   # burn / shock as the field shows them now: the old total while a put waits\n"
    "\tvar out := []\n"
    "\tfor kd in [\"shock\", \"burn\"]:\n"
    "\t\tvar q: Variant = v.get(\"mk_\" + kd)\n"
    "\t\tvar n := float(v.get(kd, 0.0)) if q == null else float(q[\"shown\"])\n"
    "\t\tif n > 0.0: out.append([kd, R_num(n)])\n"
    "\treturn out\n\n"
    "# 415n (owner B1 C1): the part of the HP just lost stays cream for TRAIL_HOLD (every new loss holds it again, TRAIL_MAX at most), then runs out.\n"
    "const TRAIL_COL := Color(\"#f6e7c3\", 0.97)\n"
    "const TRAIL_HOLD := 0.35\n"
    "const TRAIL_MAX := 0.90\n"
    "const TRAIL_RUN := 0.30   # s for what is left to run out\n"
    "func _run_trail(d: float) -> void:\n"
    "\tvar dt := d * clampf(float(view.speed), 0.0, 4.0)\n"
    "\tfor v in view.units.values():\n"
    "\t\tvar hp := maxf(0.0, float(v[\"hp\"]))\n"
    "\t\tvar q: Dictionary = v.get_or_add(\"trail\", {\"at\": hp, \"hp\": hp, \"wait\": 0.0, \"age\": 0.0, \"run\": 0.0})\n"
    "\t\tif float(q[\"at\"]) <= hp:   # nothing lost, or healed over it\n"
    "\t\t\tq[\"at\"] = hp\n"
    "\t\t\tq[\"hp\"] = hp\n"
    "\t\t\tq[\"age\"] = 0.0\n"
    "\t\t\tcontinue\n"
    "\t\tif hp < float(q[\"hp\"]) and float(q[\"age\"]) < TRAIL_MAX:\n"
    "\t\t\tq[\"wait\"] = TRAIL_HOLD\n"
    "\t\tif hp < float(q[\"hp\"]): q[\"run\"] = 0.0\n"
    "\t\tq[\"hp\"] = hp\n"
    "\t\tq[\"age\"] = float(q[\"age\"]) + dt\n"
    "\t\tq[\"wait\"] = float(q[\"wait\"]) - dt\n"
    "\t\tif float(q[\"wait\"]) > 0.0: continue\n"
    "\t\tif float(q[\"run\"]) <= 0.0: q[\"run\"] = (float(q[\"at\"]) - hp) / TRAIL_RUN\n"
    "\t\tq[\"at\"] = maxf(hp, float(q[\"at\"]) - float(q[\"run\"]) * dt)\n\n"
    "func _trail_of(v: Dictionary) -> float:\n"
    "\treturn float(v[\"trail\"][\"at\"]) if v.has(\"trail\") else 0.0\n\n")

edit("battle_team.gd", [
    ("\t_run_jumps(_d)\n", "\t_run_jumps(_d)\n\t_run_trail(_d)\n"),
    ("\t\tvar num := _row1(v).filter(func(q: Array) -> bool: return MK_COL.has(q[0]))\n\t\tvar ef := _effects(v)\n\t\tif num.is_empty() and ef.is_empty(): continue\n",
     "\t\tvar num := _shown(v)\n\t\tvar ef := _effects(v)\n\t\tif num.is_empty() and ef.is_empty(): continue\n"),
    ("\t\tif v.get(\"jump_\" + kd, []).is_empty(): _mark411(kd, String(num[i][1]), x, cy, own, 20.0, 9)\n\t\telse: big.append([kd, String(num[i][1]), cy])\n",
     "\t\tvar q: Variant = v.get(\"mk_\" + kd)\n"
     "\t\tif q == null or float(q[\"hold\"]) < 0.0: _mark411(kd, String(num[i][1]), x, cy, own, 20.0, 9)\n"
     "\t\telse:\n"
     "\t\t\tvar n := clampi(int(floorf((float(q[\"hold\"]) - JUMP_HOLD + 0.001) / JUMP_STEP)) + 1, 0, 2)\n"
     "\t\t\tvar up := -1.0 if i == 0 and top == 0 else 1.0 if i == num.size() - 1 else 0.0   # it grows away from its neighbour\n"
     "\t\t\tbig.append([kd, String(num[i][1]), cy + (_px407((float(JUMP_PX[n]) - 20.0) * 0.5) * up if num.size() + top > 1 else 0.0), n])\n"),
    ("\t\tvar q: Array = v[\"jump_\" + String(m[0])]\n\t\tvar n := 0 if float(q[0][\"t\"]) < JUMP_T * 0.5 - 0.001 else 1\n", "\t\tvar n := int(m[3])\n"),
    ("\t\t_mark411(String(m[0]), String(m[1]) if q.size() == 1 else R_num(float(q[0][\"total\"])), xb, float(m[2]), own, JUMP_PX[n], JUMP_FS[n])\n",
     "\t\t_mark411(String(m[0]), String(m[1]), xb, float(m[2]), own, JUMP_PX[n], JUMP_FS[n])\n"),
    ("func _feet_bars(v: Dictionary) -> void:\n\tif v.get(\"down\") == true or float(v[\"hp\"]) <= 0.0: return\n",
     "func _feet_bars(v: Dictionary) -> void:\n"
     "\tvar dead: bool = v.get(\"down\") == true or float(v[\"hp\"]) <= 0.0\n"
     "\tvar was := _trail_of(v)\n"
     "\tif dead and was <= 0.0: return   # 415n: the bar goes when the last part has run out\n"),
    ("\tif not (sh is Node3D) or not (sh as Node3D).is_visible_in_tree(): return\n\tvar cam := get_viewport().get_camera_3d()\n\tif cam == null: return\n\tvar gp",
     "\tif not (sh is Node3D) or not ((sh as Node3D).is_visible_in_tree() or dead and stage.shown == \"battle\"): return\n\tvar cam := get_viewport().get_camera_3d()\n\tif cam == null: return\n\tvar gp"),
    ("\t_bar287[uidb] = Rect2(x0, y0, BAR_W, full)", "\tif not dead: _bar287[uidb] = Rect2(x0, y0, BAR_W, full)"),
    ("\tvar aw287 := roundf((hp + arm287) * sc287) - hw\n",
     "\tvar tw := roundf(minf(was, mx) * sc287) - hw   # 415n: what was just lost\n"
     "\tif tw > 0.0:\n"
     "\t\tif hw < 1.0 and tw >= 3.0: draw_colored_polygon(PackedVector2Array([Vector2(x0 + 1.5, y0), Vector2(x0 + tw, y0), Vector2(x0 + tw, y0 + HP_H), Vector2(x0, y0 + HP_H), Vector2(x0, y0 + 1.5)]), TRAIL_COL)\n"
     "\t\telse: draw_rect(Rect2(x0 + hw, y0, tw, HP_H), TRAIL_COL)\n"
     "\tif dead: return\n"
     "\tvar aw287 := roundf((hp + arm287) * sc287) - hw\n"),
])
print("built")
