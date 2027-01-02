# set 418s: chest icon + the verb "เมื่อใส่ให้" in the sample game (owner 2 Jan: A2 chest, D1 table).
# Run: python s-patch.py <game folder>   (keeps every changed file as *.bak-s418s, a second run starts from the .bak)
import json, os, re, shutil, sys
G = sys.argv[1].rstrip('/\\') + '/'
HERE = os.path.dirname(os.path.abspath(__file__)) + '/'
ICON, PROV = 'data/ui_shop/s347/rune.png', 'data/ui_shop/s347/PROVENANCE.txt'
TXT, UI = 'data/text_th.json', 'data/ui_th.json'
for f in (ICON, PROV, TXT, UI):
    if os.path.exists(G + f + '.bak-s418s'):
        shutil.copyfile(G + f + '.bak-s418s', G + f)
    else:
        shutil.copyfile(G + f, G + f + '.bak-s418s')

# 1. icon
shutil.copyfile(HERE + 'r-chest-b.png', G + ICON)
with open(G + PROV, 'a', encoding='utf8', newline='') as h:
    h.write('\nrune.png (since 418s) = treasure chest, Google Flow / Nano Banana 3, 2027-01-02, AI (owner accepted risk set 219 D)\n')

# 2. cards: "จัดให้ 1 ตัว" -> "เมื่อใส่ให้ 1 ตัว"; a second เมื่อ right after it -> ถ้า
OLD, NEW = 'จัดให้ 1 ตัว', 'เมื่อใส่ให้ 1 ตัว'
s = open(G + TXT, encoding='utf8', newline='').read()
twice = s.count(OLD + ' เมื่อ')
n = s.count(OLD)
s = s.replace(OLD + ' เมื่อ', NEW + ' ถ้า').replace(OLD, NEW)
assert (n, twice) == (26, 6), (n, twice)
assert 'จัดให้' not in s
json.loads(s)
open(G + TXT, 'w', encoding='utf8', newline='').write(s)

# 3. the five lines outside the cards
u = open(G + UI, encoding='utf8', newline='').read()
for k in ('wear_none', 'worn_by', 'wear_label', 'm_unworn', 'fm_given'):
    m = re.search(r'"%s": "([^"\n]*)"' % k, u)
    assert m and m[1].count('จัดให้') == 1, k
    u = u[:m.start(1)] + m[1].replace('จัดให้', 'ใส่ให้') + u[m.end(1):]
assert 'จัดให้' not in u, re.findall(r'.*จัดให้.*', u)
json.loads(u)
open(G + UI, 'w', encoding='utf8', newline='').write(u)
print('icon ok, card lines', n, 'of them with ถ้า', twice, ', other lines 5')
for l in re.findall(r'"\w+": "[^"]*ใส่ให้[^"]*"', s + u):
    print(l)
