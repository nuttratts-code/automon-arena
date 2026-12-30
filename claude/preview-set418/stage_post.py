# set 418c: empty dishes on flat blue + exact masks + a look sheet. python stage_post.py
from PIL import Image
import numpy as np
D="D:/GitHub/automon-scratch/s418-food/c/"
s=Image.new("RGB",(1024,512))
for i,n in enumerate(("bowl","plate")):
    im=Image.open(D+f"rgba-{n}.png").convert("RGBA")
    bg=Image.new("RGBA",im.size,(0,0,255,255)); bg.alpha_composite(im); bg=bg.convert("RGB"); bg.save(D+f"stage-{n}.png")
    a=np.asarray(im); ys,xs=np.where(a[...,3]>127); print(n,"x",xs.min(),xs.max(),"y",ys.min(),ys.max(),a[a[...,3]>250][:,:3].mean(0).round())
    im.getchannel("A").save(D+f"mask-{n}.png"); s.paste(bg.resize((512,512)),(512*i,0))
s.save(D+"look-stage.png")
