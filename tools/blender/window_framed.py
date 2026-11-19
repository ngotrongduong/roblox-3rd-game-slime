# Two plain windows in the era's own timber, for the places where an arch reads wrong (the owner, 2026-11-19, of an
# arched window in a square timber frame under a king post: "ở những vị trí như thế này thì làm cửa sổ hình vuông hoặc
# tròn sẽ đẹp hơn"): Window_Square, a square casing with a cross of mullions, a sill and a drip cap, and Window_Round,
# a round casing stepped in two rings with a cross; a peg on every joint. One mesh each and no picture: the module
# paints them its timber (L.beam: wood, iron or marble by era). Each one's glass (<name>_Glass) and its pane's outline
# in art/models/windows/meshy/panes.json (tools/blender/window_cut.py opens the bodies by it), as the owner's five
# windows have. Held as his are: the middle of the opening at the window's back, the front to -Z (Blender's +Y).
# Writes art/models/windows/framed/framed_pieces.glb and framed_check.png, prints the ROW lines for ConfigMeshyKit.
#   blender -b --factory-startup -P tools/blender/window_framed.py
import json
import math
import os

import bmesh
import bpy
from mathutils import Vector

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "art", "models", "windows")
OUT = os.path.join(ROOT, "framed", "framed_pieces.glb")
CHECK = os.path.join(ROOT, "framed", "framed_check.png")
PANES = os.path.join(ROOT, "meshy", "panes.json")
GLASS, DEEP = 0.17, 0.02  # (the glass's back, in from the window's back, and its thickness: behind the mullions)
BEVEL = 0.03

bpy.ops.wm.read_factory_settings(use_empty=True)


class Solid:
	# closed pieces in one mesh; (x, z) is the window's face, y runs from its back (0) to its front
	def __init__(self):
		self.v, self.f = [], []

	def prism(self, poly, y0, y1):
		k, n = len(self.v), len(poly)
		self.v += [(x, y0, z) for x, z in poly] + [(x, y1, z) for x, z in poly]
		self.f += [list(range(k, k + n)), list(range(k + n, k + 2 * n))]
		self.f += [[k + i, k + (i + 1) % n, k + n + (i + 1) % n, k + n + i] for i in range(n)]

	def ring(self, outer, inner, y0, y1):
		k, n = len(self.v), len(outer)
		for y in (y0, y1):
			self.v += [(x, y, z) for x, z in outer] + [(x, y, z) for x, z in inner]
		ob, ib, of, if_ = k, k + n, k + 2 * n, k + 3 * n
		for i in range(n):
			j = (i + 1) % n
			self.f += [[of + i, of + j, if_ + j, if_ + i], [ob + i, ib + i, ib + j, ob + j],
				[ob + i, ob + j, of + j, of + i], [ib + i, if_ + i, if_ + j, ib + j]]

	def box(self, x0, x1, z0, z1, y0, y1):
		self.prism([(x0, z0), (x1, z0), (x1, z1), (x0, z1)], y0, y1)

	def peg(self, x, z, r, y0, y1):
		self.prism(circle(r, 8, x, z), y0, y1)

	def object(self, name, bevel):
		me = bpy.data.meshes.new(name)
		me.from_pydata(self.v, [], self.f)
		bm = bmesh.new()
		bm.from_mesh(me)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
		bm.to_mesh(me)
		bm.free()
		ob = bpy.data.objects.new(name, me)
		bpy.context.scene.collection.objects.link(ob)
		if bevel:
			mod = ob.modifiers.new("bevel", "BEVEL")
			mod.width, mod.segments, mod.limit_method = BEVEL, 1, "ANGLE"
			mod.angle_limit = math.radians(40)
			dg = bpy.context.evaluated_depsgraph_get()
			ob.data = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
			ob.modifiers.remove(mod)
		return ob


def rect(hx, hz):
	return [(-hx, -hz), (hx, -hz), (hx, hz), (-hx, hz)]


def circle(r, n, cx=0.0, cz=0.0):
	return [(cx + r * math.cos(2 * math.pi * i / n), cz + r * math.sin(2 * math.pi * i / n)) for i in range(n)]


N = 32  # (the round one's segments)

