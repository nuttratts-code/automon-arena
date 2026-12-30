# set 418b: one Gemini picture, retried only while the server is full. python gen.py <white|pot> <reference.jpg> <empty start folder>
import glob, json, os, shutil, subprocess, sys, time
name, ref, work = sys.argv[1:4]
OUT = "D:/GitHub/automon-scratch/s418-food"
HEAD = ("Do NOT run any shell command, do NOT inspect the workspace and do NOT write a plan: the picture @dish.jpg is already attached. "
    "Call invoke_subagent with the image-generator subagent now, give it dish.jpg as the reference, one attempt, then reply with the full path of the saved picture. PICTURE: ")
FOOD = ("Rich orange-red broth with glossy chili oil droplets on the surface, four big plump juicy river prawns with orange-red shells and tails rising out of the broth, "
    "straw mushrooms cut in half, bruised lemongrass stalks, torn kaffir lime leaves, small red bird chilies, one lime wedge, fresh coriander on top. "
    "Everything looks wet and freshly cooked: crisp warm specular highlights on prawns and broth, warm key light from the upper left, deep red-brown shadows inside, sharp focus on the prawns. "
    "NO noodles, NO carrots, no steam, no spoon, no chopsticks, no table, no text, no logo. "
    "BACKGROUND: one perfectly flat, even, pure blue #0000FF colour everywhere outside the dish, no shadow on it, no gradient, and no blue light or blue reflection on the dish or the food.")
CAM = "Camera close, about 40 degrees above the table, 85mm lens, the whole dish visible and uncut, filling about 88 percent of the width, centred. "
P = {
    "white": "square 1:1, a photorealistic hero food photograph, extremely appetising, of Thai Tom Yum Goong in a simple round WHITE porcelain bowl; the reference shows the broth colour, prawns and herbs. " + CAM + FOOD,
    "pot": "square 1:1, the SAME photorealistic Tom Yum Goong as in the reference, same camera, same light, same food in the same places, but the white bowl is replaced by a traditional Thai earthenware clay pot: rustic dark terracotta, round belly, wide open mouth, two small side handles, slightly glossy glaze on the rim, no lid. " + CAM + FOOD,
}
os.makedirs(work, exist_ok=True)
shutil.copy(ref, work + "/dish.jpg")
agy = os.path.expandvars(r"%LOCALAPPDATA%\agy\bin\agy.exe")
brain = os.path.expanduser("~/.gemini/antigravity-cli/brain")
for n in range(6):
    r = subprocess.run([agy, "-p", HEAD + P[name], "--model", "gemini-4-neon-high", "--mode", "plan", "--sandbox", "--output-format", "json", "--print-timeout", "150s"],
        cwd=work, capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        print("BAD OUTPUT", r.stdout[:300], r.stderr[:300]); break
    print("TRY", n + 1, j.get("usage", {}).get("total_tokens"), j.get("response", "")[:400].replace("\n", " "), flush=True)
    pics = [f for e in ("png", "jpg", "jpeg", "webp") for f in glob.glob("%s/%s/**/*.%s" % (brain, j["conversation_id"], e), recursive=True) if os.path.basename(f) != "dish.jpg"]
    if pics:
        f = max(pics, key=os.path.getmtime)
        dst = "%s/raw-%s%s" % (OUT, name, os.path.splitext(f)[1])
        shutil.copy(f, dst); print("SAVED", dst); break
    low = j.get("response", "").lower()
    if "503" not in low and "capacity" not in low:
        print("STOP: not a full-server error"); break
    time.sleep(20)
