# set 418c: Gemini puts the food into OUR empty dish (fixed camera + lamp). python gen2.py <tomyum|mango> <tag> <empty start folder>
import glob, json, os, shutil, subprocess, sys, time
name, tag, work = sys.argv[1:4]
OUT = "D:/GitHub/automon-scratch/s418-food/c"
HEAD = ("Do NOT run any shell command, do NOT inspect the workspace and do NOT write a plan: the picture @stage.png is already attached. "
    "Call invoke_subagent with the image-generator subagent now, give it stage.png as the reference, one attempt, then reply with the full path of the saved picture. PICTURE: ")
KEEP = ("Square 1:1. EDIT the reference picture: put food into the empty cream stoneware %s and change NOTHING else. The dish keeps exactly the same position, size, outline, "
    "viewing angle, colour and rim as in the reference; same camera, no zoom, no crop, no rotation. ")
LOOK = ("LOOK: an in-game 3D render of food from a 2016 console role-playing game, real-time engine, NOT a photograph. Simplified chunky 3D models: few BIG simple pieces with smooth rounded faces, "
    "soft low-detail textures, broad soft wet highlights, no tiny details, no hair-thin parts, no droplets. "
    "LIGHT: one warm amber lamp from the upper right and behind, the food under a warm amber tint, soft brown shadows falling to the lower left, no pure white anywhere, gentle glow on the wet parts. "
    "BACKGROUND: stays perfectly flat pure blue #0000FF everywhere outside the dish and the food, no table, no shadow on it, no blue light on the food. No steam, no cutlery, no text, no logo.")
FOOD = {
    "tomyum": ("bowl", "FOOD: Thai tom yum goong. The bowl is filled to just below the rim with smooth orange-red creamy broth. In it stand exactly three big plump peeled prawns, curled, orange and white, "
        "each with its tail fan, no heads, no legs, no feelers, piled a little in the middle so they rise above the rim; two big halved straw mushrooms; one thick piece of lemongrass; two small red chilies; one sprig of coriander on top as the only green accent. "),
    "mango": ("plate", "FOOD: Thai mango sticky rice. On the flat middle of the plate: one rounded mound of glossy white sticky rice on the left, thick coconut cream poured over it, a few toasted yellow mung beans on top; "
        "on the right one ripe golden mango half, peeled and cut into six thick smooth slices fanned a little; one small mint sprig as the only green accent. The wide rim of the plate stays empty and clean. "),
}
dish, food = FOOD[name]
os.makedirs(work, exist_ok=True)
shutil.copy("%s/stage-%s.png" % (OUT, dish), work + "/stage.png")
agy = os.path.expandvars(r"%LOCALAPPDATA%\agy\bin\agy.exe")
brain = os.path.expanduser("~/.gemini/antigravity-cli/brain")
for n in range(3):
    r = subprocess.run([agy, "-p", HEAD + KEEP % dish + food + LOOK, "--model", "gemini-4-neon-high", "--mode", "plan", "--sandbox", "--output-format", "json", "--print-timeout", "150s"],
        cwd=work, capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        print(name, "BAD OUTPUT", r.stdout[:300], r.stderr[:300]); break
    print(name, "TRY", n + 1, j.get("usage", {}).get("total_tokens"), j.get("response", "")[:300].replace("\n", " "), flush=True)
    pics = [f for e in ("png", "jpg", "jpeg", "webp") for f in glob.glob("%s/%s/**/*.%s" % (brain, j["conversation_id"], e), recursive=True) if os.path.basename(f) != "stage.png"]
    if pics:
        f = max(pics, key=os.path.getmtime)
        dst = "%s/raw-%s-%s%s" % (OUT, name, tag, os.path.splitext(f)[1])
        shutil.copy(f, dst); print("SAVED", dst); break
    low = j.get("response", "").lower()
    if "503" not in low and "capacity" not in low:
        print(name, "STOP: not a full-server error"); break
    time.sleep(15)
