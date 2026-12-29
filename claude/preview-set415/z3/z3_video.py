# set 415z-5: the video of all picks of 415z, frames from z3_clip.gd. python -I z3_video.py <out.mp4> [part numbers to make again, from 0]
# left = whole screen, right = zoom on the one to look at, then the moment again 3 x slower; last falls = whole screen, once
import sys, re, glob, subprocess
from multiprocessing import Pool
from PIL import Image, ImageDraw, ImageFont, features
B = 'D:/GitHub/automon-scratch/s415z5'; W, BAR, H = 1920, 100, 1180
# part, title, what to look at, slow repeat (None = no repeat), width of the zoom
P = [('bar', 'บอสเสียหลอดเลือด 1 หลอด', 'หลอดแตกเป็นชิ้น และตัวบอสวาบขาวสั้น ๆ', (30, 70), 480),
     ('phB3', 'บอส B3 เข้าเฟสสุดท้าย', 'ฉากมืด ตัววาบขาว มีวงที่พื้น พอภาพนี้จบตัวจึงจาง และกลับมาชัดเมื่อครบ 3 วินาที', (30, 90), 480),
     ('phB5', 'บอส B5 เข้าเฟสสุดท้าย', 'แบบเดียวกับ B3 กลับมาชัดเมื่อครบ 2 วินาที', (30, 90), 480),
     ('vanish', 'บอส B5 หายตัวระหว่างสู้', 'ตัวจางตลอดช่วงที่ตีไม่โดน แล้วกลับมาชัด', None, 480),
     ('block', 'ตีบอส B5 ตอนที่ตีไม่โดน', 'มีรอยฟันและเลข 0 ตัวบอสไม่สั่น', (36, 90), 480),
     ('avoid', 'รอดตายด้วยอาหาร', 'รูปอาหารขึ้นมาพร้อมเลข 0 ตัวไม่สั่น (รูปอาหารในเกมตอนนี้ยังเป็นรูปชั่วคราว)', (36, 100), 320),
     ('carry', 'เพื่อนตีซ้ำตาม', 'การตีซ้ำมีการพุ่งตัวและรอยฟันเหมือนการตีปกติ', (44, 104), 420),
     ('perm', 'WN-2 ได้พลังโจมตีเมื่อล้ม', 'หลังล้มมีเลขขึ้นที่ตัว และทุกอย่างที่ได้เพิ่มมีเครื่องหมายบวก', (80, 150), 320),
     ('burn', 'เสียเลือดจากไฟ', 'ตัวสั่นเบาลงครึ่งหนึ่ง', (36, 80), 320),
     ('shock', 'เสียเลือดจากช็อต', 'ตัวสั่นเบาลงครึ่งหนึ่ง', (38, 92), 320),
     ('win', 'ตัวสุดท้ายล้ม ฝ่ายเราชนะ', 'ภาพช้า กล้องเข้าหาตัวที่ล้ม แล้วการ์ดผลค่อยขึ้น', None, 0),
     ('lose', 'ตัวสุดท้ายล้ม ฝ่ายเราแพ้', 'แบบเดียวกับตอนชนะ', None, 0),
     ('boss4', 'บอสเป็นตัวสุดท้ายที่ล้ม เล่นที่ความเร็ว 4 เท่า', 'ช่วงสุดท้ายช้าเท่ากับตอนเล่นความเร็วปกติ', None, 0)]

def make(i):
    part, title, look, slow, zw = P[i]
    F, G = ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', 32), ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf', 28)
    out = f'{B}/seg_{i:02d}.mp4'
    ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-threads', '2', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', '60', '-i', '-', '-c:v', 'libx264', '-crf', '19', '-preset', 'veryfast', '-pix_fmt', 'yuv420p', out], stdin=subprocess.PIPE)
    files = sorted(glob.glob(f'{B}/{part}/{part}_*.jpg'))
    m = re.search(r'FOCUS \S+ uid \d+ \S+ at (-?\d+) (-?\d+)', open(f'{B}/logs/{part}.log', encoding='utf8').read()) if zw else None
    for again in ((False, True) if slow else (False,)):
        b = Image.new('RGB', (W, H), (18, 20, 26)); d = ImageDraw.Draw(b)
        d.text((24, 6), f'{i+1}  {title}' + ('  (อีกครั้ง ช้าลง 3 เท่า)' if again else ''), font=F, fill=(255, 214, 120))
        d.text((24, 52), look, font=G, fill=(238, 238, 238))
        for p in (files[slow[0]:slow[1]] if again else files):
            im = Image.open(p).convert('RGB')
            if m is None: b.paste(im, (0, BAR))
            else:
                zh = zw * 702 // 640
                x0, y0 = min(max(int(m[1]) - zw // 2, 0), 1920 - zw), min(max(int(m[2]) - zh // 2, 0), 1080 - zh)
                left = im.resize((1248, 702), 1); k = 0.65
                ImageDraw.Draw(left).rectangle((x0 * k, y0 * k, (x0 + zw) * k, (y0 + zh) * k), outline=(255, 255, 255), width=2)
                b.paste(left, (12, 250)); b.paste(im.crop((x0, y0, x0 + zw, y0 + zh)).resize((640, 702), 0 if zw == 320 else 1), (1268, 250))
            t = b.tobytes()
            for _ in range(3 if again else 1): ff.stdin.write(t)
        for _ in range(24): ff.stdin.write(t)
    ff.stdin.close(); assert ff.wait() == 0

if __name__ == '__main__':
    assert features.check('raqm')
    with Pool(5) as p: p.map(make, [int(a) for a in sys.argv[2:]] or range(len(P)), 1)
    at = 0.0
    for i, x in enumerate(P):
        print(f'{at:5.1f} s  {i+1} {x[1]}')
        at += float(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{B}/seg_{i:02d}.mp4']))
    print(f'{at:5.1f} s  end')
    open(f'{B}/list.txt', 'w').write(''.join(f"file 'seg_{i:02d}.mp4'\n" for i in range(len(P))))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', f'{B}/list.txt', '-c', 'copy', '-movflags', '+faststart', sys.argv[1]], check=True)
