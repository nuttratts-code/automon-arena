import sys
from PIL import Image
out,case,m=sys.argv[1:4]; b=(780,230,1160,630)
z=Image.new('RGB',(1530,800))
for x,k in ((0,'6'),(770,'7')): z.paste(Image.open(f'zm/{k}/{case}/a_{m}.png').convert('RGB').crop(b).resize((760,800),0),(x,0))
z.save(out,quality=92)
