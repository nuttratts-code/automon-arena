import sys,glob
from PIL import Image
# u_sheet.py <out> <cols> <width of one> <x0,y0,x1,y1> files...
o,c,w,b=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),tuple(map(int,sys.argv[4].split(",")))
f=[]
for g in sys.argv[5:]: f+=sorted(glob.glob(g))
im=[Image.open(x).convert("RGB").crop(b) for x in f]
h=round(w*im[0].height/im[0].width)
s=Image.new("RGB",(c*w,-(-len(im)//c)*h))
for i,x in enumerate(im): s.paste(x.resize((w,h),Image.LANCZOS),(i%c*w,i//c*h))
s.save(o,quality=90)
