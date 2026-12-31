# set 418h: any three (or fewer) runes in one picture, no cord. python gen5.py <tag> <empty start folder> <id> <id> <id>
# objects = objs.py (from list-418g.md). Reference = the three passed charms at 16 px per dot, so dot size, outline and light stay the same.
import glob, json, os, subprocess, sys, time
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from objs import O
tag, work, ids = sys.argv[1], sys.argv[2], sys.argv[3:]
OUT = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")
PRE = "D:/GitHub/automon-arena/claude/preview-set418/"
K = 16
HEAD = ("Do NOT run any shell command, do NOT inspect the workspace and do NOT write a plan: the picture @stage.png is already attached. "
    "Call invoke_subagent with the image-generator subagent now, give it stage.png as the reference, one attempt, then reply with the full path of the saved picture. PICTURE: ")
NUM = {1: "ONE", 2: "TWO", 3: "THREE"}[len(ids)]
POS = {1: ["CENTRE"], 2: ["LEFT", "RIGHT"], 3: ["LEFT", "MIDDLE", "RIGHT"]}[len(ids)]
SCENE = ("Wide 3:2. The reference shows finished pixel art item sprites of a game on a flat pure magenta #FF00FF canvas. Use it ONLY for the drawing style: same size of the square pixels, same height of the items, same dark one-pixel outline, same few flat tones, same light from the top left. "
    "REMOVE the items of the reference completely (no pouch, no lantern, no shield) and draw %s NEW separate items in their places instead: side by side, all the same height, wide empty magenta gaps between them, nothing cut off, each about as wide as it is tall or narrower. "
    "Keep the background perfectly flat pure magenta everywhere, also in every hole of an item: no shadow, no glow, no floor. "
    "Every item fills the full height of the reference items (34 pixels), also the wide ones, and is at most 36 pixels wide. Each item is one big simple object with its own clear outline shape, easy to name when it is shown very small. It is just the object: no cord, no loop, no hook, no stand unless named. ") % NUM
LOOK = ("LOOK: true low-resolution pixel art, each item only 34 pixels tall, every pixel a big clean hard square of one flat colour, all squares the same size and on one grid. "
    "At most 12 colours per item, three tones per material, no pink and no magenta inside the items. The items lie on a very dark card later: use mid and light tones, no big black or near-black areas, no thin one-pixel parts. No anti-aliasing, no gradients, no blur, no dithering, no tiny details. "
    "Original designs: no writing, no symbols, no face, no eyes, no skull, no religious thing, no round metal medallion. No text, no logo, no frame.")
prompt = HEAD + SCENE + " ".join("%s: %s." % (p, O[i][1]) for p, i in zip(POS, ids)) + " " + LOOK
os.makedirs(work, exist_ok=True)
st = Image.new("RGB", (1536, 1024), (255, 0, 255))
for n, x in zip(("pouch", "lantern", "shield"), (288, 768, 1248)):
    im = Image.open(PRE + "r6-px-%s.png" % n).convert("RGBA"); im = im.resize((im.width * K, im.height * K), 0)
    st.paste(im, (x - im.width // 2, 784 - im.height), im)
st.save(work + "/stage.png")
agy = os.path.expandvars(r"%LOCALAPPDATA%\agy\bin\agy.exe")
brain = os.path.expanduser("~/.gemini/antigravity-cli/brain")
for n in range(4):
    r = subprocess.run([agy, "-p", prompt, "--model", "gemini-4-neon-high", "--mode", "plan", "--sandbox", "--output-format", "json", "--print-timeout", "170s"],
        cwd=work, capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        print(tag, "BAD OUTPUT", r.stdout[:300], r.stderr[:300]); break
    print(tag, ids, "TRY", n + 1, j.get("usage", {}).get("total_tokens"), flush=True)
    pics = [f for e in ("png", "jpg", "jpeg", "webp") for f in glob.glob("%s/%s/**/*.%s" % (brain, j["conversation_id"], e), recursive=True) if os.path.basename(f) != "stage.png"]
    if pics:
        dst = "%s/raw-%s.png" % (OUT, tag)
        Image.open(max(pics, key=os.path.getmtime)).convert("RGB").save(dst); print("SAVED", dst, Image.open(dst).size); break
    low = j.get("response", "").lower()
    print(tag, "NO PICTURE", low[:300], flush=True)
    if "quota" in low or "429" in low: print(tag, "QUOTA"); open(OUT + "/QUOTA", "w").write(low[:400]); break
    if "503" not in low and "capacity" not in low: break
    time.sleep(20)
