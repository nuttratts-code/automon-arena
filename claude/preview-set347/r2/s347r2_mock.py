# set 347 r2 (10 Dec 2026, chat 2) — r1 minus every key badge (owner A1: hotkeys stay working, no badges on screen; listed in How to play r3).
# set 347 r1 (10 Dec 2026) — PIL mocks of the shop screen's system menus, OUTSIDE only (ui-preview 5c ⑤).
# Base = fresh 1600x900 shot of automon-scratch/s342h/g (tools/s347/s347_shot.gd, "⋯" hidden, owner B1).
# Painted pieces only (no code-drawn lines): m338_reroll / m338_lock / m338_info fill + border, 9-sliced like NineFrame.
# Owner picks: A1 B1 C1 D1 (R · F · Space) E1 F1 G1. Placement rules: notes.md.
# Run: python s347r1_mock.py <base.png> <out dir>
import sys, os
from PIL import Image, ImageDraw, ImageFont

BASE, OUT = sys.argv[1], sys.argv[2]
G = "D:/GitHub/automon-scratch/s342h/g/data"
SH = G + "/ui_shop/"
FB = G + "/fonts/IBMPlexSansThai-SemiBold.ttf"
FR = G + "/fonts/IBMPlexSansThai-Regular.ttf"
SYM = "C:/Windows/Fonts/seguisym.ttf"
K = 1.875                                  # UI unit → screen px at 1600x900
INK = (245, 244, 237, 255); SHD = (0, 5, 15, 217); GOLD = (240, 200, 96, 255)
DIM = (201, 211, 218, 170); RED = (235, 96, 100, 255)
os.makedirs(OUT, exist_ok=True)
_fc = {}
def font(px, bold=True, f=None):
    k = (px, bold, f)
    if k not in _fc: _fc[k] = ImageFont.truetype(f or (FB if bold else FR), px, layout_engine=ImageFont.Layout.RAQM)
    return _fc[k]

def nine(im, name, x, y, w, h, m, corner, tint=None):
    """NineFrame NINE: source margin m px drawn as `corner` screen px; fill then border."""
    for part in ("fill", "border"):
        T = Image.open(SH + name + "_" + part + ".png").convert("RGBA")
        if tint and part == "fill":
            r, g, b, a = T.split()
            r = r.point(lambda v: min(255, int(v * tint[0]))); g = g.point(lambda v: min(255, int(v * tint[1]))); b = b.point(lambda v: min(255, int(v * tint[2])))
            T = Image.merge("RGBA", (r, g, b, a))
        tw, th = T.size; c = corner
        xs = [(0, m, x, c), (m, tw - m, x + c, w - 2 * c), (tw - m, tw, x + w - c, c)]
        ys = [(0, m, y, c), (m, th - m, y + c, h - 2 * c), (th - m, th, y + h - c, c)]
        L = Image.new("RGBA", im.size)
        for sx0, sx1, dx, dw in xs:
            for sy0, sy1, dy, dh in ys:
                X0, Y0, X1, Y1 = round(dx), round(dy), round(dx + dw), round(dy + dh)
                if X1 > X0 and Y1 > Y0:
                    L.alpha_composite(T.crop((sx0, sy0, sx1, sy1)).resize((X1 - X0, Y1 - Y0), Image.LANCZOS), (X0, Y0))
        im.alpha_composite(L)

def text(im, t, x, y, px, col=INK, bold=True, anchor="lm", f=None, shadow=True):
    L = Image.new("RGBA", im.size); d = ImageDraw.Draw(L)
    if shadow: d.text((x, y + round(K)), t, font=font(px, bold, f), fill=SHD, anchor=anchor)
    d.text((x, y), t, font=font(px, bold, f), fill=col, anchor=anchor)
    im.alpha_composite(L)

def tw(t, px, bold=True): return font(px, bold).getlength(t)

BTN_H = 54.6                                # = Lock button height (shot rect)
BTN_W = 378.1                               # = Reroll / Lock width
GAP = 5.0                                   # = gap Reroll → Lock (145.2 − 140.2)
PAD_L = 9.2 * K                             # = LockText offset_left
FS = round(15 * K)                          # = ShopTitle 15 UI
CORNER = 40 * 0.222222 * K                  # m338 reroll/lock: margin 40, corner_scale 0.2222 UI