# WINDOW_SQUARE: the casing 2.6 square round an opening of 1.9, 0.42 deep; a mullion and a transom 0.14 wide set back
# in it (their ends run into the casing: no seam); a sill 3.1 long proud of the casing and a drip cap over it; a peg at
# each corner of the casing and one where the bars cross
sq = Solid()
sq.ring(rect(1.3, 1.3), rect(0.95, 0.95), 0.0, 0.42)
sq.box(-0.07, 0.07, -1.0, 1.0, 0.08, 0.34)
sq.box(-1.0, 1.0, -0.07, 0.07, 0.08, 0.34)
sq.box(-1.55, 1.55, -1.5, -1.3, 0.0, 0.66)
sq.box(-1.45, 1.45, 1.3, 1.48, 0.0, 0.56)
for x in (-1.125, 1.125):
	for z in (-1.125, 1.125):
		sq.peg(x, z, 0.075, 0.4, 0.47)
sq.peg(0, 0, 0.1, 0.32, 0.4)

# WINDOW_ROUND: an outer ring 3 across, 0.3 deep, and a prouder inner ring round an opening 2.2 across; the cross set
# back in it; a peg where each bar meets the ring and one where they cross
rd = Solid()
rd.ring(circle(1.5, N), circle(1.31, N), 0.0, 0.3)
rd.ring(circle(1.34, N), circle(1.1, N), 0.0, 0.44)
rd.box(-0.07, 0.07, -1.15, 1.15, 0.08, 0.34)
rd.box(-1.15, 1.15, -0.07, 0.07, 0.08, 0.34)
for x, z in ((0, 1.22), (0, -1.22), (1.22, 0), (-1.22, 0)):
	rd.peg(x, z, 0.075, 0.42, 0.49)
rd.peg(0, 0, 0.1, 0.32, 0.4)

gs = Solid()
gs.box(-0.98, 0.98, -0.98, 0.98, GLASS, GLASS + DEEP)
gr = Solid()
gr.prism(circle(1.13, N), GLASS, GLASS + DEEP)

pieces = [sq.object("Window_Square", True), gs.object("Window_Square_Glass", False),
	rd.object("Window_Round", True), gr.object("Window_Round_Glass", False)]
outlines = {"Window_Square": rect(0.95, 0.95), "Window_Round": circle(1.1, N)}

# the rows: each piece about its own middle (as Roblox centres it), its middle from the window's held point
rows = []
for ob in pieces:
	me = ob.data
	lo = Vector([min(v.co[i] for v in me.vertices) for i in range(3)])
	hi = Vector([max(v.co[i] for v in me.vertices) for i in range(3)])
	mid, dim = (lo + hi) / 2, hi - lo
	for v in me.vertices:
		v.co -= mid
	ob.location = mid
	rows.append("%s = { { mesh = 0, tex = \"\", size = { %.3f, %.3f, %.3f }, at = { %.3f, %.3f, %.3f } } }," % (
		ob.name, dim.x, dim.z, dim.y, mid.x, mid.z, -mid.y))
	print("PIECE", ob.name, "tris", sum(len(p.vertices) - 2 for p in me.polygons))

os.makedirs(os.path.dirname(OUT), exist_ok=True)
bpy.ops.object.select_all(action="DESELECT")
for ob in pieces:
	ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, use_selection=True, export_format="GLB", export_materials="NONE")

# the panes' outlines beside the owner's (window_glass.py keeps these when it runs again)
with open(PANES, encoding="utf-8") as fh:
	panes = json.load(fh)
for name, poly in outlines.items():
	panes[name] = {"outline": [[round(x, 4), round(z, 4)] for x, z in poly], "z": -GLASS}
with open(PANES, "w") as fh:
	json.dump(panes, fh, indent=1)

# the check: both windows side by side, a little from the side, the glass blue
for ob, dx in zip(pieces, (-1.8, -1.8, 1.8, 1.8)):
	ob.location.x += dx
	ob.color = (0.2, 0.45, 0.7, 1) if ob.name.endswith("_Glass") else (0.59, 0.33, 0.16, 1)
scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.color_type = "OBJECT"
scene.display.shading.light = "STUDIO"
scene.render.resolution_x, scene.render.resolution_y = 960, 540
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
scene.collection.objects.link(cam)
cam.location = Vector((2.4, 9.0, 1.6))
cam.rotation_euler = (Vector((0, 0, 0)) - cam.location).to_track_quat("-Z", "Y").to_euler()
cam.data.lens = 50
scene.camera = cam
scene.render.filepath = CHECK
bpy.ops.render.render(write_still=True)
for r in rows:
	print("ROW", r)
print("FRAMED OK", len(pieces))
