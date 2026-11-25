# Contact strips of a monster slime's fight actions (tools/blender/monster_actions.py) for the owner's look: per action
# six key moments side by side, seen from its left side, on a floor line, into
# art/models/monster_slimes/previews/clips/<Name>_<Action>.png, and all of them stacked in <Name>_all.png.
# Never saves the .blend. Run: tools/blender/monster_clip_previews.ps1 <region> <Name>
import bpy, json, math, os, sys
import numpy as np
from mathutils import Vector

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import monster_actions

ARGS = sys.argv[sys.argv.index("--") + 1 :]
REGION, NAME = ARGS[0], ARGS[1]
DIR = "C:/Roblox 3rd game/art/models/monster_slimes/" + REGION
OUT = "C:/Roblox 3rd game/art/models/monster_slimes/previews/clips"
TILE = 240
SHOTS = 6
os.makedirs(OUT, exist_ok=True)

bpy.ops.wm.open_mainfile(filepath=f"{DIR}/{REGION}_rigged.blend")
with open(f"{DIR}/rig_{REGION}.json") as f:
	spec = json.load(f)[NAME]
scene = bpy.context.scene
rig, ob = bpy.data.objects[NAME + "Rig"], bpy.data.objects[NAME]
for o in scene.objects:
	o.hide_render = o not in (rig, ob)
ad = rig.animation_data or rig.animation_data_create()
for tr in ad.nla_tracks:
	tr.mute = True
monster_actions.add_actions(rig, ob, spec, scene)

# frame: the body's rest box in the world, room behind it for lying on its back
ws = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
lo = Vector([min(w[i] for w in ws) for i in range(3)])
hi = Vector([max(w[i] for w in ws) for i in range(3)])
H = hi.z - lo.z + spec["hover"]
size = max(H, hi.y - lo.y) * 1.9
centre = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2 + 0.3 * H, lo.z + 0.42 * size - 0.1 * H))

scene.render.engine = "BLENDER_EEVEE"
scene.render.resolution_x = scene.render.resolution_y = TILE
scene.render.film_transparent = False
world = bpy.data.worlds.new("w")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.86, 0.9, 0.95, 1)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.energy = 3.0
sun.rotation_euler = (math.radians(40), math.radians(30), math.radians(60))
scene.collection.objects.link(sun)
# the floor, so a fall and a crouch read
bpy.ops.mesh.primitive_plane_add(size=size * 3, location=(centre.x, centre.y, lo.z))
floor = bpy.context.active_object
fm = bpy.data.materials.new("floor")
fm.diffuse_color = (0.55, 0.45, 0.32, 1)
fm.use_nodes = True
fm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.55, 0.45, 0.32, 1)
floor.data.materials.append(fm)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
cam.data.type = "ORTHO"
cam.data.ortho_scale = size
cam.location = centre + Vector((size * 2, 0, 0.12 * size))
cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
cam.data.clip_end = size * 8
scene.collection.objects.link(cam)
scene.camera = cam

TMP = OUT + "/_tmp.png"
strips = []
for an, (T, loop) in monster_actions.NEW.items():
	act = bpy.data.actions[f"{NAME}_{an}"]
	ad.action = act
	if hasattr(ad, "action_slot") and len(act.slots):
		ad.action_slot = act.slots[0]
	N = int(round(T * monster_actions.FPS))
	row = []
	for k in range(SHOTS):
		scene.frame_set(int(round(k * N / (SHOTS - 1))))
		scene.render.filepath = TMP
		bpy.ops.render.render(write_still=True)
		img = bpy.data.images.load(TMP)
		px = np.array(img.pixels[:], dtype=np.float32).reshape(TILE, TILE, 4)
		bpy.data.images.remove(img)
		px[:, -2:, :3] = 0.25  # a thin divider between the moments
		row.append(px)
	strip = np.concatenate(row, axis=1)
	strips.append(strip)
	out = bpy.data.images.new(an, strip.shape[1], strip.shape[0])
	out.pixels = strip.ravel()
	out.filepath_raw = f"{OUT}/{NAME}_{an}.png"
	out.file_format = "PNG"
	out.save()
	print(f"STRIP {OUT}/{NAME}_{an}.png")
sheet = np.concatenate(strips[::-1], axis=0)  # images run bottom up: the first action ends on top
out = bpy.data.images.new("all", sheet.shape[1], sheet.shape[0])
out.pixels = sheet.ravel()
out.filepath_raw = f"{OUT}/{NAME}_all.png"
out.file_format = "PNG"
out.save()
os.remove(TMP)
print(f"SHEET {OUT}/{NAME}_all.png rows top to bottom: {', '.join(monster_actions.NEW)}")
print("DONE")
