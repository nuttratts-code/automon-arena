# คู่มือแก้หน้าร้านเองใน Godot (set 323)

หน้าร้าน (ช่วงจัดทีม) ทุกตำแหน่ง ระยะ ขนาด อยู่ในไฟล์ฉาก (.tscn) กับธีม (.tres) — โค้ดแค่ใส่ข้อมูล (ตัวเลข ชื่อ รูป) ไม่ขยับตำแหน่ง
เปิด Godot → แท็บ FileSystem → ดับเบิลคลิกไฟล์ → คลิก node ในแผง Scene → แก้ค่าในแผง Inspector → Ctrl+S

## ไฟล์ไหน = ส่วนไหน
| ส่วนบนจอ | ไฟล์ | node |
|---|---|---|
| แผ่นร้านใหญ่ด้านบน | scenes/prep_layout.tscn | Top/ShopPlate |
| ป้าย Lv + % โอกาส (ใต้แผ่น) | scenes/prep_layout.tscn | Top/OddsTag (แผ่น) · Top/ShopOdds/OddsRow (ตัวหนังสือ) |
| ทอง + รอบหน้า +N | scenes/prep_layout.tscn | Top/ChipGold (Value = ทอง · NextGold = รอบหน้า) |
| ปุ่มสุ่มใหม่ | scenes/prep_layout.tscn | Top/Reroll (Frame = ภาพปุ่ม · Row = ตัวหนังสือ+ราคา · RerollIcon = ลูกศรวน) |
| ปุ่มล็อก | scenes/prep_layout.tscn | Top/Lock (LockText · LockIcon = แม่กุญแจ) |
| แถวการ์ด 5 ใบ | scenes/prep_layout.tscn | Top/Dock/Shop |
| การ์ดหนึ่งใบ (ข้างใน) | scenes/shop_card.tscn | Card/Name · Price · Coin · Badge (เหรียญเผ่า) · Pic (รูป) · Pills (แถบค่าพลัง) |
| แถบค่าพลังหนึ่งอัน | scenes/shop_pill.tscn | Frame · Num |
| แถวเผ่าซ้ายมือ (หนึ่งแถว) | scenes/tribe_row.tscn | Frame · Row/Coin · Row/Count |
| เส้นคั่นเผ่าที่ถึง / ยังไม่ถึง | scenes/tribe_divider.tscn | — |
| ตำแหน่งคอลัมน์เผ่า | scenes/prep_layout.tscn | TribeRow |
| ถาดม้านั่ง + ช่อง | scenes/prep_layout.tscn · scenes/bench_socket.tscn | Tray/BenchTray · Tray/Bench |
| กล่องรอบ / ถ้วย / หัวใจ | scenes/prep_layout.tscn | Tray/Info (HudTitle · ChipWins · ChipHearts) |
| ปุ่มเริ่มสู้ | scenes/prep_layout.tscn | Tray/Fight (Frame · Swords · FightTitle) |
| ฟอนต์ ขนาด สี ตัวหนังสือ | data/ui_shop/shop_theme.tres | ชื่อแบบ เช่น ShopGold · CardName · PillNum · FightTitle |

## ปรับอะไรตรงไหน
- **ย้าย / ย่อขยายกล่อง:** ช่อง Layout → Transform (Position / Size) หรือ offset_left/top/right/bottom
- **ภาพกรอบ (node ที่ใช้สคริปต์ NineFrame):** `corner_scale` = ขนาดมุมภาพ · `grow_left/top/right/bottom` = ขยายกรอบออก (ใส่ทศนิยมได้ เช่น 0.5) · `tint` = สี/ความทึบ · `hover_gain` = สว่างขึ้นตอนเอาเมาส์ชี้
- **เลื่อนตัวหนังสือขึ้น/ลงนิดเดียว:** แก้ offset_top กับ offset_bottom ของ label เท่ากันทั้งคู่ (ลบ = ขึ้น) · หรือในธีม: FontVariation `spacing_top` / `spacing_bottom` (ใช้กับ ทอง · Lv · สุ่มใหม่)
- **รูปตัวละครบนการ์ด:** มาจากแฮบ (ภาพ ★ ร่าง 1 + กลับด้าน ⇋) — ไม่ต้องแก้ในฉาก
- ค่าเลข 1 หน่วย = 1 จุดของจอฐาน 854×480 (จอ PC จริงคูณประมาณ 2.2)

## ตัวช่วยจัดหน้า (set 324 · ปลั๊กอิน UI Ruler)
แถบบนของจอ 2D มีช่องติ๊ก 3 อัน (ติ๊กไว้ทั้งหมดตอนเปิด):
- **เส้นกรอบ** = เส้นบางรอบทุกกล่อง + ชื่อ (เขียว = ตัวหนังสือ · เหลือง = กล่องเรียงแถว · ฟ้า = อื่นๆ)
- **วัดระยะ** = คลิกกล่อง → ขอบชมพู + ขนาด กว้าง × สูง ใต้กล่อง + เส้นประแดงบอกระยะไปกล่องข้างๆ / ขอบจอ ทั้ง 4 ด้าน (หน่วยจอฐาน 854×480)
- **ตัวอย่าง** = การ์ด 5 ใบ + แถวเผ่า 3 แถว โผล่ในฉากร้าน ให้เห็นตอนจัด · ไม่บันทึกลงไฟล์ ไม่ขึ้นในเกม (ข้อความในการ์ดแก้ที่ scenes/shop_card.tscn)
- ดูดติดขอบกล่องอื่นตอนลาก = ของ Godot เอง: ปุ่มแม่เหล็กบนแถบเดียวกัน → เปิด Smart Snap

## ห้าม
- ไม่ต้องรันสคริปต์อะไร · ไม่มีเครื่องมือรีเซ็ตฉากแล้ว (ลบตั้งแต่ set 323) — อยากย้อน = บอก Claude ให้ย้อนจาก git
- อย่าลบ node ที่มีชื่อในตารางข้างบน (โค้ดหาตามชื่อ) — ถ้าไม่อยากเห็น ให้ปิดตา (visible) แทน
- แก้แล้วบอก Claude ว่า "แก้ฉากร้านแล้ว" — Claude จะไม่สร้างฉากทับของเจ้าของ
