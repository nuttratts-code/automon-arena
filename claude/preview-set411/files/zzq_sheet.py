from PIL import Image, ImageDraw; import glob, numpy as np, csv
AT=[0.02,0.05,0.08,0.12,0.16,0.21]
for d in ('m12x1','m3x2'):
    seeds=sorted({f.split('_')[0][-7:] for f in map(lambda x:x.replace('\\','/').split('/')[-1],glob.glob(d+'/h*_0_a.png'))})
    W=230; im=Image.new('RGB',(W*8,W*len(seeds)+18),(20,20,24)); dr=ImageDraw.Draw(im)
    for i,t in enumerate(AT+['no number','no effect']): dr.text((i*W+4,3),f'{t}',fill='white')
    rows={r['seed']:r for r in csv.DictReader(open(d+'/hits.csv'))}
    for j,s in enumerate(seeds):
        n=[f'{d}/{s}_{i}_a.png' for i in range(6)]+[f'{d}/{s}_2_nonum.png',f'{d}/{s}_2_none.png']
        for i,f in enumerate(n):
            try: im.paste(Image.open(f).convert('RGB').resize((W-4,W-4),Image.LANCZOS),(i*W,18+j*W))
            except FileNotFoundError: pass
        try:
            a,b,c=[np.asarray(Image.open(f'{d}/{s}_2_{k}.png').convert('RGB')).astype(int) for k in ('a','nonum','none')]
            r=rows[str(int(s[1:]))]; w,h=int(r['bw']),int(r['bh'])
            hit=np.abs(b-c).max(2)>30; num=np.abs(a-b).max(2)>30
            lum=lambda x:(x*[.299,.587,.114]).sum(2)
            dl=np.abs(lum(b)-lum(c))[hit]
            print(d,s,'body',w,h,'hit px',hit.sum(),'of body box %.0f%%'%(100*hit.sum()/(w*h)),'hidden by number %.0f%%'%(100*(hit&num).sum()/max(1,hit.sum())),'number px',num.sum(),'bright step median %.0f of 255'%(np.median(dl) if len(dl) else 0),'number/hit area %.1f'%(num.sum()/max(1,hit.sum())))
        except FileNotFoundError as e: print(e)
    im.save(d+'.jpg',quality=88); print(im.size)
