# set 339o — ONE Godot scene with every shop part p1–p6 (owner, 5 Dec)

Owner: "put p1–p6 together in Godot" → picked "one scene, every piece editable" + bench = the round-15 card hand (counts as r15 OK).

- New file (gui327, NOT in git): `gui327/scenes/s339o_shop_one.tscn` (794 nodes, 0 instances, 4.3 MB — p1/p3 embedded textures). Old parts + s333_shop_all untouched.
- Built by `gui327/tests/s339o_one.gd` (copy in tools/): s333_shop_all instantiated off-tree → each part's own ArenaBg removed → every node owned by the root, instance paths cleared → packed. `_edit_lock_` kept as in the parts (select in the Scene tree, edit in the Inspector).
- Bench = `BenchHand` (after p5): 6 real ShopCard copies (s_0..s_4 + s_1 again = Volcanmole, as r15), r15 numbers native 1920×1061 ÷ 2.2104: band x 444..1522, step 171.8, curve 3.5, top y 833, scale 0.926 (= r15 mock 219 px; real shop card box 107 units = 236 px) · `BenchCount` "ม้านั่ง 6/6" (game theme font 12, outline 2) · `BottomBand` fade (r6 bottom_band png). Old p5 BenchTrayFill/BenchTray/Bench = hidden, not deleted.
- E4 on p6 Info: frames hidden, `E4Fade` corner png (set 339l formula), labels outline 2 black no shadow, Div black, new Div2 + Gap3 split in half (text positions unchanged), trophy self_modulate (249,207,120).
- New pictures: `gui327/data/ui_shop/s339o/{e4_fade,bottom_band}.png` (PIL, made here).
- Shot: `s339o_shop_one.png`, compare `s339o-one-vs-r15.png` (render `tests/s339o_shot.gd`, opengl3 1920×1061). Matches r15 except: count text = game font (mock Tahoma), no extra ellipse shadow under bench cards (the card's own shadow only).
- Static scene: 6 cards fixed (no live 1–6 layout code yet; that comes at ทำจริง in r38port).
- Bench 6 = ค่าเสนอ (balance-import before ทำจริง) · phone tap / long-press = ask at ทำจริง.
