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

## 339o round 2 — cards touched the round text + Fight (owner shot from the editor)
- Cause: hand positions were fixed numbers from the left at 1920×1061 (868 units wide). ① left: "รอบ 12 · 7/10" is wider than the mock's "รอบ 1 · 0/10" → 10 px gap instead of 24. ② right: Fight is anchored to the RIGHT edge; the editor/project width is 854 units → Fight 14 units (31 px) closer.
- Owner A1: `gui327/scripts/ui/bench_hand.gd` (@tool, on BenchHand): every frame measures the hearts value right edge + Fight left edge, centres the visible b_N cards between them with `gap` 10.86 units (24 px) each side, curve/pitch/scale as r15, count text follows ("ม้านั่ง n/6" = visible cards; hide a card in the editor to test 1–6). Hand-dragging cards is undone by the script → tune via its Inspector values.
- Check: renders at 1920×1061 and 1708×960 (= 854 units, editor width) → both sides gapped (s339o-a1-gaps-1920-vs-1708.png). The gap is measured from the label box / button box, so it looks a little wider than the 24 px ink gap of the mock.

## 339o round 3 — owner: hand in the middle of the SCREEN + no arc
- bench_hand.gd: `center_on_screen` (true) → hand centre = screen centre, width limited by the nearer side (round text or Fight, `gap` kept) · `curve` 0 = flat, every card at the old end-card level (owner pick). Defaults changed in the script only (scene not rebuilt).
- 1920×1061: hearts ink right 445 · first card ≈ 487 · last card ≈ 1430 · Fight frame 1546 → left gap ≈ 40 px, right ≈ 115 px (the round text is wider than the Fight button's distance from the edge, so screen-centre leaves more room on the right). Same at 1708×960. Sheet s339o-r3-centre-flat.png, full s339o-r3-full.png.

## 339o round 4 — round / wins / hearts box stacked (owner ref: small word on top, big number under)
- Owner: stack all 3 columns · sample outside first · top word Thai + the game will ship TH + EN (think of both languages always — memory two-languages-th-en).
- PIL on clean_1920.png (scene render with Info/Row hidden, tests/s339o_clean.gd), font IBM Plex Sans Thai SemiBold 22 / 50 px, black outline 3, black dividers, E4 colours. V1 = word รอบ/ROUND + trophy/heart icons on top · V2 = words on top (รอบ ชนะ ชีวิต / ROUND WINS LIVES), small icon beside the number. Right edge 1920: V1 TH 322 · EN 338 · V2 TH 394 · EN 410 (old row ≈ 445) → V2 EN touches the bench's first card at screen-centre layout (bench_hand measures the hearts value box, so in Godot the hand shrinks/overlaps more instead).
- Sheet s339o-r4-stack-sheet.png · script tools/s339o_r4_stack.py. Icons have no dark outline yet (game icons do). **Waiting for the owner's pick.**

## 339o round 5 — no numbers on wins / lives (owner)
- Owner: the black outline in r4 was mine at 3 px (E4 = 1 px, set 339l) → back to 1 px. Wins + lives = ONE icon each, colour fills in layers (trophy 10 layers from the bottom = wins, heart 5 = lives; lost / not yet = grey 42 %), faint dark line between layers, number only in a mouse-over tooltip. "รอบ" + number kept.
- Sheet s339o-r5-fill-sheet.png (A 7/10 + 5/5 · B 3/10 + 2/5 · C tooltip TH "ชนะ 7/10" / EN "Wins 7/10", ROUND label) · script tools/s339o_r5_fill.py. Icons upscaled from the small game icons (66 / 60 px) → a bit soft; real build needs bigger icon art or a fill shader. Phone: no mouse → tap to show the number (ask at ทำจริง). **Waiting for the owner's pick.**

## 339p round 6 — no dark layer lines (owner)
- Owner: remove the black horizontal lines between fill layers (r5) → gone; fill = plain colour below the cut, grey above. Phone = **long-press** shows the number, release hides it (owner B2; mouse = hover tooltip as r5).
- Sheet claude/preview-set339/s339p/s339p-r6-noline-sheet.png · script s339o/tools/s339p_r6_noline.py. **Waiting for the owner's pick.**

## 339p round 7 — r6 OK → into the s339o scene as WATER (owner)
- Owner: r6 OK; the fill = a gimmick like water that sloshes when the mouse points + drags left/right (D1) and on game events (D3: win/lose/lose a heart); level per step + wavy surface + flows smoothly to a new level (E1); number box = own look like r5 (B1); scene start values 3/10 wins, 2/5 lives (C2); phone (long-press) = noted, later — PC first.
- gui327 (unversioned): `data/ui_shop/s339p/liquid_fill.gdshader` (level/tilt/wave, grey 42 % above, light band under the water line `surface_glow` 0.22, 1 px dark outline in-shader, rect padded 3 %) · `scripts/ui/round_box.gd` (@tool on new `p6_info_fight/Layout/RoundBox`: round_no / wins / lives / lang th-en in the Inspector; spring slosh stiffness 60 damping 3.2, drag_push 0.05, idle_wave 0.004; hover box "ชนะ 3/10" / "Lives 2/5"). Children RoundLabel · RoundNum · Div1 · Wins · Div2 · Lives · Tip = normal nodes (editable). Old Info row hidden, not deleted. BenchHand info_path → RoundBox/Lives.
- Built by tests/s339p_build.gd (backup scenes/s339o_shop_one.tscn.bak-s339p). Trap: shader params set while the shader fails to compile are dropped; headless save writes `shader_parameter/x = null` lines → stripped with sed.
- Shots tests/s339p_shot.gd (opengl3 1920×1061) → s339p/s339p-r7-water-scene-sheet.png + s339p-r7-full.png. Slosh is motion → only a still mid-tilt in the sheet; owner tries it live (F6 on the scene). Copies of the 4 files in s339p/tools/.
- Labels outline 1 (= 2.2 px at 1920; Godot cannot draw 1 screen px at canvas_items stretch). **Waiting for the owner's look.**

## 339p round 7b — balance + flat empty part (owner shot from the editor)
- Owner: "place it balanced" + "no colour play on the dark part". Measured r7: trophy gap 8.1 left / 4.6 right, heart 7.1, "รอบ" label box grew with the font so the text block sat off the icons' middle, trophy 30 vs heart 27 high, empty part kept the icon's own shading.
- Owner A1 B1 C1: round_box.gd `_layout()` (auto_layout, every frame, TH + EN): gap 6 units each side of both dividers (ink to divider), all on one middle line, icons 28.5 high, dividers icon_h + 7; text_nudge_y 2.3 + text_ink_trim 2.0 = measured font-box offsets (1920 render: text ink centre 980.0 vs divider centre 980.5, text→divider 14 px vs icon gaps 13 px). Shader: empty = ONE flat grey `empty_col` (0.30, 0.31, 0.32), light band off when full.
- Layout is script-driven now → moving the children by hand is undone; tune the Layout group in the Inspector. Sheet s339p/s339p-r7b-balance-sheet.png (2× crops). **Waiting for the owner.**

## 339p round 7c — owner hand edits (12:30) folded into the auto layout (owner A1)
- Owner's editor ran the OLD round_box.gd (cached) → saw r7 positions, moved RoundNum box (14..53) + heart (+3 right, rect 31 high), save wrote 9 `Layout = null` lines. Backup of the owner's save: scenes/s339o_shop_one.tscn.bak-s339p-owner1230; null lines stripped.
- Owner A1 = system + owner values: icon_h 29.1 (owner heart size, both icons, C1 kept) · new `lives_extra_gap` 3.0 (heart 3 units right). RoundNum box height has no effect (auto layout centres the text block). Sheet s339p/s339p-r7c-owner-values.png. Owner must close + reopen the scene (or restart the editor) so the new script loads.
- **Open:** the 3 top-right status icons (book "1" · skull "100%" · paper/quill): cream, no outline, stair-step edges on grass → options ① 1 px black outline like the round box (rec.) ② + dark plate under the row ③ + coloured icons — owner not answered yet. Then carry-over questions (A1–A4 what to carry · bench 5 now (rules.js bench: 5) vs 6 = balance-import · new chat).

## 339q — whole shop screen into the GAME (r38port), works like real play (owner A1 C1 D1, B1 bench stays 5)
- Owner: "note the icons, fix later" → the 3 top-right status icons (book/skull/quill, options ①②③) = **parked**, ask again later. Phone long-press = later (PC first).
- Ported into r38port (godot/): card 339k values (name font 7 · price font 8 · price box down 3 / left 1 → scenes/shop_card.tscn) · tribe emblems B 50% (24 files from gui327 data/ui_shop/r38/) · bench = card hand (scripts/ui/bench_hand.gd, game version: cells n_i = slot cells, empty slots hidden, BenchDrop area = first free slot, hovered card on top, "ม้านั่ง n/5" via ui_th g_bench_n) · round box water (scripts/ui/round_box.gd + data/ui_shop/s339p/liquid_fill.gdshader; prep sets round / wins / lives every render → splash + flow on fight results; snap() on a new run) · E4 fade + bottom band (data/ui_shop/s339o/) · Fight button unchanged (same as s339o). Old bench sockets + Info row hidden (kept, not deleted).
- Bench unit card = shop card at the unit's level (stats at that level) + stars top-right for Lv2–3 (Claude's pick, owner may change) + ◆n runes; price spot = buy price (as in the sample; sell price there = owner's later pick).
- Bench 5 kept (owner B1: 6 = ค่าเสนอ → balance-import later).
- Checks: Godot ui+project 38/38 · shots 1366×768 + 1920×1061 dark + light, AUDIT clean except TribeRow 20 px wide in the open tribe column (1366, part not touched). Shots out/s339q, copies claude/preview-set339/s339q/.
- Not done / known: round box shows no boss mark (old HudTitle "รอบ n · บอส!" was in the hidden Info row) · editor preview layout.res (tools/shop_preview) not rebuilt for the new parts · phone sizes not checked (D1).

## 339r — old CC0 pictures left in the game (owner shots: unit info popup + drag picture)
- Cause: scripts/ui/unit_view.gd UV.make() still read data/art.json (old DCSS tiles); only shop card / bench / arena used the hub. UV.make feeds 6 spots: unit info popup, drag picture, live details in battle, enemy team list (match popup), shop odds popup, run end.
- Fix (owner A1): UV.make uses ShopCard.unit_pic(id) (hub ★ form-1 picture, old tile only as fallback) + flip_h = hub ⇋ mirror; rarity ring, tribe badge, stars kept.
- Hub check of all 48 vs hub rev 2346: names / facing / size / feet / shadow / icons equal; re-export (export_pics.py from the PC hub folder D:/GitHub/automon-arena/art/hub — r38port has no art/hub/files) updated SF-4 + SF-5 pictures (owner pixel edits 30 Nov) and PL-1 idle ms 150 → 50. Still open: form 3 at ★3 not coded (48 form-3 stills in hub) · only 12 idle sheets + 12 icons exist in the hub.
- Checks: Godot ui+project+stage 41/41 · shots out/s339r (1366 dark), sheet claude/preview-set339/s339r-hub-pics-6spots.png + s339r-hub-vs-game.png.
- Tribe marks unclear (owner, 339r): card glyph glyphol_<t>.png = 480 px shown at 11.75 base units (~22 screen px at 1600×900), linear filter, no mipmaps → bilinear point samples skip the thin lines. Tribe column emblem 90 px at 20 units (~2.4× down) is milder. Samples: s339r-glyph-options.png (now / mipmaps / BOX 22 / 28) and s339r-glyph-crisp.png (5 = white + dark only, 1 px outline, 22/24/28: fire/bolt/fiend clean, steel + wind lose detail at 22 → would need a small hand-drawn version). Owner has not picked yet.

## 339s — tribe glyphs as smooth line art (owner C1 filled + dark edge · D1 same shapes · E1 strip checked · size 30 px · A1 into the game · B1)
- Owner: "not pixel, lines" → s339s_glyph_smooth.py: 480-px pixel glyph → 3× up, blur σ9, threshold = smooth 1440 masters (claude/preview-set339/s339s/s339s_glyph_<t>_1440.png). Size round: 35 too big → compare 26/28/30/32 (real 1600×900 shots from a scratch copy) → owner 30.
- Game (r38port): glyphol_<t>.png = smooth master at 480 px + mipmaps on import · shop_card.tscn Glyph/Glyph2 16 units (= 30 px at 1600×900; was 11.75) + texture_filter linear-mipmap; Glyph2 top 25.246.
- Tribe strip emblems: already smooth art, mipmaps + linear-mipmap filter already on → no change (owner B1 needed nothing).
- Checks: Godot ui+project+stage 41/41 · shots out/s339s (1600 dark) AUDIT same as before (zoom-move off-screen only) · dual-tribe cards (8 real ones) checked: 2nd mark sits under the 1st, touches the creature art slightly · no text changed → TH/EN not affected. Sheet s339s-ingame-glyph30.png.

## 339t — shop card "3D on hover" one-card test scene (owner A1 B1 C1 · strength "กลาง" · live background instead of glare · fire first · smooth flames · still until hovered · can't-pay card = same effect)
- Owner corrected the glare idea: wanted a "live wallpaper" — the tribe background moves while hovered (fire tribe = flames burn behind the creature). Owner picks: shader, fire tribe first (other 5 after OK) · smooth (not pixel) · still when not hovered, flames rise on hover, fade out after · can't-pay card behaves the same.
- godot/tools/card3d_test/ (tools/* already excluded from export): card3d.gd = the real shop_card.tscn drawn into a SubViewport (oversample follows screen scale) and shown through card_tilt.gdshader (Claude's own ray-plane perspective) · Pic slides against the tilt (parallax) · fire_live.gdshader (own value-noise fbm flames + embers) inserted in Card/ClipMask between Body and Pic · lift on hover · touch = only while the finger is down (touch_test checkbox fakes it on PC). card3d_test.tscn (F6): card 2.6× + real size, sliders tilt 10° · parallax 4 px · fire 0.8 · lift 4 %, "การ์ดถัดไป" = fire single / fire dual / fire can't pay / steel. card3d_shot.gd = forced-pointer shots.
- shop_card.tscn/.gd NOT changed → buying/dragging in the shop is as before. Godot ui+project+stage 41/41. Sheet claude/preview-set339/s339t/s339t-card3d-sheet.png (rows = 4 samples · cols = rest / pointer top-left / bottom-right).
- Next: owner hovers it (F6) → tune → 5 other tribes' live backgrounds → port into the shop (prep.gd shop cells; hit area stays the cell).
- **339t round 2 (owner: drawn flames "look like another scene" → A1 the painted background itself moves):** fire_live.gdshader removed; body_live.gdshader on Card/ClipMask/Body (NineFrame → texture UV): soft base = mip 3.5, its detail (painted wisps/embers) flows up + sways (two-phase cross-fade), bottom glow breathes, sparse embers in the picture's orange; rim kept still. Slider "พื้นหลังขยับ" 1.0. Frames sheet s339t/s339t-r2-live-bg-frames.png (rest + 4 hovered frames). If still too soft → A2 GPT flame layer in the same style (owner's next step option).
