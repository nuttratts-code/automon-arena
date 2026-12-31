# set 418d: the same two dishes, less real. python gen3.py <tomyum|mango> <s1|s2> <empty start folder>
# s1 = a little: edits OUR approved 418c picture, same pieces, smooth surfaces. s2 = clearly: starts from our empty dish, bigger rounder pieces.
import glob, json, os, shutil, subprocess, sys, time
name, level, work = sys.argv[1:4]
OUT = "D:/GitHub/automon-scratch/s418-food/c"
HEAD = ("Do NOT run any shell command, do NOT inspect the workspace and do NOT write a plan: the picture @stage.png is already attached. "
    "Call invoke_subagent with the image-generator subagent now, give it stage.png as the reference, one attempt, then reply with the full path of the saved picture. PICTURE: ")
LIGHT = ("LIGHT: one warm amber lamp from the upper right and behind, the food under a warm amber tint, soft brown shadows falling to the lower left, no pure white anywhere. "
    "BACKGROUND: stays perfectly flat pure blue #0000FF everywhere outside the dish and the food, no table, no shadow on it, no blue light on the food. No steam, no cutlery, no text, no logo.")
KEEP1 = ("Square 1:1. EDIT the reference picture: keep every piece of food in exactly the same place, size, pose and colour, and keep the cream stoneware %s exactly as it is, "
    "same position, outline, viewing angle, colour and surface; same camera, no zoom, no crop. Change ONLY the surface of the food. ")
LOOK1 = ("LOOK: the food becomes simple 3D models from a console role-playing game, NOT a photograph and NOT a painting. Remove all fine surface detail: no fibres, no wrinkles, no pores, no specks, no veins. "
    "Every piece gets a clean, smooth, slightly rounded surface with soft even colour and one broad soft wet highlight. ")
KEEP2 = ("Square 1:1. EDIT the reference picture: put food into the empty cream stoneware %s and change NOTHING else. The dish keeps exactly the same position, size, outline, "
    "viewing angle, colour, surface and rim as in the reference; same camera, no zoom, no crop, no rotation. ")
LOOK2 = ("LOOK: stylised 3D game models of food, clearly modelled and not real, NOT a photograph, NOT a painting, NOT a flat cartoon, no outlines. Few BIG plump pieces with exaggerated round, soft, simple shapes, "
    "thick edges, almost no surface texture, clean areas of one colour with soft gradients, broad glossy highlights, appetising and juicy. No tiny details, no thin parts, no fibres, no grains, no specks, no droplets. ")
FOOD1 = {
    "tomyum": ("bowl", "Prawns: smooth flesh with clean wide orange and white bands, tail fans as few thick smooth pieces. Mushrooms: plain smooth cut face, simple dark gap, no gills. Lemongrass: smooth, no stripes. Broth: even smooth orange-red, no specks. Coriander: thick simple leaves with rounded tips, no veins. "),
    "mango": ("plate", "Rice: one smooth soft mound with only a gentle lumpy surface, single grains barely visible. Coconut cream: thick and smooth. Mung beans: few plain rounded yellow drops. Mango: smooth even golden slices with softly rounded edges. Mint: thick simple leaves, no veins. "),
}
FOOD2 = {
    "tomyum": ("bowl", "FOOD: Thai tom yum goong. The bowl is filled to just below the rim with smooth even orange-red creamy broth. In it exactly three very big plump curled peeled prawns, soft round segments with clean orange and white bands, each with a short thick tail fan of three rounded lobes, no heads, no legs, no feelers, "
        "piled a little in the middle so they rise above the rim; two big round halved mushrooms with a plain cream cut face; one thick smooth piece of lemongrass; two chubby small red chilies; one sprig of coriander with three thick rounded leaves on top as the only green accent. "),
    "mango": ("plate", "FOOD: Thai mango sticky rice. On the flat middle of the plate: one big round soft mound of white sticky rice on the left, its surface only gently lumpy, no single grains, thick smooth coconut cream poured over it, five big rounded yellow mung beans on top; "
        "on the right one plump golden mango half, peeled and cut into five thick slices with soft rounded edges, fanned a little; one mint sprig with three thick rounded leaves as the only green accent. The wide rim of the plate stays empty and clean. "),
}
if level == "s1":
    dish, food = FOOD1[name]; prompt = HEAD + KEEP1 % dish + food + LOOK1 + LIGHT; src = "%s/raw-%s-a.jpg" % (OUT, name)
else:
    dish, food = FOOD2[name]; prompt = HEAD + KEEP2 % dish + food + LOOK2 + LIGHT; src = "%s/stage-%s.png" % (OUT, dish)
os.makedirs(work, exist_ok=True)
from PIL import Image
Image.open(src).convert("RGB").save(work + "/stage.png")
agy = os.path.expandvars(r"%LOCALAPPDATA%\agy\bin\agy.exe")
brain = os.path.expanduser("~/.gemini/antigravity-cli/brain")
for n in range(3):
    r = subprocess.run([agy, "-p", prompt, "--model", "gemini-4-neon-high", "--mode", "plan", "--sandbox", "--output-format", "json", "--print-timeout", "150s"],
        cwd=work, capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        print(name, level, "BAD OUTPUT", r.stdout[:300], r.stderr[:300]); break
    print(name, level, "TRY", n + 1, j.get("usage", {}).get("total_tokens"), j.get("response", "")[:300].replace("\n", " "), flush=True)
    pics = [f for e in ("png", "jpg", "jpeg", "webp") for f in glob.glob("%s/%s/**/*.%s" % (brain, j["conversation_id"], e), recursive=True) if os.path.basename(f) != "stage.png"]
    if pics:
        f = max(pics, key=os.path.getmtime)
        dst = "%s/raw-%s-%s.png" % (OUT, name, level)
        Image.open(f).convert("RGB").save(dst); print("SAVED", dst); break
    low = j.get("response", "").lower()
    if "503" not in low and "capacity" not in low:
        print(name, level, "STOP: not a full-server error"); break
    time.sleep(15)
