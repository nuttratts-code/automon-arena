# hand-drawn pixel digits 0-9 + K M . (5x8, M 7x8), white with a grey bottom, 1-dot dark outline + shadow
from PIL import Image
D={
'0':[".WWW.","WW.WW","WW.WW","WW.WW","WW.WW","WW.WW","WW.WW",".WWW."],
'1':["..WW.",".WWW.","WWWW.","..WW.","..WW.","..WW.","..WW.","WWWWW"],
'2':[".WWW.","WW.WW","...WW","..WW.",".WW..","WW...","WW...","WWWWW"],
'3':["WWWW.","...WW","...WW",".WWW.","...WW","...WW","...WW","WWWW."],
'4':["...WW","..WWW",".WWWW","WW.WW","WWWWW","...WW","...WW","...WW"],
'5':["WWWWW","WW...","WW...","WWWW.","...WW","...WW","WW.WW",".WWW."],
'6':[".WWW.","WW...","WW...","WWWW.","WW.WW","WW.WW","WW.WW",".WWW."],
'7':["WWWWW","...WW","...WW","..WW.","..WW.",".WW..",".WW..",".WW.."],
'8':[".WWW.","WW.WW","WW.WW",".WWW.","WW.WW","WW.WW","WW.WW",".WWW."],
'9':[".WWW.","WW.WW","WW.WW","WW.WW",".WWWW","...WW","...WW",".WWW."],
'K':["WW.WW","WW.WW","WWWW.","WWW..","WWW..","WWWW.","WW.WW","WW.WW"],
'M':["WW...WW","WWW.WWW","WWWWWWW","WW.W.WW","WW...WW","WW...WW","WW...WW","WW...WW"],
'.':["..","..","..","..","..","..","WW","WW"],
}
def grid(txt):
    rows=['']*8
    for i,ch in enumerate(txt):
        g=D[ch]
        for r in range(8): rows[r]+=('.' if i else '')+g[r]
    return rows
def render(txt,dot):
    g=grid(txt); h=8; w=len(g[0])
    im=Image.new('RGBA',(w+3,h+3),(0,0,0,0)); px=im.load()
    on=lambda x,y:0<=x<w and 0<=y<h and g[y][x]!='.'
    out=lambda x,y:any(on(x+dx,y+dy) for dx in(-1,0,1) for dy in(-1,0,1) if abs(dx)+abs(dy)==1)
    for y in range(-1,h+2):          # shadow = outline shape moved 1 down-right
        for x in range(-1,w+2):
            if on(x-1,y-1) or out(x-1,y-1): px[x+1,y+1]=(0,0,0,110)
    for y in range(-1,h+1):
        for x in range(-1,w+1):
            if on(x,y): px[x+1,y+1]=(255,255,255,255) if y<6 else (196,204,216,255)
            elif out(x,y): px[x+1,y+1]=(12,16,22,255)
    return im.resize((im.width*dot,im.height*dot),Image.NEAREST)
