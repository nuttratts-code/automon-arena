# r4r E2 C1 check sheet: whole screen after each action (1/2 size) + the probe verdict line under it
import sys, re
from PIL import Image, ImageDraw
O = "D:/GitHub/automon-scratch/s342h/out_s339u4r_e2/e2post_%s.png"
log, out = sys.argv[1], sys.argv[2]
verd = {}
for l in open(log, encoding="utf-8", errors="replace"):
    m = re.match(r"S339U4R_E2 (\d\w*?_\S+) (tribe:.*)", l.strip())
    if m: verd[m.group(1)] = m.group(2)
steps = ["0_start", "1_buy_to_bench", "2_place_on_board", "3_sell_board", "4_reroll", "5_tap_board", "5b_tap_away", "6_next_round", "7_battle_group_and_back"]
ims = [(s, Image.open(O % s).convert("RGB")) for s in steps]
w, h = ims[0][1].width // 2, ims[0][1].height // 2
cols = 3; rows = (len(ims) + cols - 1) // cols
sheet = Image.new("RGB", (cols * (w + 10) + 10, rows * (h + 44) + 10), (24, 24, 28)); dr = ImageDraw.Draw(sheet)
for i, (s, im) in enumerate(ims):
    x = 10 + (i % cols) * (w + 10); y = 10 + (i // cols) * (h + 44)
    sheet.paste(im.resize((w, h)), (x, y))
    dr.text((x, y + h + 4), s, fill=(255, 220, 120)); dr.text((x, y + h + 20), verd.get(s, ""), fill=(255, 255, 255))
sheet.save(out); print("sheet", out)
