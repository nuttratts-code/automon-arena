# set 339u spirit (owner H1 wisps flow slowly like wind · orbs blink in place, no float · D1 bottom strip removed)
import json, shutil
import numpy as np
from PIL import Image
R10='D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r10/spirit/'
OD='D:/GitHub/automon-scratch/r38port/godot/tools/card3d_test/spirit_rig/'
rig=json.load(open(R10+'spirit_rig.json'))
for p in rig['pieces']: shutil.copy(R10+p['file'],OD+p['file'])
b=np.asarray(Image.open(R10+'card_body_spirit_base.png').convert('RGBA')).copy()
b[344:,:,3]=0
Image.fromarray(b,'RGBA').save(OD+'card_body_spirit_base.png')
rig['base']='card_body_spirit_base.png'
json.dump(rig,open(OD+'spirit_rig.json','w'),indent=1)
print([p['kind'] for p in rig['pieces']])
