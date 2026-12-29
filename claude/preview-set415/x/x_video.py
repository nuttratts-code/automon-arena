# set 415x: the video from the frames of x_clip.gd: left = whole screen, right = zoom x2 on the creature, caption = what to look at; then the moment again, 3 x slower.
# usage: python -I x_video.py <out.mp4> [numbers of the parts to make again, from 0; none = all]
import sys, re, glob, subprocess, os
from multiprocessing import Pool
from PIL import Image, ImageDraw, ImageFont, features
B = 'D:/GitHub/automon-scratch/s415x'
W, BAR, H = 1920, 100, 1180
# part, title, what to look at, frames of the slow repeat (None = full screen, whole part again)
P = [('fire', 'เปิดสู้ เผ่าไฟครบ 6 ตัว', 'ดูไฟขึ้นที่ศัตรูทุกตัว เป็นภาพสกิลเต็มของร่าง 3', None),
     ('bolt', 'เปิดสู้ เผ่าสายฟ้าครบ 6 ตัว', 'ดูสายฟ้าลงที่ศัตรูทุกตัว เป็นภาพสกิลเต็มของร่าง 3 (ครั้งที่สองมาจากปลาปักเป้าที่ล้มเอง)', None),
     ('burn', 'เสียเลือดจากไฟ', 'ดูไฟเล็กบนตัวตอนเลือดลด ต้องเบากว่าโดนตีจริง', (36, 80)),
     ('shock', 'เสียเลือดจากช็อต', 'ดูสายฟ้าเล็กบนหัว ช็อตทำงานพร้อมการโดนตีเสมอ จึงเห็นรอยฟันด้วย', (38, 92)),
     ('fallb', 'ตัวล้ม', 'ดูเงาที่พื้นใต้เท้า สั่นไปพร้อมตัวแล้วค่อยจางหาย', (38, 100)),
     ('buff', 'บัฟโจมตีเพิ่ม', 'ดูทั้งตัวเปลี่ยนเป็นสีแดงช่วงที่ได้บัฟ', (38, 98)),
     ('amp', 'บัฟจากอาหารตอนเปิดสู้', 'ดูชิปสีน้ำเงินข้างตัว ขึ้นมาใหญ่แล้วเล็กลง', (0, 45)),
     ('slow', 'ดีบัฟคูลดาวน์ช้าลง', 'ดูชิปสีแดงขึ้นมาใหญ่แล้วเล็กลง และทั้งตัวสีหม่นลง', (40, 98)),
     ('cut', 'ลดเลือดสูงสุดตอนเปิดสู้', 'ดูวงแดงรัดตัว ตัวเลขหัวใจ และหลอดเลือดที่สั้นลง (โดนสองครั้ง)', (62, 172)),
     ('B2', 'บอส B2 ห้ามใช้สกิล', 'ดูป้ายห้ามบนตัว ตัวสีหม่น และชิปนับเวลา อยู่จนครบ 4 วินาที', (58, 112)),
     ('B4', 'บอส B4 ทำให้มึน', 'ดูชิปมึนขึ้นมาใหญ่แล้วเล็กลง และตัวสีหม่นลง', (58, 118)),
     ('B5', 'บอส B5 หยุดคูลดาวน์ทั้งทีม', 'ดูชิปหยุดขึ้นที่ทีมเราทุกตัวพร้อมกัน', (56, 116))]

def make(i):
    part, title, look, slow = P[i]
    F, G = ImageFont.truetype('C:/Windows/Fonts/LeelaUIb.ttf', 32), ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf', 28)
    out = f'{B}/seg_{i:02d}.mp4'
    ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-threads', '2', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', '60', '-i', '-', '-c:v', 'libx264', '-crf', '19', '-preset', 'veryfast', '-pix_fmt', 'yuv420p', out], stdin=subprocess.PIPE)
    files = sorted(glob.glob(f'{B}/{part}/{part}_*.jpg'))
    m = re.search(r'FOCUS \S+ uid \d+ \S+ at (-?\d+) (-?\d+)', open(f'{B}/logs/{part}.log', encoding='utf8').read())
    n = 0
    for again in (False, True):
        b = Image.new('RGB', (W, H), (18, 20, 26))
        d = ImageDraw.Draw(b)
        d.text((24, 6), f'{i+1}  {title}' + ('  (อีกครั้ง ช้าลง 3 เท่า)' if again else ''), font=F, fill=(255, 214, 120))
        d.text((24, 52), look, font=G, fill=(238, 238, 238))
        for p in (files if not again or slow is None else files[slow[0]:slow[1]]):
            im = Image.open(p).convert('RGB')
            if m is None: b.paste(im, (0, BAR))
            else:
                x, y = int(m[1]), int(m[2])
                x0, y0 = min(max(x - 160, 0), 1600), min(max(y - 190, 0), 1080 - 351)
                left = im.resize((1248, 702), 1)
                k = 0.65
                ImageDraw.Draw(left).rectangle((x0 * k, y0 * k, (x0 + 320) * k, (y0 + 351) * k), outline=(255, 255, 255), width=2)
                b.paste(left, (12, 250)); b.paste(im.crop((x0, y0, x0 + 320, y0 + 351)).resize((640, 702), 0), (1268, 250))
            t = b.tobytes()
            for _ in range(3 if again else 1): ff.stdin.write(t); n += 1
        for _ in range(24): ff.stdin.write(t); n += 1
    ff.stdin.close(); assert ff.wait() == 0
    return n

if __name__ == '__main__':
    assert features.check('raqm')
    with Pool(6) as p: ns = p.map(make, [int(a) for a in sys.argv[2:]] or range(len(P)), 1)
    at = 0.0
    for i, x in enumerate(P):
        print(f'{at:5.1f} s  {x[0]:5} {x[1]}')
        at += float(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{B}/seg_{i:02d}.mp4']))
    print(f'{at:5.1f} s  end')
    open(f'{B}/list.txt', 'w').write(''.join(f"file 'seg_{i:02d}.mp4'\n" for i in range(len(P))))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', f'{B}/list.txt', '-c', 'copy', '-movflags', '+faststart', sys.argv[1]], check=True)
