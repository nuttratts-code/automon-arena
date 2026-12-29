# set 415t: the video from the frames of t_clip.gd. usage: python -I t_video.py <frames root> <out.mp4>
import sys, glob, subprocess
from PIL import Image, ImageDraw, ImageFont, features
B, OUT = sys.argv[1], sys.argv[2]
assert features.check('raqm')
F = ImageFont.truetype('C:/Windows/Fonts/LeelawUI.ttf', 30)
W, BAR, H = 1920, 56, 1080
ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H+BAR}', '-r', '60', '-i', '-', '-c:v', 'libx264', '-crf', '19', '-preset', 'veryfast', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', OUT], stdin=subprocess.PIPE)
at = 0
def base(text):
    b = Image.new('RGB', (W, H + BAR), (18, 20, 26))
    ImageDraw.Draw(b).text((24, 8), text, font=F, fill=(238, 238, 238))
    return b
def put(im, times=1):
    global at
    d = im.tobytes()
    for _ in range(times): ff.stdin.write(d)
    at += times
def whole(folder, part, text):
    print(f'{at/60:5.1f} s  {text}')
    b = base(text)
    for p in sorted(glob.glob(f'{B}/{folder}/{part}_*.jpg')):
        b.paste(Image.open(p), (0, BAR)); put(b)
    put(b, 20)
def pair(a, z, slow, text):
    print(f'{at/60:5.1f} s  {text}')
    b = base(text); d = ImageDraw.Draw(b)
    d.text((24, 220), 'ก่อนแก้', font=F, fill=(238, 238, 238)); d.text((984, 220), 'หลังแก้', font=F, fill=(238, 238, 238))
    for n in range(a, z):
        for i, s in enumerate(('shakeold', 'shake')):
            b.paste(Image.open(f'{B}/{s}/{s}_{n:04d}.jpg').crop((1040, 520, 1356, 700)).resize((948, 540), 0), (4 + i * 964, 280))
        put(b, slow)
whole('mix', 'mix', '1  เปิดสู้ทีละจังหวะ มีอาหารทั้งสองฝั่ง')
whole('tribe', 'steel', '2  เปิดสู้ด้วยผลเผ่า ได้โล่')
whole('tribe', 'fire', '2  เปิดสู้ด้วยผลเผ่า ติดไฟ')
whole('tribe', 'bolt', '2  เปิดสู้ด้วยผลเผ่า ติดช็อต')
for b, t in (('B2', 'ห้ามใช้สกิล'), ('B4', 'ทำให้มึน'), ('B5', 'หยุดคูลดาวน์ทั้งทีม')):
    whole(b, b + 'a', f'3  บอส {b} ตอนเปิดสู้')
    whole(b, b + 'b', f'3  บอส {b} {t}')
pair(75, 135, 1, '4  ตอนโดนดาเมจ ความเร็วจริง')
pair(75, 135, 5, '4  ตอนโดนดาเมจ ช้าลง 5 เท่า')
whole('shake', 'shake', '5  การสั่นที่แก้แล้ว เต็มจอ มีตอนล้มช่วงท้าย')
ff.stdin.close(); assert ff.wait() == 0
print(f'{at/60:5.1f} s  end')
