# set 339x: owner picks E1 F1 G2 H built in the sample (s342h/g). Run: python s339x_patch.py <g folder>
# Before: the files of s342h/bak339w. Every old string must exist exactly once.
import os, shutil, sys
G = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))

def edit(rel, pairs):
    p = os.path.join(G, rel)
    s = open(p, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in s else "\n"
    s = s.replace("\r\n", "\n")
    for a, b in pairs:
        assert s.count(a) == 1, (rel, s.count(a), a[:70])
        s = s.replace(a, b)
    open(p, "w", encoding="utf-8", newline="").write(s.replace("\n", nl))
    print("ok", rel)

# E1: matte line plate (same size, gold frame untouched) — shop Fight + battle result Next (plate_bake)
shutil.copyfile(os.path.join(HERE, "..", "s339w", "fight_F1.png"), os.path.join(G, "data/ui_shop/fight_btn.png"))
print("ok fight_btn.png")

edit("data/ui_th.json", [('"fight_confirm": "ยืนยันสู้",\n', '"fight_confirm": "ยืนยันสู้",\n"fight_warn_empty": "บอร์ดว่าง จะแพ้ทันที",\n')])
edit("data/ui_en.json", [('"g_lock_done": "Done"\n', '"g_lock_done": "Done",\n"fight_warn_empty": "Empty board = loss"\n')])

edit("scripts/ui/prep.gd", [
    # H: the whole Reroll button dims like its frame (nine_frame disabled_tint); the red price stays red
    ("\t_fill_odds(SH.shop_lv_of(st))\n",
     "\t_reroll_look(free <= 0.0 and float(st[\"gold\"]) < float(S[\"rerollCost\"])) # s339x H\n\t_fill_odds(SH.shop_lv_of(st))\n"),
    # F1: empty board = same fade + the warning label (the overflow-slot text wins when both apply)
    ("\tfight_warn.visible = xs_on\n\tif xs_on:\n",
     "\tvar empty_on: bool = entries.is_empty() and not xs_on and not bool(st[\"over\"]) # s339x F1 (owner)\n"
     "\tfight_warn.text = FIGHT_WARN_XS if xs_on else TH.ui_text(\"fight_warn_empty\")\n"
     "\tfight_warn.visible = xs_on or empty_on\n\tif xs_on or empty_on:\n"),
    ("\tfight_warn.text = \"ย้ายตัวออกจากช่องพักก่อน\"\n", "\tfight_warn.text = FIGHT_WARN_XS\n"),
    ("const PRESS_DIM := ", "const FIGHT_WARN_XS := \"ย้ายตัวออกจากช่องพักก่อน\"\nconst OFF_DIM := Color(0.62, 0.62, 0.62, 1) # s339x H: = nine_frame disabled_tint\nconst PRESS_DIM := "),
    ("func _place_fight_warn() -> void:",
     "# s339x H (owner): Reroll off = name, coin and icon as dark as the frame; the price dims too unless it is red (gold short).\n"
     "# self_modulate: _press_look keeps / restores modulate while the button is held, so the two never overwrite each other.\n"
     "func _reroll_look(price_red: bool) -> void:\n"
     "\tvar off := OFF_DIM if btn_reroll.disabled else Color.WHITE\n"
     "\tfor n in [\"Row/Name\", \"Row/Coin\", \"RerollIcon\"]:\n"
     "\t\tvar c := btn_reroll.get_node_or_null(n) as CanvasItem\n"
     "\t\tif c != null:\n"
     "\t\t\tc.self_modulate = off\n"
     "\treroll_t.self_modulate = Color.WHITE if price_red else off\n\n"
     "func _place_fight_warn() -> void:"),
])

edit("scripts/ui/round_box.gd", [
    ("@export_group(\"Water\")\n",
     "@export var num_size := 18          # s339x G2 (owner): wins / lives number right of its icon\n"
     "@export var num_gap := 2.0          # icon rect right edge -> number\n"
     "@export_group(\"Water\")\n"),
    ("\tif rn: rn.text = str(round_no)\n",
     "\tif rn: rn.text = str(round_no)\n"
     "\tfor p in [[\"WinsNum\", wins], [\"LivesNum\", lives]]:\n"
     "\t\tvar l := _num(p[0], rn)\n"
     "\t\tif l: l.text = str(p[1])\n\n"
     "# s339x G2: the two number labels, made here in the round number's font + colour (not saved into the scene)\n"
     "func _num(n: String, src: Label) -> Label:\n"
     "\tvar l := get_node_or_null(n) as Label\n"
     "\tif l != null or src == null:\n"
     "\t\treturn l\n"
     "\tl = Label.new()\n"
     "\tl.name = n\n"
     "\tl.mouse_filter = Control.MOUSE_FILTER_IGNORE\n"
     "\tl.add_theme_font_override(\"font\", src.get_theme_font(\"font\"))\n"
     "\tl.add_theme_font_size_override(\"font_size\", num_size)\n"
     "\tl.add_theme_color_override(\"font_color\", src.get_theme_color(\"font_color\"))\n"
     "\tl.add_theme_color_override(\"font_shadow_color\", Color(0, 0, 0, 0.6))\n"
     "\tl.add_theme_constant_override(\"shadow_offset_x\", 0)\n"
     "\tl.add_theme_constant_override(\"shadow_offset_y\", 1)\n"
     "\tadd_child(l)\n"
     "\tvar tip := get_node_or_null(\"Tip\")\n"
     "\tif tip: move_child(l, tip.get_index()) # the hover box stays on top\n"
     "\treturn l\n"),
    ("\t\tx += w + gap\n",
     "\t\tx += w\n"
     "\t\tvar nl := get_node_or_null(String(ic.name) + \"Num\") as Label\n"
     "\t\tif nl:\n"
     "\t\t\tnl.size = nl.get_minimum_size()\n"
     "\t\t\tnl.position = Vector2(ic.position.x + R.x + num_gap, yc - nl.size.y / 2.0)\n"
     "\t\t\tx = nl.position.x + nl.size.x - text_ink_trim * float(num_size) / 23.0 # ink end (trim measured at size 23)\n"
     "\t\tx += gap\n"),
])
