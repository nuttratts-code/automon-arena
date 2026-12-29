# set 415z-7: video of the boss life bars, frames from z7_clip.gd, look = z3_video.py. python -I z7_video.py <out.mp4>
import sys, subprocess
from multiprocessing import Pool
sys.path.insert(0, 'D:/GitHub/automon-arena/claude/preview-set415/z3')
import z3_video as V
V.B = B = 'D:/GitHub/automon-scratch/s415z7'
V.P[:] = P = [
    ('break', 'บอสเสียหลอดแรก เหลือ 4 หลอด', 'หลอดเปลี่ยนจากเขียวเป็นม่วง เลขเปลี่ยนจาก x5 เป็น x4 เศษที่แตกเป็นสีเขียวของหลอดเดิม', (45, 100), 420),
    ('phase', 'เสียหลอดพร้อมเปลี่ยนเฟส เหลือ 3 หลอด', 'หลอดและเลขเปลี่ยนเป็นสีฟ้า เศษที่แตกเป็นสีม่วงของหลอดเดิม', (35, 95), 420),
    ('panel', 'หน้ารายละเอียดของบอส', 'หลอดด้านซ้ายใช้สีเดียวกับบนสนาม ไม่มีเลข x', None, 420),
    ('last', 'เข้าหลอดสุดท้าย', 'หลอดเป็นสีทอง เลขเป็น x1 และส่วนที่ว่างเป็นสีมืด', (35, 90), 420),
    ('all', 'ดูทั้งไฟต์ ตั้งแต่ x5 จนบอสล้ม เล่นที่ความเร็ว 2 เท่า', 'เขียว ม่วง ฟ้า ชมพู ทอง ตามลำดับ', None, 420)]

if __name__ == '__main__':
    assert V.features.check('raqm')
    with Pool(5) as p: p.map(V.make, range(len(P)), 1)
    open(f'{B}/list.txt', 'w').write(''.join(f"file 'seg_{i:02d}.mp4'\n" for i in range(len(P))))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', f'{B}/list.txt', '-c', 'copy', '-movflags', '+faststart', sys.argv[1]], check=True)
    print(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration,size', '-of', 'csv=p=0', sys.argv[1]]).decode())
