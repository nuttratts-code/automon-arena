# set 418r: item icon, backpack + chest in ONE picture beside the skull and the gear of the family. python r-gen.py <tag> <empty start folder>
# Recipe: claude/workflow/chatgpt.md "Icon sets" through Gemini (claude/workflow/gemini.md). Output: claude/preview-set418/r-raw-<tag>.png
import glob, json, os, shutil, subprocess, sys, time
from PIL import Image
tag, work = sys.argv[1], sys.argv[2]
OUT = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")
FAM = "D:/GitHub/automon-arena/claude/preview-set347/r3/gpt/S347r3-gpt1-raw.png"
PROMPT = ("Do NOT run any shell command, do NOT inspect the workspace and do NOT write a plan: the picture @family.png is already attached. "
    "Call invoke_subagent with the image-generator subagent now, give it family.png as the reference, one attempt, then reply with the full path of the saved picture. PICTURE: "
    "Wide 3:1. The reference is the icon family of an original creature auto-battler game: flat solid shapes on a flat pure magenta #FF00FF canvas. "
    "Draw ONE row of FOUR icons in this fixed order from left to right: 1 BACKPACK, 2 TREASURE CHEST, 3 SKULL, 4 GEAR. "
    "The SKULL and the GEAR stay exactly as they are in the reference: same shape, same size, same colours. The food cover and the notepad of the reference are gone; the backpack and the chest are new and must look drawn by the same hand. "
    "1 BACKPACK, seen straight from the front: one big wide rounded body with a domed top, a short thick carry loop standing on the top, a lid flap over the upper part that ends in one clean thin gap line, one short buckle strap in the middle of the flap edge, one wide pocket at the bottom set apart by a thin gap line, one small rounded side pocket on each side. "
    "2 TREASURE CHEST, seen straight from the front, closed: a wide rounded lid like a low barrel, one clean thin gap line between the lid and the box, a box with slightly rounded corners below, one square lock plate in the middle across the gap line with a small round keyhole cut out, and one vertical strap on the left and one on the right made by thin gap lines. "
    "STYLE, same as the skull and the gear: flat solid filled silhouettes, big simple shapes, rounded corners, only TWO flat tones, warm white #F8F4EC in the upper half and pale warm grey #DBD6CE in the lower half, changing at one straight horizontal line at the middle of each icon, the same height for all four. "
    "Every inner line is a gap of the same thickness as the gaps in the notepad of the reference, and the magenta shows through it. Few lines, it has to read when the icon is only 24 pixels wide. "
    "All four icons have the same height as the skull and the gear; the backpack is a little narrower than it is tall, the chest is a little wider than it is tall. Wide empty magenta space between them, nothing touches, nothing is cut off. "
    "No outline, no drop shadow, no gradient, no texture, no gloss, no third colour, no text, no symbol, no face, no eyes, no coins, no frame. The background is perfectly flat pure magenta everywhere.")
os.makedirs(work, exist_ok=True)
shutil.copy(FAM, work + "/family.png")
agy = os.path.expandvars(r"%LOCALAPPDATA%\agy\bin\agy.exe")
brain = os.path.expanduser("~/.gemini/antigravity-cli/brain")
for n in range(4):
    r = subprocess.run([agy, "-p", PROMPT, "--model", "gemini-4-neon-high", "--mode", "plan", "--sandbox", "--output-format", "json", "--print-timeout", "170s"],
        cwd=work, capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        print(tag, "BAD OUTPUT", r.stdout[:300], r.stderr[:300]); break
    print(tag, "TRY", n + 1, j.get("usage", {}).get("total_tokens"), flush=True)
    pics = [f for e in ("png", "jpg", "jpeg", "webp") for f in glob.glob("%s/%s/**/*.%s" % (brain, j["conversation_id"], e), recursive=True) if os.path.basename(f) != "family.png"]
    if pics:
        dst = "%s/r-raw-%s.png" % (OUT, tag)
        Image.open(max(pics, key=os.path.getmtime)).convert("RGB").save(dst); print("SAVED", dst, Image.open(dst).size); break
    low = j.get("response", "").lower()
    print(tag, "NO PICTURE", low[:300], flush=True)
    if "503" not in low and "capacity" not in low: break
    time.sleep(20)
