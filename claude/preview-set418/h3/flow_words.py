# set 418m: the words for Google Flow (Nano Banana), three objects or fewer per picture. python flow_words.py <tag>  -> prints the prompt
# Objects = the owner's list in claude/preview-set418/list-418k.md. Style sample = stage.png (our own three passed objects).
import sys
O = {
"T3": ("a small market stall: a big sloping roof of wide red and cream striped cloth with a wavy front edge, two thick wooden posts, a wooden counter with three round fruits in red, yellow and green on it", "แผงขายของหลังคาผ้าใบลายทาง"),
"T4": ("one big golden ticket standing upright and leaning a little to the right, a round bite cut out of the middle of each long side, a dotted tear line across it, one plain cream star shape in the centre, no letters", "ตั๋วทองมีรอยปรุ"),
"U8": ("a brown cardboard parcel box seen from the front with a cream tape strip, and one thick bright green arrow that bends around over the top of the box and points back down at it", "กล่องพัสดุมีลูกศรวนกลับ"),
"T12": ("one big puffy red boxing glove standing upright with a wide cream cuff, two crossed beige sticking plasters on its front", "นวมชกมวยแดงแปะพลาสเตอร์"),
"U6": ("one single thick arrow lying diagonally from the lower left to the upper right: a big light steel arrowhead at the upper right, a thick wooden shaft three pixels wide, large red and cream feathers at the lower left", "ลูกธนู 1 ดอก"),
"X11": ("a tilted round glass bottle with bright acid green liquid pouring out of its neck onto a thick light steel plate lying below, the plate has one big melted hole with green edges", "ขวดกรดเขียวกัดแผ่นเหล็ก"),
"X6": ("a straw training dummy: a thick bundle of yellow straw on one wooden post, two short straw arms straight out to the sides, brown rope bands around the chest and the top, a plain round straw top with nothing on it, a red and cream round target patch on the chest", "หุ่นฟางซ้อมรบ"),
"X4": ("a life ring: one thick round ring, white with four wide bright orange bands, an open hole in the middle", "ห่วงชูชีพ"),
"D3": ("a big puffy light blue-grey storm cloud with one thick bright yellow zigzag lightning bolt coming straight down out of its underside", "เมฆมีสายฟ้าผ่าลงมา"),
"T7": ("a golden harp standing upright: a thick curved golden frame with a tall front pillar, a wide base and five thick pale strings", "ฮาร์ป"),
"S4": ("one fat upright battery: a thick cylinder with a light steel cap and a small steel knob on top, a bright yellow upper half, a blue lower half and three wide bright green charge bars down its front", "แบตเตอรี่"),
"D2": ("a campfire: one big orange and yellow flame with three pointed tips rising from four thick crossed brown logs, a few light grey stones in front", "กองไฟ"),
"D5": ("one pair of open fairy wings seen from the back, no body: two big upper wings and two smaller lower wings, clear sky blue with white shine and thick pale blue edges, joined in the middle", "ปีกแฟรี่สีฟ้าใส"),
}
B = {"j01": ["T3", "T4", "U8"], "j02": ["T12", "U6", "X11"], "j03": ["X6", "X4", "D3"], "j04": ["T7", "S4", "D2"], "j05": ["D5"]}


def prompt(ids):
    num = {1: "ONE", 2: "TWO", 3: "THREE"}[len(ids)]
    pos = {1: ["CENTRE"], 2: ["LEFT", "RIGHT"], 3: ["LEFT", "MIDDLE", "RIGHT"]}[len(ids)]
    scene = ("The attached picture shows finished pixel art item sprites of a game on a flat pure magenta #FF00FF canvas. Use it ONLY for the drawing style: same size of the square pixels, same height of the items, same dark one-pixel outline, same few flat tones, same light from the top left. "
        "REMOVE the items of the attached picture completely (no pouch, no lantern, no shield) and draw %s NEW separate items in their places instead: side by side, all the same height, wide empty magenta gaps between them, nothing cut off, each about as wide as it is tall or narrower. "
        "Keep the background perfectly flat pure magenta everywhere, also in every hole of an item: no shadow, no glow, no floor. "
        "Every item fills the full height of the attached items (34 pixels), also the wide ones, and is at most 36 pixels wide. Each item is one big simple object with its own clear outline shape, easy to name when it is shown very small. It is just the object: no cord, no loop, no hook, no stand unless named. ") % num
    look = ("LOOK: true low-resolution pixel art, each item only 34 pixels tall, every pixel a big clean hard square of one flat colour, all squares the same size and on one grid. "
        "At most 12 colours per item, three tones per material, no pink and no magenta inside the items. The items lie on a very dark card later: use mid and light tones, no big black or near-black areas, no thin one-pixel parts. No anti-aliasing, no gradients, no blur, no dithering, no tiny details. "
        "Original designs: no writing, no face, no eyes, no skull, no religious thing, no round metal medallion. No text, no logo, no frame.")
    return scene + " ".join("%s: %s." % (p, O[i][0]) for p, i in zip(pos, ids)) + " " + look


if __name__ == "__main__":
    print(prompt(B[sys.argv[1]]))