def button(im, x, y, w, label, col=INK, key=None, h=BTN_H, plate="m338_lock", tint=None, center=False):
    nine(im, plate, x, y, w, h, 40, CORNER, tint)
    cy = y + h / 2
    if center: text(im, label, x + w / 2, cy, FS, col, anchor="mm")
    else: text(im, label, x + PAD_L, cy, FS, col)
    if key: keycap(im, key, x + w - 14, cy, right=True)

def keycap(im, k, x, y, right=False):
    """Small key badge — r2: owner A1 = no badges on screen (keys still work)."""
    return
    px = round(9 * K); h = 26; w = max(h, tw(k, px) + 14)
    x0 = x - w if right else x - w / 2
    nine(im, "m338_lock", x0, y - h / 2, w, h, 40, 6, (1.25, 1.3, 1.4))
    text(im, k, x0 + w / 2, y, px, INK, anchor="mm", shadow=False)

def panel(im, x, y, w, h):
    nine(im, "m338_info", x, y, w, h, 46, 46 * 0.222222 * K)

TOP = 217.5                                # shop plate frame bottom (28.1 + 180 + 5 UI grow): modals centre in the free area under it

def dim(im, a=0.55):
    im.alpha_composite(Image.new("RGBA", im.size, (4, 8, 14, int(255 * a))))

