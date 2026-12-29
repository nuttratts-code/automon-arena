# set 415y: every CC of the game, one part each: whole screen + zoom, x1, then slowly. usage: python -I y_video.py <out.mp4> [parts to make again]
import sys, subprocess
from multiprocessing import Pool
sys.path.insert(0, 'D:/GitHub/automon-arena/claude/preview-set415/x')
import x_video as V
V.B = 'D:/GitHub/automon-scratch/s415y'
V.P = [('c8', 'มึนงง: อาหาร "สตั้น"', 'ตอนเริ่มสู้ ศัตรูทุกตัวมึนงง 3 วินาที (บอส 1.5 วินาที) ดูชิปมึนข้างตัวจนหมดเวลา', (0, 120)),
       ('B4', 'มึนงง: บอส B4 กระจกสะท้อน', 'หลอดเลือดสุดท้าย ทุก 6 วินาที สุ่มทีมเรา 1 ตัว มึนงง 2 วินาที', (58, 118)),
       ('B5', 'หยุดคูลดาวน์: บอส B5 จ้าวพายุ', 'ตั้งแต่หลอดเลือดที่ 3 ทุก 10 วินาที ทั้งทีมเราหยุดคูลดาวน์ 1 วินาที', (56, 116)),
       ('B2', 'ห้ามใช้สกิล: บอส B2 จอมเวทย์ดำ', 'หลอดเลือดสุดท้าย ทุก 6 วินาที สุ่มทีมเรา 1 ตัว ใช้สกิลไม่ได้ 4 วินาที แต่ยังตีได้', (58, 112)),
       ('x10', 'คูลดาวน์ช้าลง: อาหาร "ถ่วงเวลา"', 'ตอนเริ่มสู้ ศัตรูทุกตัวคูลดาวน์ช้าลง 5% จนจบการสู้', (50, 120)),
       ('slow', 'คูลดาวน์ช้าลง: Ducool (WY-7) ใส่ตัวเอง', 'ทุกครั้งที่ตีโดน คูลดาวน์ของตัวเองช้าลง 50 / 40 / 30% ตามดาว แลกกับมัลติฮิตของเพื่อน', (40, 98))]
def go(i): return V.make(i)
if __name__ == '__main__':
    todo = [int(a) for a in sys.argv[2:]] or range(len(V.P))
    with Pool(6) as p: p.map(go, todo, 1)
    at = 0.0
    for i, x in enumerate(V.P):
        print(f'{at:5.1f} s  {x[0]:5} {x[1]}')
        at += float(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{V.B}/seg_{i:02d}.mp4']))
    print(f'{at:5.1f} s  end')
    open(f'{V.B}/list.txt', 'w').write(''.join(f"file 'seg_{i:02d}.mp4'\n" for i in range(len(V.P))))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', f'{V.B}/list.txt', '-c', 'copy', '-movflags', '+faststart', sys.argv[1]], check=True)
