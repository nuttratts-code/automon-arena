# set 418e: three charms (F1) in one picture, so they share light and hand. python gen4.py <px|3d> <tag> <empty start folder>
import glob, json, os, subprocess, sys, time
from PIL import Image
style, tag, work = sys.argv[1:4]
OUT = "D:/GitHub/automon-scratch/s418-food/f1"
HEAD = ("Do NOT run any shell command, do NOT inspect the workspace and do NOT write a plan: the picture @stage.png is already attached. "
    "Call invoke_subagent with the image-generator subagent now, give it stage.png as the reference, one attempt, then reply with the full path of the saved picture. PICTURE: ")
SCENE = ("Wide 3:2. The reference is an empty flat pure magenta #FF00FF canvas: keep that background perfectly flat everywhere, no shadow, no glow and no floor on it. "
    "Put exactly THREE separate small handmade charms side by side on it, equal height, wide empty magenta gaps between them, nothing cut off, seen straight from the front, each hanging straight down. "
    "SHARED by all three: at the very top one short loop of thick braided dark red cord through one round wooden bead; loop and bead together take only the top fifth of the height, the object below is big and has its own clear outline shape. "
    "LEFT: a fat round coin pouch of ochre yellow cloth with one dark patch, tied shut at the neck, two big gold coins peeking out of the top. "
    "MIDDLE: a tall narrow market stall lantern, a small striped teal and cream awning as its roof, dark wooden frame, one big warm glowing paper window. "
    "RIGHT: an angular shield, wider at the top and pointed at the bottom, made of five big plates of blue-green turtle shell, thick pale bone rim, one leather strap across. "
    "Original designs: no real religious amulet, no writing, no symbols, no face, no skull, no round metal medallion. ")
LOOK = {
 "px": ("LOOK: true low-resolution pixel art game sprites, each charm drawn on a grid only 36 pixels tall, every pixel a big clean hard square of one flat colour, all squares the same size and on one grid. "
    "At most 12 colours per charm, three tones per material, dark tinted outline one pixel thick around the outside, light from the top left. No anti-aliasing, no gradients, no blur, no dithering, no tiny details. "),
 "3d": ("LOOK: stylised smooth 3D game models, clearly modelled and not a photograph, big plump simple shapes with thick rounded edges, clean soft colours, broad soft highlights, warm lamp from the top left, no tiny details, no outlines. "),
}
prompt = HEAD + SCENE + LOOK[style] + "No text, no logo, no frame."
os.makedirs(work, exist_ok=True)
Image.new("RGB", (1536, 1024), (255, 0, 255)).save(work + "/stage.png")
agy = os.path.expandvars(r"%LOCALAPPDATA%\agy\bin\agy.exe")
brain = os.path.expanduser("~/.gemini/antigravity-cli/brain")
for n in range(3):
    r = subprocess.run([agy, "-p", prompt, "--model", "gemini-4-neon-high", "--mode", "plan", "--sandbox", "--output-format", "json", "--print-timeout", "150s"],
        cwd=work, capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        print(tag, "BAD OUTPUT", r.stdout[:300], r.stderr[:300]); break
    print(tag, "TRY", n + 1, j.get("usage", {}).get("total_tokens"), flush=True)
    pics = [f for e in ("png", "jpg", "jpeg", "webp") for f in glob.glob("%s/%s/**/*.%s" % (brain, j["conversation_id"], e), recursive=True) if os.path.basename(f) != "stage.png"]
    if pics:
        dst = "%s/raw-%s.png" % (OUT, tag)
        Image.open(max(pics, key=os.path.getmtime)).convert("RGB").save(dst); print("SAVED", dst, Image.open(dst).size); break
    low = j.get("response", "").lower()
    if "503" not in low and "capacity" not in low:
        print(tag, "STOP", j.get("response", "")[:300]); break
    time.sleep(15)