def gear(im):
    # owner B1: top-right, in the right margin column (shop plate frame right edge 1499 → screen edge 1600: centre 1549.5),
    # top = shop plate frame top (28.1 − 5.2 UI grow = 18.4), size = Lock height square
    s = BTN_H; x = 1549.5 - s / 2; y = 18.4
    nine(im, "m338_lock", x, y, s, s, 40, CORNER)
    gp = os.environ.get("S347_GEAR")                       # r2: GPT gear (owner F1 pale grey), 30 px tall, same soft shadow as the text
    if gp:
        g = Image.open(gp).convert("RGBA"); gh = 30; g = g.resize((round(g.width * gh / g.height), gh), Image.LANCZOS)
        sh = Image.new("RGBA", g.size, SHD[:3] + (0,)); sh.putalpha(g.split()[3].point(lambda v: v * SHD[3] // 255))
        gx, gy = round(x + s / 2 - g.width / 2), round(y + s / 2 - gh / 2)
        im.alpha_composite(sh, (gx, gy + round(K))); im.alpha_composite(g, (gx, gy))
    else:
        text(im, "⚙", x + s / 2, y + s / 2 - 1, 36, INK, anchor="mm", f=SYM, bold=False)
    keycap(im, "Esc", x + s / 2, y + s + 6 + 13)
    return x, y, s

def shop_hints(im):
    # D1: R reroll · F lock · Space fight — badge after the content, vertically centred on the button's middle line
    keycap(im, "R", 425, 68.2 + 72.0 / 2, right=True)          # 12 px left of the refresh icon (437)
    keycap(im, "F", 425, 145.2 + 54.6 / 2, right=True)         # same x as R
    keycap(im, "Space", 1573.4 - 18, 753.2 + 32, right=True)   # Fight: inner top-right, under the frame line

def pause(im, lang="th"):
    T = {"th": dict(title="หยุดเกม", rows=["เล่นต่อ", "ตั้งค่า", "วิธีเล่น", "Log การเล่น", "เปลี่ยนชื่อ", "เครดิต"],
                    danger=["ยอมแพ้ run นี้", "ออกจากเกม"], foot="บันทึกอัตโนมัติแล้ว · เปิดเกมใหม่เล่นต่อได้"),
         "en": dict(title="Paused", rows=["Resume", "Settings", "How to play", "Play log", "Rename", "Credits"],
                    danger=["Give up this run", "Quit game"], foot="Auto-saved · continue next time")}[lang]
    pad = 24; W = BTN_W + 2 * pad
    H = pad + 46 + 14 + 6 * BTN_H + 5 * GAP + 22 + 2 * BTN_H + GAP + 14 + 26 + pad
    x = (1600 - W) / 2; y = TOP + (900 - TOP - H) / 2
    panel(im, x, y, W, H)
    text(im, T["title"], 800, y + pad + 23, round(20 * K), INK, anchor="mm")
    cy = y + pad + 46 + 14
    for i, r in enumerate(T["rows"]):
        button(im, x + pad, cy, BTN_W, r, key="Esc" if i == 0 else None)
        cy += BTN_H + GAP
    cy += 22 - GAP
    for r in T["danger"]:
        button(im, x + pad, cy, BTN_W, r, RED)
        cy += BTN_H + GAP
    text(im, T["foot"], 800, cy - GAP + 14 + 13, round(11 * K), DIM, bold=False, anchor="mm")

def settings(im):
    rows = [("หน้าจอ", ["เต็มจอ", "หน้าต่าง"], 1), ("ภาษา · Language", ["ไทย", "English"], 0),
            ("ความเร็วการต่อสู้ตอนเริ่ม", ["×1", "×2", "×4", "×8", "×16"], 0), ("ลดแสงกะพริบ · จอสั่น", ["ปิด", "เปิด"], 0)]
    pad = 24; W = 820; RH = 46; RG = 14
    H = pad + 46 + 18 + len(rows) * RH + (len(rows) - 1) * RG + 26 + BTN_H + pad
    x = (1600 - W) / 2; y = TOP + (900 - TOP - H) / 2
    panel(im, x, y, W, H)
    text(im, "ตั้งค่า", 800, y + pad + 23, round(20 * K), INK, anchor="mm")
    cy = y + pad + 46 + 18
    for lab, opts, sel in rows:
        text(im, lab, x + pad + 6, cy + RH / 2, FS)
        segs = [max(86, tw(o, FS) + 34) for o in opts]
        sx = x + W - pad - (sum(segs) + 6 * (len(opts) - 1))
        for i, (o, sw) in enumerate(zip(opts, segs)):
            on = i == sel
            nine(im, "m338_lock", sx, cy, sw, RH, 40, CORNER * 0.8, (1.7, 1.85, 2.1) if on else None)
            text(im, o, sx + sw / 2, cy + RH / 2, FS, GOLD if on else DIM, anchor="mm")
            sx += sw + 6
        cy += RH + RG
    cy += 26 - RG
    text(im, "บันทึกการตั้งค่าอัตโนมัติ", x + pad + 6, cy + BTN_H / 2, round(11 * K), DIM, bold=False)
    button(im, x + W - pad - 220, cy, 220, "กลับ", key="Esc")

def give_up(im):
    pad = 24; W = 560; bw = (W - 2 * pad - 12) / 2
    H = pad + 46 + 10 + 2 * 34 + 22 + BTN_H + pad
    x = (1600 - W) / 2; y = TOP + (900 - TOP - H) / 2
    panel(im, x, y, W, H)
    text(im, "ยอมแพ้ run นี้?", 800, y + pad + 23, round(20 * K), INK, anchor="mm")
    by = y + pad + 46 + 10
    text(im, "run จะจบทันที แล้วไปหน้าสรุปผล", 800, by + 17, FS, DIM, bold=False, anchor="mm")
    text(im, "ย้อนกลับไม่ได้", 800, by + 51, FS, DIM, bold=False, anchor="mm")
    cy = by + 2 * 34 + 22
    button(im, x + pad, cy, bw, "ยอมแพ้", RED, center=True)
    button(im, x + pad + bw + 12, cy, bw, "ยกเลิก", key="Esc", center=True)

base = Image.open(BASE).convert("RGBA")
# ① shop + gear + key hints
im = base.copy(); gear(im); im.convert("RGB").save(OUT + "/s347r2-1-shop-gear.png")
shop = im
# ② pause menu TH + EN (scene dimmed, owner F1)
for lang in ("th", "en"):
    im = shop.copy(); dim(im); pause(im, lang); im.convert("RGB").save(OUT + "/s347r2-2-pause-%s.png" % lang)
# ③ settings
im = shop.copy(); dim(im); settings(im); im.convert("RGB").save(OUT + "/s347r2-3-settings.png")
# ④ give up confirm
im = shop.copy(); dim(im); give_up(im); im.convert("RGB").save(OUT + "/s347r2-4-giveup.png")
print("done", OUT)
