# set 339u wind (owner: no leaves anywhere · D1 bottom dash strip removed like steel r13): wisps only + base with rows >= 344 cleared
import json, shutil
import numpy as np
from PIL import Image
R10='D:/GitHub/automon-scratch/r38port/claude/preview-set339/s339t/r10/wind/'
OD='D:/GitHub/automon-scratch/r38port/godot/tools/card3d_test/wind_rig/'
rig=json.load(open(R10+'wind_rig.json'))
rig['pieces']=[p for p in rig['pieces'] if p['kind']=='wisp']
for p in rig['pieces']: shutil.copy(R10+p['file'],OD+p['file'])
b=np.asarray(Image.open(R10+'card_body_wind_base.png').convert('RGBA')).copy()
b[344:,:,3]=0
Image.fromarray(b,'RGBA').save(OD+'card_body_wind_base.png')
rig['base']='card_body_wind_base.png'
json.dump(rig,open(OD+'wind_rig.json','w'),indent=1)
print(len(rig['pieces']),'wisps')
