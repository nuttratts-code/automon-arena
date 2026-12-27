exec(open('C:/Users/nuttr/AppData/Local/Temp/claude/s/292885710980/scratchpad/sym2.py',encoding='utf-8').read().split("def scene2")[0])
UP6=["..LL..",".LLLL.","MMMMMM","..MM..","..MM..","..DD.."]
def put3(im,way,sy,n,up,cx,cy,c,dot,white):
    sg=S6[sy]; num=digits(n); w0=len(num[0])
    seq=[('s',sg,1)]
    if way=='1' and up: seq+=[('n',join([PLUS,num],[1]),2)]
    elif way=='2' and up: seq+=[('n',num,2),('s',UP6,1)]
    else: seq+=[('n',num,2)]
    g=4; W=sum(len(r[0]) for _,r,_ in seq)+g*(len(seq)-1); x=round(cx-W*dot/2)
    for k,r,e in seq:
        part(im,r,x,round(cy-(3 if k=='s' else 4)*dot),c,dot,e,white); x+=(len(r[0])+g)*dot
D=[('hit','atk','12'),('shock','shock','5'),('heal','heal','8'),('burn','burn','36'),('armor','armor','20')]
B=[('atkUp','atk','4'),('shockUp','shock','5'),('healUp','heal','6'),('burnUp','burn','3'),('hp','hp','30')]
def sc(L,way,up):
    im=base.copy()
    for (col,sy,n),(x,y) in zip(L,SPOT): put3(im,way,sy,n,up,x,y,COL[col],2,col=='hit')
    return im
im=Image.new('RGB',(1648,56+2*566),(22,22,27)); d=ImageDraw.Draw(im); d.text((10,8),'ทุกเลขมีสัญลักษณ์: ฮีล = กากบาท · เพิ่ม Max HP = หัวใจ',font=F(30),fill=(255,214,90))
for j,(w,l) in enumerate([('1','V1  บัฟใช้ +'),('2','V2  บัฟใช้ลูกศรขึ้นหลังเลข')]):
    y=56+j*566; d.text((8,y+4),'โดนดาเมจ / ฟื้น HP / ได้เกราะ',font=F(24),fill=(255,255,255)); d.text((836,y+4),l+'  (ตี ช็อต ฮีล ไฟ Max HP)',font=F(24),fill=(255,255,255))
    im.paste(sc(D,w,False).resize((820,520),0),(0,y+40)); im.paste(sc(B,w,True).resize((820,520),0),(828,y+40))
im.save('D:/GitHub/automon-scratch/main/claude/preview-set411/r59-arrow.jpg',quality=93)
