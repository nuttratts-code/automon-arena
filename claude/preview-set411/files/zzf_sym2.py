exec(open('C:/Users/nuttr/AppData/Local/Temp/claude/s/292885710980/scratchpad/sym.py',encoding='utf-8').read().split("def sheet(out)")[0])
S6={'burn':["..L...",".LM.L.",".LMMM.","LMHHMM","MHHHMD",".MHHD."],'shock':["..LLL.",".LMM..","LMMMM.","..MMD.",".MMD..",".MD..."],
 'atk':["....LL","...LHM","M.LHM.","MLHM..",".MM...","D.DD.."],'armor':["LLMMMM","LHMMMD","LHMMMD","LMMMMD",".LMMD.","..DD.."],
 'heal':["..LM..","..LM..","LLMMMM","MMMMMD","..MD..","..DD.."],'hp':["LL...MM","LHL.MMM","LMMMMMD",".MMMMD.","..MMD..","...D..."],'multi':["L....L","ML..LM",".MLLM.","..MM..",".DMMD.","D....D"]}
def part(im,rows,x0,y0,c,dot,edge,white):
    h,w=len(rows),len(rows[0]); t=tones(c,white); d=ImageDraw.Draw(im); on=lambda x,y:0<=y<h and 0<=x<w and rows[y][x]!='.'
    R=range(-edge,edge+1); box=lambda x,y,f:d.rectangle([x0+x*dot,y0+y*dot,x0+x*dot+dot-1,y0+y*dot+dot-1],fill=f)
    for y in range(-edge,h+edge):
        for x in range(-edge,w+edge):
            if any(on(x+i,y+j) for i in R for j in R if abs(i)+abs(j)<=max(edge,1)+(edge==1)): box(x,y,LINE)
    for y in range(h):
        for x in range(w):
            if on(x,y): box(x,y,t[rows[y][x]])
def put(im,way,sy,n,up,cx,cy,c,dot,white,gl=None):
    num=join([PLUS,digits(n)],[1]) if up else digits(n); wn=len(num[0]); sg=S6[gl or sy]
    if way=='3' and up: part(im,num,round(cx-wn*dot/2),round(cy-4*dot),c,dot,2,white); return
    if way=='2':
        part(im,sg,round(cx-3*dot),round(cy-9*dot),c,dot,1,white); part(im,num,round(cx-wn*dot/2),round(cy-0*dot),c,dot,2,white); return
    gap=4; W=6+gap+wn; x0=round(cx-W*dot/2); part(im,sg,x0,round(cy-3*dot),c,dot,1,white); part(im,num,x0+(6+gap)*dot,round(cy-4*dot),c,dot,2,white)
def scene2(lst,way,gl=None):
    im=base.copy()
    for (col,sy,n),(x,y) in zip(lst,SPOT): put(im,way,'heal' if sy=='hp' else sy,n,col.endswith('Up'),x,y,COL[col],2,col=='hit',gl if sy in('hp','heal') else None)
    return im
rows=[('1','U1  สัญลักษณ์เล็กลง + เว้นช่องให้เห็นพื้น'),('2','U2  สัญลักษณ์อยู่บน เลขอยู่ล่าง'),('3','U3  ดาเมจมีสัญลักษณ์ · บัฟเหลือแค่ +เลข (สีบอกชนิด)')]
im=Image.new('RGB',(1648,56+3*566),(22,22,27)); d=ImageDraw.Draw(im); d.text((10,8),'แบบที่โปร่งขึ้น',font=F(30),fill=(255,214,90))
for j,(w,l) in enumerate(rows):
    y=56+j*566; d.text((8,y+4),l,font=F(24),fill=(255,255,255)); d.text((836,y+4),'บัฟแรงขึ้น',font=F(24),fill=(255,255,255))
    for i,L in enumerate([dmg,buf]): im.paste(scene2(L,w).resize((820,520),0),(i*828,y+40))
im.save('D:/GitHub/automon-scratch/main/claude/preview-set411/r59-airy.jpg',quality=93)
# heal: cross or heart, one creature, large
im=Image.new('RGB',(1300,330),(22,22,27)); d=ImageDraw.Draw(im); d.text((10,8),'ฮีล: กากบาท หรือ หัวใจ',font=F(28),fill=(255,214,90))
for i,(g_,up,l) in enumerate([('heal',0,'กากบาท: ฟื้น HP 8'),('heal',1,'กากบาท: ฮีลแรงขึ้น +6'),('hp',0,'หัวใจ: ฟื้น HP 8'),('hp',1,'หัวใจ: ฮีลแรงขึ้น +6')]):
    b=base.copy(); put(b,'1','heal','6' if up else '8',up,312,44,COL['heal'],2,False,g_)
    im.paste(b.crop((245,0,325+58,98)).resize((318,226),0),(i*326,92)); d.text((i*326+6,56),l,font=F(20),fill=(255,255,255))
im.save('D:/GitHub/automon-scratch/main/claude/preview-set411/r59-heal.jpg',quality=93)
