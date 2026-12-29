# set 339zd sheets from real renders (s339zd_shot.gd). python s339zd_sheet.py <shots root> <out>
# visible gaps: card art = card rect minus 9 px a side (1600), read from the RECT lines in the logs
import sys,re
from PIL import Image, ImageDraw, ImageFont
R,O=sys.argv[1:3]; BG=(20,23,28); Y=(255,214,102); W=(225,230,235)
F=lambda n:ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf',n)
def I(z,n): return Image.open(f'{R}/{z}/{n}.png').convert('RGB')
def rects(l):
    o={}
    for m in re.finditer(r'RECT (worst5 \w+ \w+) ([\d.]+) [\d.]+ ([\d.]+)',open(f'{R}/r-1600x900-{l}.log',encoding='utf8',errors='replace').read()): o[m[1]]=(float(m[2]),float(m[3]))
    return o
w,h=1590,178; im=Image.new('RGB',(w+20,6*(h+38)+16),BG); d=ImageDraw.Draw(im); y=6
for l,ln in (('th','ไทย'),('en','English')):
    r=rects(l)
    for v,t in (('now','ตอนนี้'),('fix','K1 เว้น 24'),('fix12','K2 เว้น 12')):
        a=r[f'worst5 {v} n_0'][0]+9-r[f'worst5 {v} livesnum'][1]; b=r[f'worst5 {v} n_1'][0]-r[f'worst5 {v} n_0'][0]-167.6
        s=f'{ln} · {t} · ช่องที่ตาเห็น: เลขหัวใจ-การ์ด {a:.0f} px · การ์ด-การ์ด {b:.0f} px'; print(s)
        d.text((10,y+2),s,font=F(22),fill=W if v=='now' else Y)
        im.paste(I('1600x900',f'{l}-worst5-{v}').crop((0,900-h-20,w,880)),(10,y+34)); y+=h+38
im.save(O+'/s339zd-1-lives.png')
im=Image.new('RGB',(1520,1290),BG); d=ImageDraw.Draw(im)
for j,l in enumerate(('th','en')):
    for i,(v,t) in enumerate((('now','ตอนนี้: มุมหัก'),('fix','M1 แก้แล้ว: มุมตรง'))):
        x=20+i*750; y=10+j*640; p=I('1920x1080',f'{l}-res-{v}')
        d.text((x,y),('ไทย · ' if l=='th' else 'English · ')+t,font=F(24),fill=Y if i else W)
        im.paste(p.crop((1259,651,1613,780)).resize((708,258),Image.LANCZOS),(x,y+40))
        for k,b in enumerate(((1264,656,1334,722),(1538,708,1608,774))): im.paste(p.crop(b).resize((350,330),Image.LANCZOS),(x+k*358,y+306))
im.save(O+'/s339zd-2-result-button.png')
q=Image.new('RGB',(1600,600))
for k,(z,n,b) in enumerate((('1600x900','en-res-fix',(1050,550,1356,662)),('1600x900','th-res-fix',(1050,550,1356,662)),('1920x1080','th-res-fixhover',(1259,651,1613,780)),('1920x1080','en-res-fixhover',(1259,651,1613,780)))): q.paste(I(z,n).crop(b).resize((790,290),Image.LANCZOS),(k%2*800,k//2*300))
q.save(O+'/v3.png')
