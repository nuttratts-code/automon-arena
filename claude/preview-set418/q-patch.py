# set 418q: the 53 picked pictures + Thai names into the sample game, word อาหาร -> ไอเทม (TH) / food -> item (EN).
# Run once on a copy of the newest sample: python q-patch.py <game folder>. Every changed file is kept as <file>.bak-s418q.
# Pictures = art/library/pictures/s418, names = art/hub/runes/latest.json (the live hub file).
import glob, json, os, re, shutil, sys
G = sys.argv[1].rstrip('/\\')
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))


def edit(rel, pairs):
    p = f'{G}/{rel}'
    s = open(p, encoding='utf8', newline='').read()
    assert '\r\n' not in s, rel
    for a, b in pairs:
        assert s.count(a) == 1, (rel, s.count(a), a[:70])
        s = s.replace(a, b)
    if not os.path.exists(p + '.bak-s418q'):
        shutil.copy2(p, p + '.bak-s418q')
    open(p, 'w', encoding='utf8', newline='').write(s)


# 1 pictures + names
os.makedirs(f'{G}/data/items', exist_ok=True)
hub = json.load(open(f'{REPO}/art/hub/runes/latest.json', encoding='utf8'))['runes']
for k in hub:
    f = glob.glob(f'{REPO}/art/library/pictures/s418/rune_{k}_*.png')
    assert len(f) == 1, (k, f)
    shutil.copy2(f[0], f'{G}/data/items/{k}.png')
