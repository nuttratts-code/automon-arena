# set 415y-3: the six CC clips again, as built. usage: python -I y3_video.py <out.mp4> [parts to make again]
import sys, subprocess
from multiprocessing import Pool
sys.path.insert(0, 'D:/GitHub/automon-arena/claude/preview-set415/x')
import x_video as V
V.B = 'D:/GitHub/automon-scratch/s415y3'
V.P = [('c8', 'มึนงง: อาหาร "สตั้น"', 'ศัตรูทุกตัวยืนนิ่ง 3 วินาที ตัวหม่น แถบคูลดาวน์เป็นสีเทา สัญลักษณ์ขึ้นหลังภาพลดเลือดสูงสุดจบ', (56, 200)),
       ('B4', 'มึนงง: บอส B4 กระจกสะท้อน', 'ตัวที่โดนยืนนิ่ง 2 วินาที แถบคูลดาวน์หยุดเป็นสีเทา สัญลักษณ์ขึ้นหลังภาพดีบัฟจบ', (58, 190)),
       ('B5', 'คูลดาวน์เพิ่ม: บอส B5 จ้าวพายุ', 'ทั้งทีมคูลดาวน์เพิ่ม 1 วินาที แสดงแบบเดียวกับ Ducool ชิปอยู่จนตัวนั้นตีครั้งถัดไป', (56, 125)),
       ('B2', 'ใช้สกิลไม่ได้: บอส B2 จอมเวทย์ดำ', 'สัญลักษณ์ขึ้นหลังภาพดีบัฟจบ แล้วอยู่จนครบ 4 วินาที ตัวนี้ยังขยับและตีได้', (58, 135)),
       ('x10', 'คูลดาวน์ช้าลง: อาหาร "ถ่วงเวลา"', 'ศัตรูทุกตัวคูลดาวน์ช้าลงจนจบการสู้ ต่อด้วยภาพลดเลือดสูงสุด', (50, 180)),
       ('slow', 'คูลดาวน์ช้าลง: Ducool ใส่ตัวเอง', 'ใช้เทียบกับของบอส B5', (40, 110))]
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
