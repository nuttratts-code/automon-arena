# set 349c C1: add boss items B1-B6 to a hub.json (kind character + boss true); names/tribes = src/core/stage-user.js
import json, sys
p = sys.argv[1]; h = json.load(open(p, encoding='utf-8'))
B = [('B1', 'โกเลม', 'steel'), ('B2', 'จอมเวทย์ดำ', 'spirit'), ('B3', 'อสุรกายคลั่ง', 'demon'),
     ('B4', 'กระจกสะท้อน', 'storm'), ('B5', 'จ้าวพายุ', 'wind'), ('B6', 'ปีศาจเพลิง', 'fire')]
n = 0
for i, name, tribe in B:
    if i in h['items']: continue
    h['items'][i] = {'id': i, 'kind': 'character', 'boss': True, 'name': name, 'tribe': tribe, 'tribe2': '', 'rarity': 'boss',
                     'prompts': [], 'rounds': [], 'notes': '', 'inGame': False, 'shadow': None}
    n += 1
h['rev'] = h.get('rev', 0) + 1
open(p, 'w', encoding='utf-8', newline='\n').write(json.dumps(h, ensure_ascii=False, indent=1) + '\n')
print('added', n, 'rev', h['rev'])
