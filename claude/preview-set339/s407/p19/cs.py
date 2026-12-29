import sys
from PIL import Image,ImageDraw
out,cols,sc=sys.argv[1],int(sys.argv[2]),float(sys.argv[3]); fs=sys.argv[4:]
ims=[Image.open(f).convert('RGB') for f in fs]; ims=[i.resize((int(i.width*sc),int(i.height*sc)),Image.LANCZOS) for i in ims]
w,h=max(i.width for i in ims)+6,max(i.height for i in ims)+18; S=Image.new('RGB',(cols*w,-(-len(ims)//cols)*h),(24,27,33)); d=ImageDraw.Draw(S)
for k,i in enumerate(ims): S.paste(i,(k%cols*w+3,k//cols*h+15)); d.text((k%cols*w+4,k//cols*h+2),'/'.join(fs[k].split('/')[-2:]),fill=(255,214,120))
S.save(out)
