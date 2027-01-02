# set 418n: the words for Google Flow (Nano Banana), three objects or fewer per picture. python flow_words.py <tag>  -> prints the prompt
# Objects = the owner's list in claude/preview-set418/list-418k.md "418n". Style sample = stage.png (our own three passed objects).
import sys
O = {
"U8": ("a hand mirror standing upright: one big oval glass in light sky blue with two wide white diagonal shine stripes and nothing reflected in it, a thick golden frame around the glass with a small pointed tip at the top, and a short thick golden handle with a round end below", "กระจกเงามือถือ กรอบทอง"),
"D3": ("one single big lightning bolt standing upright: a thick chunky zigzag with two sharp corners that gets narrower to a point at the bottom, bright yellow with a pale cream lit left side and a warm orange shaded right side, nothing around it, no cloud, no sparks", "สายฟ้าเดี่ยวสีเหลือง"),
"X4": ("a four-leaf clover standing upright: four big rounded green leaves in a cross, each leaf with a small notch in its outer edge and a light green middle, joined at one point, and one short thick curved green stem below", "ใบโคลเวอร์สี่แฉก"),
"U8w": ("a hand mirror standing upright: one very big wide round-oval glass, 26 pixels wide, in light sky blue with two wide white diagonal shine stripes and nothing reflected in it, a thick golden frame around the glass, and a short thick golden handle five pixels wide below", "กระจกเงามือถือ กรอบทอง"),
"D2c": ("one single big flame standing upright, exactly as tall as the mirror and 26 pixels wide: a wide round bottom and three pointed tips, the middle tip the tallest and curling a little to the right, red outside, orange inside it, a bright yellow core low in the middle with a small pale cream spot, nothing under it", "เปลวไฟเดี่ยว"),
"D2d": ("another single flame of a different shape, exactly as tall as the mirror and 24 pixels wide: a drop shape with a round bottom and one big tip leaning to the left and one small tip on the right, orange outside, yellow inside it, a pale cream core, nothing under it", "เปลวไฟเดี่ยว"),
"D2": ("one single big flame standing upright: a wide round bottom and three pointed tips, the middle tip the tallest and curling a little to the right, red outside, orange inside it, a bright yellow core low in the middle with a small pale cream spot, nothing under it, no logs, no stones, no candle, no torch", "เปลวไฟเดี่ยว"),
}
B = {"k01": ["U8", "D3", "X4"], "k02": ["D2"], "k03": ["U8w", "D2c", "D2d"]}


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
