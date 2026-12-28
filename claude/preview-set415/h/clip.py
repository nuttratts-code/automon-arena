from PIL import Image, ImageDraw, ImageFont, features
import subprocess
S='C:/Users/nuttr/AppData/Local/Temp/claude/s/473294146065/scratchpad/'
print('raqm',features.check('raqm'))
F=ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf',22)
N=[(1,'1  คนฆ่าพุ่งชน'),(2,'2  สองฝั่งพุ่งมาชนกัน'),(3,'3  หล่นลงมากระแทก'),(4,'4  คนตายขึ้นก่อน แล้วค่อยเห็นคนฆ่า'),(5,'5  เส้นขาวแล้วเปิดออก'),(0,'ของเดิม (จางเข้ามา)')]
W,H=1064,3*256+8
base={}
for slow in (0,1):
    b=Image.new('RGB',(W,H),(18,20,26)); d=ImageDraw.Draw(b)
    for i,(h,t) in enumerate(N): d.text((12+(i%2)*528,8+(i//2)*256),t+('   ช้าลง 4 เท่า' if slow else ''),font=F,fill=(235,235,235))
    base[slow]=b
ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','60','-i','-','-c:v','libx264','-crf','14','-preset','fast','-pix_fmt','yuv420p','-movflags','+faststart',S+'k4-entrances.mp4'],stdin=subprocess.PIPE)
def frame(n,slow):
    o=base[slow].copy()
    for i,(h,t) in enumerate(N): o.paste(Image.open(S+f'clip/h{h}_{n:03d}.png').convert('RGB'),(4+(i%2)*528,38+(i//2)*256))
    return o
fr=[frame(n,0) for n in range(252)]
for _ in range(2):
    for f in fr: ff.stdin.write(f.tobytes())
for n in range(16,58):
    f=frame(n,1).tobytes()
    for _ in range(4): ff.stdin.write(f)
ff.stdin.close(); ff.wait(); fr[180].save(S+'cl180.png')
sq=[18,20,22,24,26,28,30,34,40]
o=Image.new('RGB',(9*200,5*42))
for h in range(1,6):
    for i,n in enumerate(sq): o.paste(Image.open(S+f'clip/h{h}_{n:03d}.png').convert('RGB').crop((60,8,460,88)).resize((198,40)),(i*200,(h-1)*42))
o=o.resize((1800,210)); o.save(S+'sheet.png')
Image.open(S+'clip/h1_140.png').convert('RGB').crop((60,8,460,148)).resize((1200,420),0).save(S+'z.png')