names = {k: v['name'].strip() for k, v in hub.items() if v['name'].strip()}
assert all(len(n) <= 16 and not re.search(r'[<>\[\]{}\x00-\x1f]', n) for n in names.values())
json.dump({'v': 1, 'from': 'art/hub/runes/latest.json', 'names': names}, open(f'{G}/data/item_names.json', 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=1)
print('pictures', len(hub), 'names', len(names))

# 2 names: the game screen swaps them in, as for creatures (characters.gd hub_names); logic tests and golden replays keep the old ones
edit('scripts/characters.gd', [
    ('static func hub_names(d: Variant = null) -> Dictionary: # d = parsed JSON (tests pass one); null = read the data file\n',
     'const ITEM_FILE := "res://data/item_names.json" # set 418q: names of the 53 items, typed by the owner in the hub tab "ไอเทม"\n\n'
     'static func item_names() -> Dictionary:\n'
     '\tif not FileAccess.file_exists(ITEM_FILE):\n\t\treturn {}\n'
     '\tvar f := FileAccess.open(ITEM_FILE, FileAccess.READ)\n'
     '\tvar d: Variant = JSON.parse_string(f.get_as_text()) if f != null and f.get_length() < 400000 else null\n'
     '\treturn hub_names(d) if d is Dictionary else {}\n\n'
     'static func hub_names(d: Variant = null) -> Dictionary: # d = parsed JSON (tests pass one); null = read the data file\n'),
])
edit('scripts/runrunes.gd', [
    ('\to["id"] = id\n\treturn o\n\nstatic func rn_all(', '\to["id"] = id\n\tif item_names.has(id):\n\t\to["name"] = item_names[id]\n\treturn o\n\nstatic func rn_all('),
    ('const RN_OFFER_KEY :=', 'static var item_names := {} # set 418q: filled by ui/app.gd only (characters.gd item_names), empty in logic tests\n\nconst RN_OFFER_KEY :='),
])
edit('scripts/ui/app.gd', [
    ('CH.hub_names() # 415l: the bosses too\n', 'CH.hub_names() # 415l: the bosses too\n\tRR.item_names = {} if bool(get_meta("no_hub_names", false)) else CH.item_names() # 418q: the items too\n'),
])

# 3 pictures: TH.art("rune", ID) gives the owner's picture; every D and F item has its own now
edit('scripts/ui/theme.gd', [
    ('static func art(group: String, key: String) -> Texture2D:\n\tvar id := group + "/" + key\n\tif not _tex.has(id):\n',
     'static func art(group: String, key: String) -> Texture2D:\n\tvar id := group + "/" + key\n'
     '\tif group == "rune" and not _tex.has(id) and ResourceLoader.exists("res://data/items/%s.png" % key): # 418q: the picked item pictures\n'
     '\t\t_tex[id] = load("res://data/items/%s.png" % key)\n'
     '\tif not _tex.has(id):\n'),
    ('static func crop_square(', '# 418q: an item picture in the middle of a 36 x 36 field (card: 36 x 38, all objects on one bottom line), so every item has the same size\n'
     'static func item_tex(key: String, card := false) -> Texture2D:\n'
     '\tvar id := "item/%s/%s" % [key, card]\n'
     '\tif not _tex.has(id):\n'
     '\t\tvar t := art("rune", key)\n'
     '\t\tif t == null: return null\n'
     '\t\tvar im: Image = t.get_image().duplicate()\n'
     '\t\tif im.is_compressed(): im.decompress()\n'
     '\t\tim.clear_mipmaps()\n'
     '\t\tim.convert(Image.FORMAT_RGBA8)\n'
     '\t\tvar o := Image.create_empty(36, 38 if card else 36, false, Image.FORMAT_RGBA8)\n'
     '\t\to.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((36 - im.get_width()) / 2, 36 - im.get_height() if card else (36 - im.get_height()) / 2))\n'
     '\t\t_tex[id] = ImageTexture.create_from_image(o)\n'
     '\treturn _tex[id]\n\n'
     'static func crop_square('),
    ('# 339zzg (owner C1): the player reads "food", never "rune".', '# 339zzg (owner C1), 418q (owner B1): the player reads "ไอเทม" (item), never "rune" and no longer "อาหาร" (food).'),
    ('\treturn t.replace("รูน", "อาหาร")\n',
     '\tif not t.contains("รูน"): return t\n'
     '\treturn t.replace("รูนทอง", "ถุงเงิน").replace("รูนเงา", "กระจกเงา").replace("รูน", "ไอเทม").replace("1 อัน", "1 ชิ้น").replace(" อัน)", " ชิ้น)")\n'),
])
open(f'{G}/scripts/ui/item_pic.gd', 'w', encoding='utf8', newline='\n').write('''extends Control
# set 418q: one item picture (TH.item_tex). Every art dot covers the same whole number of screen px and starts on a whole px, at any window size.
var tex: Texture2D
var want := 36.0   # the height it should have in layout px; it takes the nearest whole number of screen px per dot

func _init(t: Texture2D = null, h: float = 36.0) -> void:
	tex = t
	want = h
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	set_notify_transform(true)

func _enter_tree() -> void:
	_fit()
	if not get_viewport().size_changed.is_connected(_fit): get_viewport().size_changed.connect(_fit)

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_fit): get_viewport().size_changed.disconnect(_fit)

func _one() -> float:
	return maxf(0.01, get_viewport().get_final_transform().get_scale().x)

func _fit() -> void:
	if tex == null or not is_inside_tree(): return
	custom_minimum_size = tex.get_size() * maxf(1.0, roundf(want * _one() / tex.get_height())) / _one()
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED: queue_redraw()

func _draw() -> void:
	if tex == null: return
	var m := get_viewport().get_final_transform() * get_global_transform_with_canvas()
	var px := tex.get_size() * maxf(1.0, roundf(want * m.get_scale().y / tex.get_height()))   # screen px
	var at := (m * (size * 0.5) - px * 0.5).round()
	draw_texture_rect(tex, m.affine_inverse() * Rect2(at, px), false)
''')

# 4 the card: big picture on top as picked (r6-cards.jpg, size 2), the small icon goes
edit('scripts/ui/rune_offer.gd', [
    ('''	var key := str(id)[0] if RegEx.create_from_string("^[DF][1-6]$").search(str(id)) else str(id)
	var tex := TH.art("rune", key)
	if tex:
''', '''	var big := TH.item_tex(str(id), true) # 418q: the picture of the owner, 5 screen px per dot at 1080p (418f)
	if big != null:
		var bp := ITEM_PIC.new(big, 38.0 * 5.0 * 854.0 / 1920.0)
		bp.name = "ItemPic"
		v.add_child(bp)
	var tex := TH.art("rune", str(id)) if big == null else null
	if tex:
'''),
    ('const TRIBE_EN := preload(', 'const ITEM_PIC := preload("res://scripts/ui/item_pic.gd")\nconst TRIBE_EN := preload('),
])
# 5 the small ones: item windows + food list in the detail box
edit('scripts/ui/popups.gd', [
    ('''	var key := id[0] if RegEx.create_from_string("^[DF][1-6]$").search(id) else id
	var tex := TH.art("rune", key)
	var ic := TextureRect.new()
''', '''	if TH.item_tex(id) != null: # 418q
		return ITEM_PIC.new(TH.item_tex(id), maxf(size, 32.0))
	var tex := TH.art("rune", id)
	var ic := TextureRect.new()
'''),
    ('const TRIBE_EN := preload(', 'const ITEM_PIC := preload("res://scripts/ui/item_pic.gd")\nconst TRIBE_EN := preload('),
])
edit('scripts/ui/detail_panel.gd', [
    ('var pic := 32.0 * maxf(1.0, roundf(px_s / D407)) / px_s   # 32 art px on whole screen px', 'var pic := 36.0 * maxf(1.0, roundf(px_s / D407)) / px_s   # 36 art px on whole screen px (418q: was 32)'),
    ('TH.art("rune", id[0] if id.length() == 2 and id[0] in ["D", "F"] and id[1] in ["1", "2", "3", "4", "5", "6"] else id)   # = popups._icon', 'TH.item_tex(id)   # = popups._icon'),
])

# 6 words
p = f'{G}/data/ui_th.json'
s = open(p, encoding='utf8', newline='').read()
n = s.count('อาหาร')
shutil.copy2(p, p + '.bak-s418q')
out = []
for line in s.split('\n'):
    if 'อาหาร' in line:
        line = line.replace('อาหาร', 'ไอเทม').replace('1 อย่าง', '1 ชิ้น').replace('{n} อย่าง', '{n} ชิ้น').replace('{c} อย่าง', '{c} ชิ้น').replace('1 อัน', '1 ชิ้น').replace('{c} ใบ', '{c} ชิ้น')
    out.append(line)
open(p, 'w', encoding='utf8', newline='').write('\n'.join(out))
json.loads('\n'.join(out))
edit('data/text_th.json', [('25 ทอง แต่ละอันใช้ได้ครั้งเดียว', '25 ทอง แต่ละชิ้นใช้ได้ครั้งเดียว'), ('กดอาหารนี้เพื่อดูทีมศัตรู ทั้งตำแหน่ง เลเวล และอาหาร', 'กดไอเทมนี้เพื่อดูทีมศัตรู ทั้งตำแหน่ง เลเวล และไอเทม')])
E = {
    'b_runes': '{who} items {n}', 'b_runes_full': '{who} items: {list}', 'n_offer': 'Pick an item →', 'tip_food': 'Items',
    'offer_win': 'Victory! Pick 1 free item', 'offer_boss': 'Boss defeated! Pick 1 free item', 'offer_sc': 'Last chance! Pick 1 free Legendary item',
    'offer_back': '← Back to the items', 'm_offer_first': 'Pick your free item first (or press \\"Take none\\")', 'runes_title': 'Items ({n})', 'runes_empty': 'No items yet',
    'm_unworn': '{n} item(s) not given to a unit ({names}), so they will not work. Press Items to choose, or Fight again',
    'g_foe_win_v': 'Free item, pick 1 of {c}', 'g_foe_win_boss': 'Free item, pick 1', 'g_foe_odds': 'Item odds', 'g_food_worn': 'Items', 'g_foe_boss_cards': 'Item choices',
}
p = f'{G}/data/ui_en.json'
s = open(p, encoding='utf8', newline='').read()
shutil.copy2(p, p + '.bak-s418q')
for k, v in E.items():
    s, c = re.subn(r'("%s": ")(?:[^"\\]|\\.)*"' % k, lambda m: m[1] + v + '"', s)
    assert c == 1, (k, c)
json.loads(s)
assert not re.search(r'": "[^"]*\bfood', s, re.I), re.findall(r'.*": "[^"]*\bfood.*', s, re.I)
open(p, 'w', encoding='utf8', newline='').write(s)
print('words: th', n, 'en', len(E))
