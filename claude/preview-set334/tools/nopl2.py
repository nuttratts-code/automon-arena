import sys; sys.path.insert(0,'.')
import pxicons, pxdigits
from PIL import Image, ImageDraw, ImageFont
G='D:/GitHub/automon-scratch/gui327/'
im=Image.open(G+'out/s333parts/s334_nochips.png').convert('RGBA'); d=ImageDraw.Draw(im)
F=ImageFont.truetype(G+'data/fonts/Mitr-SemiBold.ttf',22)
def chip(x,y,k,num):  # x,y = top-left in 1920 px; returns width
    ic=pxicons.icon(k,12,2); im.alpha_composite(ic,(int(x),int(y)))
    t=pxdigits.render(num,2); im.alpha_composite(t,(int(x+ic.width-2),int(y+(ic.height-t.height)/2+2)))
    return ic.width-2+t.width+4
def row(cx,y,items):
    ws=[pxicons.icon(k,12,2).width-2+pxdigits.render(n,2).width+4 for k,n in items]; x=cx-sum(ws)/2
    for (k,n),w in zip(items,ws): chip(x,y,k,n); x+=w
# shop: real values, at the chip rows (rects are in the 960-wide canvas -> x2)
SHOP=[(302.2,[('hp','100'),('atk','4'),('armor','5')]),(415.2,[('hp','120'),('atk','2')]),(518.2,[('hp','100'),('atk','5')]),(621.2,[('hp','100'),('atk','5')]),(712.2,[('hp','200'),('atk','10'),('heal','5')])]
for (x0,items),cx in zip(SHOP,[741.5,968.5,1196.5,1424.5,1651.5]):
    row(cx,78.5*2+1,items)
# board: sample values under the feet (half-scale foot points x2)
BOARD=[(215,272,[('hp','90'),('atk','6')]),(382,272,[('hp','70'),('atk','8')]),(505,262,[('hp','80'),('atk','3'),('shock','2')]),(190,392,[('hp','110'),('atk','7'),('burn','3')]),(395,392,[('hp','1.2K'),('atk','9'),('armor','6')]),(590,392,[('hp','15M'),('atk','5'),('multi','2')])]
for x,y,items in BOARD: row(x*2,y*2,items)
# bench: under each slot picture
for i,x in enumerate([343,420,494,568,644]):
    row(x*2,486*2,[[('hp','80'),('atk','4')],[('hp','100'),('atk','3')],[('hp','150'),('armor','4')],[('hp','90'),('atk','6')],[('hp','120'),('atk','5')]][i])
im.convert('RGB').save('D:/GitHub/automon-arena/claude/preview-set334/S334-noplate-pxdigits.png')
for n,box in (('shop',(600,20,1800,240)),('board',(250,320,1400,820)),('bench',(600,840,1400,1040))):
    im.crop(box).convert('RGB').save('z_%s.png'%n)
