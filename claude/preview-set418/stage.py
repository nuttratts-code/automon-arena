# set 418c: the ONE camera + lamp for every dish. blender -b --factory-startup --python stage.py -- <out folder>
# writes stage-bowl.png / stage-plate.png (empty dish on flat blue) + mask-bowl.png / mask-plate.png (exact dish shape)
import bpy, math, sys
from mathutils import Vector
OUT = sys.argv[sys.argv.index("--") + 1]
PITCH, LENS, DIST = 35.0, 85.0, 62.0          # degrees above the table, mm, cm. Never change per dish.
AIM = Vector((0, 0, 4.9))
S = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)


def smooth(prof, k=3):            # corner cutting = round pottery edges, no subdivision star in the middle
    for _ in range(k):
        q = [prof[0]]
        for a, c in zip(prof, prof[1:]):
            q += [(a[0] * .75 + c[0] * .25, a[1] * .75 + c[1] * .25), (a[0] * .25 + c[0] * .75, a[1] * .25 + c[1] * .75)]
        prof = q + [prof[-1]]
    return prof


def lathe(name, prof, n=256):
    prof = smooth(prof)
    vs, fs, m = [], [], len(prof)
    for i in range(n):
        a = 2 * math.pi * i / n
        vs += [(r * math.cos(a), r * math.sin(a), z) for r, z in prof]
    for i in range(n):
        for k in range(m - 1):
            j = (i + 1) % n
            fs.append((i * m + k, j * m + k, j * m + k + 1, i * m + k + 1))
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], fs); me.update()
    for p in me.polygons:
        p.use_smooth = True
    o = bpy.data.objects.new(name, me); S.collection.objects.link(o)
    o.data.materials.append(mat)
    return o


mat = bpy.data.materials.new("cream"); mat.use_nodes = True
nt = mat.node_tree; b = nt.nodes["Principled BSDF"]
noise = nt.nodes.new("ShaderNodeTexNoise"); noise.inputs["Scale"].default_value = 2.2; noise.inputs["Detail"].default_value = 3
ramp = nt.nodes.new("ShaderNodeValToRGB")
ramp.color_ramp.elements[0].position = 0.35; ramp.color_ramp.elements[0].color = (0.72, 0.65, 0.53, 1)
ramp.color_ramp.elements[1].position = 0.65; ramp.color_ramp.elements[1].color = (0.79, 0.73, 0.62, 1)
co = nt.nodes.new("ShaderNodeTexCoord")
nt.links.new(co.outputs["Object"], noise.inputs["Vector"])
nt.links.new(noise.outputs[0], ramp.inputs[0]); nt.links.new(ramp.outputs[0], b.inputs["Base Color"])
b.inputs["Roughness"].default_value = 0.30

bowl = lathe("bowl", [(0.01, .5), (3.4, .5), (3.6, 0), (4.2, 0), (4.4, .6), (6.6, 1.7), (8.3, 3.6), (9.2, 6.0), (9.45, 6.75),
    (9.4, 6.95), (9.15, 6.95), (8.95, 6.7), (8.6, 5.9), (7.7, 3.9), (6.0, 2.2), (3.6, 1.35), (0.01, 1.15)])
plate = lathe("plate", [(0.01, .4), (5.6, .4), (5.8, 0), (6.4, 0), (6.7, .5), (8.0, 1.5), (10.5, 2.1), (10.75, 2.3),
    (10.7, 2.55), (10.45, 2.6), (8.3, 2.05), (7.9, 1.9), (7.5, 1.2), (7.0, .95), (5.5, .85), (0.01, .8)])
plate.location.z = 1.2                          # same picture height as the bowl

wood = bpy.data.materials.new("wood"); wood.use_nodes = True   # not seen, only throws warm light back up
wood.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.30, 0.15, 0.06, 1)
bpy.ops.mesh.primitive_plane_add(size=300); t = bpy.context.object; t.data.materials.append(wood); t.visible_camera = False


def lamp(pos, size, power, col):
    l = bpy.data.lights.new("l", "AREA"); l.size = size; l.energy = power; l.color = col
    o = bpy.data.objects.new("l", l); S.collection.objects.link(o); o.location = pos
    o.rotation_euler = (AIM - Vector(pos)).to_track_quat("-Z", "Y").to_euler()


lamp((38, 34, 46), 14, 52000, (1.0, 0.80, 0.54))      # amber lamp, upper right and behind
lamp((-45, -50, 40), 60, 9000, (1.0, 0.88, 0.72))     # weak warm fill from the front left
S.world = bpy.data.worlds.new("w"); S.world.use_nodes = True
S.world.node_tree.nodes["Background"].inputs[0].default_value = (0.10, 0.075, 0.05, 1)

cam = bpy.data.cameras.new("c"); cam.lens = LENS; cam.sensor_width = 36; co = bpy.data.objects.new("c", cam)
S.collection.objects.link(co); S.camera = co
p = math.radians(PITCH)
co.location = AIM + Vector((0, -math.cos(p), math.sin(p))) * DIST
co.rotation_euler = (AIM - co.location).to_track_quat("-Z", "Y").to_euler()
S.render.engine = "CYCLES"
pr = bpy.context.preferences.addons["cycles"].preferences
for kind in ("OPTIX", "CUDA"):
    try:
        pr.compute_device_type = kind; pr.get_devices()
        if any(d.type == kind for d in pr.devices):
            for d in pr.devices:
                d.use = d.type == kind
            S.cycles.device = "GPU"; print("GPU", kind); break
    except Exception as e:
        print("no", kind, e)
if 1: pass
S.render.film_transparent = True; S.cycles.samples = 40; S.cycles.use_denoising = True
S.render.resolution_x = S.render.resolution_y = 1024; S.render.film_transparent = True
S.view_settings.view_transform = "Standard"
S.render.image_settings.file_format = "PNG"; S.render.image_settings.color_mode = "RGBA"
for o, other in ((bowl, plate), (plate, bowl)):
    other.hide_render = True; o.hide_render = False
    S.render.filepath = "%s/rgba-%s.png" % (OUT, o.name)
    bpy.ops.render.render(write_still=True)
