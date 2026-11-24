# The old carts against the new: for each of the five, the owner's old GLB (art/models/village_props/cart/cart_<name>.glb,
# its own texture) turned so its shafts point the way ours do (+y), scaled to our cart's height, and our FairCart<n>.fbx,
# rendered in the same daylight from the same four views (front = the shaft end, side = the near side, the owner's 3/4,
# top): art/models/fair/blender/cart_<name>_vs.png, old on the left, new on the right, one view a row. Also prints the
# old mesh's bounds (GLB units) and renders veg_kit.png (the vegetable kit, each piece beside a 10 cm bar).
# Run: tools/blender/fair_carts_vs.ps1 (after village_fair.ps1 has written the FBX files).
import math
import os
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import bpy  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Vector, Matrix  # noqa: E402
import village_fair as V  # noqa: E402

SRC = "C:/Roblox 3rd game/art/models/village_props/cart/"
OUT = V.G.OUT
NAMES = ["barrow", "awning", "roofed", "glass", "royal"]
TURN = {"barrow": -90, "awning": -90, "roofed": -90, "glass": 180, "royal": -90}  # (degrees about z: the old shafts to +y)
VIEWS = [("front", (0.0, 1.0, 0.12)), ("side", (-1.0, 0.0, 0.12)), ("q", None), ("top", (0.0, -0.02, 1.0))]
PX = 520


def bounds(objs):
	lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
	for o in objs:
		for v in o.data.vertices:
			w = o.matrix_world @ v.co
			lo = Vector(map(min, lo, w))
			hi = Vector(map(max, hi, w))
	return lo, hi


def shoot(objs, d, size, ctr, path):
	sc = bpy.context.scene
	for ob in [o for o in bpy.data.objects if o.type in ("CAMERA", "LIGHT")]:
		bpy.data.objects.remove(ob, do_unlink=True)
	d = Vector(d).normalized()
	cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
	sc.collection.objects.link(cam)
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = size
	cam.data.clip_end = 500
	cam.location = ctr + d * 60
	cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
	sc.camera = cam
	V.daylight(sc)
	sc.render.resolution_x = sc.render.resolution_y = PX
	sc.render.filepath = path
	bpy.ops.render.render(write_still=True)
	im = bpy.data.images.load(path)
	a = np.array(im.pixels[:], dtype=np.float32).reshape(PX, PX, 4)
	bpy.data.images.remove(im)
	return a


def clear():
	for ob in list(bpy.data.objects):
		bpy.data.objects.remove(ob, do_unlink=True)


def one(i, name):
	key = "FairCart%d" % (i + 1)
	clear()
	bpy.ops.import_scene.fbx(filepath=OUT + key + ".fbx")
	new = [o for o in bpy.context.scene.objects if o.type == "MESH"]
	for o in new:
		o.matrix_world = Matrix.Scale(1 / V.S, 4) @ o.matrix_world
	bpy.context.view_layer.update()
	nlo, nhi = bounds(new)
	bpy.ops.import_scene.gltf(filepath=SRC + "cart_%s.glb" % name)
	old = [o for o in bpy.context.scene.objects if o.type == "MESH" and o not in new]
	olo, ohi = bounds(old)
	print("[vs] %s old GLB bounds lo %s hi %s" % (name, tuple(round(x, 3) for x in olo), tuple(round(x, 3) for x in ohi)))
	k = (nhi.z - nlo.z) / (ohi.z - olo.z)
	rot = Matrix.Rotation(math.radians(TURN[name]), 4, "Z")
	for o in old:
		o.matrix_world = Matrix.Scale(k, 4) @ rot @ o.matrix_world
	bpy.context.view_layer.update()
	olo, ohi = bounds(old)
	off = Vector(((nlo.x + nhi.x) / 2 - (olo.x + ohi.x) / 2, nhi.y - ohi.y, nlo.z - olo.z))
	for o in old:
		o.matrix_world = Matrix.Translation(off) @ o.matrix_world
	bpy.context.view_layer.update()
	olo, ohi = bounds(old)
	print("[vs] %s scaled x%.3f: old %.2f x %.2f x %.2f m, new %.2f x %.2f x %.2f m (wide, long, high)" % (
		name, k, *(ohi - olo), *(nhi - nlo)))
	lo = Vector(map(min, olo, nlo))
	hi = Vector(map(max, ohi, nhi))
	ctr, size = (lo + hi) / 2, (hi - lo).length * 0.82
	rows = []
	for tag, d in VIEWS:
		d = d or V.G.FRONT.get(key, (-1.0, 0.3, 0.26))
		pair = []
		for show, hide in ((old, new), (new, old)):
			for o in hide:
				o.hide_render = True
			for o in show:
				o.hide_render = False
			pair.append(shoot(show, d, size, ctr, OUT + "_vs_tmp.png"))
		rows.append(np.concatenate(pair, axis=1))
	img = np.concatenate(rows[::-1], axis=0)  # (Blender rows run bottom-up: the first view on top)
	out = bpy.data.images.new("VS", img.shape[1], img.shape[0], alpha=True)
	out.pixels[:] = img.ravel()
	out.filepath_raw = OUT + "cart_%s_vs.png" % name
	out.file_format = "PNG"
	out.save()


def veg_kit():
	clear()
	t = V.fair_carts.veg_kit_pieces(V)
	objs = []
	for col, m in t.items():
		objs.append(V.G.to_object("Kit_" + col, m, (0, 0, 0), col, 80))
	lo, hi = bounds(objs)
	sc = bpy.context.scene
	for ob in [o for o in bpy.data.objects if o.type in ("CAMERA", "LIGHT")]:
		bpy.data.objects.remove(ob, do_unlink=True)
	d = Vector((0.3, 1.0, 0.6)).normalized()  # (a three-quarter view from above, as the carts are seen)
	cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
	sc.collection.objects.link(cam)
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = (hi.x - lo.x) * 1.08
	cam.location = (lo + hi) / 2 + d * 30
	cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
	sc.camera = cam
	V.daylight(sc)
	sc.render.resolution_x, sc.render.resolution_y = 3000, 700
	sc.render.filepath = OUT + "veg_kit.png"
	bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
	V.fair_carts.setup(V)
	for e in (1, 2, 3, 5):
		V.G.FRONT["FairCart%d" % e] = (-1.0, 0.3, 0.26) if e in (2, 3) else (1.0, 0.3, 0.26)
	V.G.FRONT["FairCart4"] = (-0.45, -1.0, 0.3)
	only = os.environ.get("VS_ONLY", "")
	veg_kit()
	for i, n in enumerate(NAMES):
		if not only or n in only.split(","):
			one(i, n)
	if os.path.exists(OUT + "_vs_tmp.png"):
		os.remove(OUT + "_vs_tmp.png")
