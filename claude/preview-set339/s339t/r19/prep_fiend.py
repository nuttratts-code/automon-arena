# set 339u fiend (owner F1 dark smoke flows up slowly in its own shape · embers = pink sparks rising · D1 bottom strip removed)
import json, shutil
import numpy as np
from PIL import Image
R10='D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r10/fiend/'
OD='D:/GitHub/automon-scratch/r38port/godot/tools/card3d_test/fiend_rig/'
rig=json.load(open(R10+'fiend_rig.json'))
for p in rig['pieces']: shutil.copy(R10+p['file'],OD+p['file'])
b=np.asarray(Image.open(R10+'card_body_fiend_base.png').convert('RGBA')).copy()
b[344:,:,3]=0
Image.fromarray(b,'RGBA').save(OD+'card_body_fiend_base.png')
rig['base']='card_body_fiend_base.png'
json.dump(rig,open(OD+'fiend_rig.json','w'),indent=1)
print([p['kind'] for p in rig['pieces']])
